import os
import re
import sqlite3
import sys
from pathlib import Path

os.environ['TOKENIZERS_PARALLELISM'] = 'false'
import chardet
import numpy as np
from flask import Flask, request, render_template_string, redirect, url_for
from sentence_transformers import SentenceTransformer
from pypdf import PdfReader
from docx import Document

BASE = Path(__file__).resolve().parent
DATA = BASE / 'data'
DB = BASE / 'index.db'
MODEL = 'intfloat/multilingual-e5-small'
print('Загрузка модели...', flush=True)
model = SentenceTransformer(MODEL, device='cpu', cache_folder=str(BASE / 'models'),
                            local_files_only=os.environ.get('HF_HUB_OFFLINE') == '1')
app = Flask(__name__)


def connect():
    db = sqlite3.connect(DB, timeout=60)
    db.execute('''CREATE TABLE IF NOT EXISTS fragments (
        id INTEGER PRIMARY KEY, file TEXT, page INTEGER, text TEXT, embedding BLOB)''')
    return db


def read_document(path):
    ext = path.suffix.lower()
    if ext == '.pdf':
        for i, page in enumerate(PdfReader(str(path)).pages):
            yield i + 1, page.extract_text() or ''
    elif ext == '.docx':
        yield 0, '\n'.join(p.text for p in Document(str(path)).paragraphs)
    elif ext in ('.txt', '.md'):
        raw = path.read_bytes()
        if raw.startswith((b'\xff\xfe', b'\xfe\xff')):
            text = raw.decode('utf-16')
        else:
            try:
                text = raw.decode('utf-8-sig')
            except UnicodeDecodeError:
                encoding = chardet.detect(raw)['encoding'] or 'cp1251'
                text = raw.decode(encoding)
        if '\ufffd' in text:
            print('Предупреждение: повреждённые символы в', path.name, flush=True)
        yield 0, text


def split_text(text, size=180, overlap=40):
    words = text.split()
    for i in range(0, len(words), size - overlap):
        chunk = ' '.join(words[i:i+size])
        if chunk:
            yield chunk
        if i + size >= len(words):
            break


def build_index():
    records = []
    for path in sorted(DATA.rglob('*')):
        if not path.is_file() or path.suffix.lower() not in ('.pdf', '.docx', '.txt', '.md'):
            continue
        print('Индексирование:', path.name, flush=True)
        try:
            for page, text in read_document(path):
                for chunk in split_text(text):
                    records.append((str(path.relative_to(DATA)), page, chunk))
        except Exception as e:
            print('Ошибка:', path.name, e, flush=True)
    db = connect()
    try:
        with db:
            db.execute('DELETE FROM fragments')
            for start in range(0, len(records), 32):
                batch = records[start:start+32]
                vectors = model.encode(['passage: '+r[2] for r in batch], normalize_embeddings=True)
                db.executemany('INSERT INTO fragments (file,page,text,embedding) VALUES (?,?,?,?)',
                    [(r[0],r[1],r[2],v.astype('float32').tobytes()) for r,v in zip(batch,vectors)])
    finally:
        db.close()
    print('Фрагментов в базе:', len(records), flush=True)


def find_main_idea(query_vector, text):
    sentences = [x.strip() for x in re.split(r'(?<=[.!?])\s+', text) if len(x.strip()) >= 20]
    if not sentences:
        return text
    vectors = model.encode(['passage: '+x for x in sentences], normalize_embeddings=True)
    return sentences[int(np.argmax(vectors @ query_vector))]


def search(query, limit=10):
    vector = model.encode(['query: '+query], normalize_embeddings=True)[0]
    db = connect()
    try:
        rows = db.execute('SELECT file,page,text,embedding FROM fragments').fetchall()
    finally:
        db.close()
    if not rows:
        return []
    matrix = np.stack([np.frombuffer(r[3], dtype=np.float32) for r in rows])
    scores = matrix @ vector
    indices = np.argsort(scores)[::-1][:limit]
    return [dict(file=rows[i][0],page=rows[i][1],text=rows[i][2],score=float(scores[i]),
                 main_idea=find_main_idea(vector,rows[i][2])) for i in indices]


HTML = '''<!doctype html><html lang="ru"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>MiniAI Semantic Search</title><style>
body{font-family:system-ui,sans-serif;max-width:1000px;margin:40px auto;padding:20px;background:#111;color:#eee}
form.search{display:flex;gap:8px}input{flex:1;min-width:0;padding:14px;font-size:17px;background:#222;border:1px solid #555;color:white}
button{padding:14px;cursor:pointer}article{padding:20px 0;border-bottom:1px solid #444;line-height:1.6}small{color:#aaa}
.idea{background:#193b2a;border-left:4px solid #65c58b;padding:16px;font-size:19px}summary{cursor:pointer}
</style></head><body><h1>Semantic Search</h1><p>Локальный поиск по смыслу</p>
<form class="search" method="get"><input name="q" value="{{ query }}" placeholder="Что необходимо найти?" autofocus required><button>Найти</button></form>
<form action="/index" method="post"><p><button>Обновить индекс документов</button></p></form>
<p>Фрагментов в базе: {{ count }}</p>
{% if query and not results %}<p>Индекс пуст. Добавьте документы и обновите индекс.</p>{% endif %}
{% for r in results %}<article><strong>{{ r.file }}</strong>{% if r.page %} — страница {{ r.page }}{% endif %}
<br><small>Сходство фрагмента: {{ '%.3f'|format(r.score) }}</small><p class="idea">{{ r.main_idea }}</p>
<details><summary>Показать полный контекст</summary><p>{{ r.text }}</p></details></article>{% endfor %}
</body></html>'''

@app.get('/')
def home():
    query = request.args.get('q','').strip()
    db = connect()
    try:
        count = db.execute('SELECT COUNT(*) FROM fragments').fetchone()[0]
    finally:
        db.close()
    return render_template_string(HTML, query=query, count=count, results=search(query) if query else [])

@app.post('/index')
def index():
    build_index()
    return redirect(url_for('home'))

if __name__ == '__main__':
    DATA.mkdir(exist_ok=True)
    connect().close()
    if '--index' in sys.argv:
        build_index()
    else:
        app.run(host='127.0.0.1', port=8085, debug=False, threaded=False)
