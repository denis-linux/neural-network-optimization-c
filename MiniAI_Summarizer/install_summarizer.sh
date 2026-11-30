#!/usr/bin/env bash
set -euo pipefail

cd "$HOME/semantic-search" || {
    echo "Сначала установите MiniAI Semantic Search." >&2
    exit 1
}
if [ ! -x .venv/bin/python ]; then
    echo "Не найдено Python-окружение MiniAI Semantic Search." >&2
    exit 1
fi

cat > summarizer.py <<'PYTHON'
import os
import re
import time
import hashlib
from pathlib import Path

os.environ["TOKENIZERS_PARALLELISM"] = "false"

import numpy as np
import chardet

from flask import Flask, request, render_template_string
from sentence_transformers import SentenceTransformer
from pypdf import PdfReader
from docx import Document

BASE = Path(__file__).resolve().parent
DATA = BASE / "data"
CACHE = BASE / "summary_cache"

DATA.mkdir(exist_ok=True)
CACHE.mkdir(exist_ok=True)

MODEL = "intfloat/multilingual-e5-small"

print("Loading E5 Small...", flush=True)

try:
    model = SentenceTransformer(
        MODEL,
        device="cpu",
        cache_folder=str(BASE / "models"),
        local_files_only=True
    )
except Exception:
    model = SentenceTransformer(
        MODEL,
        device="cpu"
    )

app = Flask(__name__)

EXTENSIONS = {".txt", ".md", ".pdf", ".docx"}


def read_document(path):

    if path.suffix.lower() == ".pdf":
        return "\n".join(
            page.extract_text() or ""
            for page in PdfReader(str(path)).pages
        )

    if path.suffix.lower() == ".docx":
        return "\n".join(
            p.text for p in Document(str(path)).paragraphs
        )

    raw = path.read_bytes()

    if raw.startswith((b"\xff\xfe", b"\xfe\xff")):
        return raw.decode("utf-16")

    try:
        return raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        enc = chardet.detect(raw)["encoding"]
        return raw.decode(enc or "cp1251")


def split_sentences(text):

    text = re.sub(r"\s+", " ", text)

    sentences = re.split(
        r"(?<=[.!?])\s+", text
    )

    return list(dict.fromkeys(
        s.strip() for s in sentences
        if 35 <= len(s.strip()) <= 1500
    ))


def get_embeddings(path):

    key = hashlib.sha256(
        path.read_bytes()
        + b"e5-sentence-v1"
    ).hexdigest()

    cache = CACHE / (key + ".npz")

    if cache.exists():

        print("Using cached embeddings")

        with np.load(cache, allow_pickle=False) as data:
            return (
                data["sentences"].tolist(),
                data["vectors"]
            )

    text = read_document(path)

    sentences = split_sentences(text)

    if not sentences:
        raise ValueError("В документе нет подходящего текста")

    print("Sentences:", len(sentences))

    vectors = model.encode(
        ["passage: " + s for s in sentences],
        batch_size=32,
        normalize_embeddings=True,
        show_progress_bar=True
    ).astype(np.float32)

    np.savez_compressed(
        cache,
        sentences=np.array(sentences),
        vectors=vectors
    )

    return sentences, vectors


def lexrank(vectors):

    n = len(vectors)

    if n == 1:
        return np.ones(1, dtype=np.float32)

    similarity = vectors @ vectors.T

    # Оставляем относительно сильные связи.
    np.fill_diagonal(similarity, 0)

    threshold = np.quantile(similarity, 0.85)

    similarity[
        similarity < max(threshold, 0.0)
    ] = 0

    row_sums = similarity.sum(
        axis=1, keepdims=True
    )

    transition = np.divide(
        similarity,
        row_sums,
        out=np.zeros_like(similarity),
        where=row_sums > 0
    )

    dangling = row_sums[:, 0] == 0

    transition[dangling] = 1.0 / n

    rank = np.ones(n, dtype=np.float32) / n

    damping = 0.85

    for _ in range(50):

        new_rank = (
            (1 - damping) / n
            + damping * (transition.T @ rank)
        )

        if np.abs(new_rank - rank).sum() < 1e-6:
            rank = new_rank
            break

        rank = new_rank

    return rank


def normalize(values):

    low = values.min()
    high = values.max()

    if high - low < 1e-9:
        return np.ones_like(values)

    return (values - low) / (high - low)


def mmr(vectors, relevance, count):

    selected = []

    available = np.ones(
        len(vectors), dtype=bool
    )

    redundancy = np.zeros(
        len(vectors), dtype=np.float32
    )

    for _ in range(min(count, len(vectors))):

        scores = (
            0.75 * relevance
            - 0.25 * redundancy
        )

        scores[~available] = -np.inf

        index = int(np.argmax(scores))

        selected.append(index)

        available[index] = False

        redundancy = np.maximum(
            redundancy,
            vectors @ vectors[index]
        )

    return selected


def summarize(path, count, topic):

    started = time.perf_counter()

    sentences, vectors = get_embeddings(path)

    # Иерархическое сокращение больших книг.
    # Не создаём огромную матрицу всей книги.

    candidates = []

    block_size = 300

    if topic:
        query_vector = model.encode(
            ["query: " + topic],
            normalize_embeddings=True
        )[0]

        topic_scores = vectors @ query_vector

    for start in range(
        0, len(sentences), block_size
    ):

        end = min(
            start + block_size,
            len(sentences)
        )

        block = vectors[start:end]

        centrality = normalize(lexrank(block))

        if topic:
            relevance = (
                0.85 * normalize(
                    topic_scores[start:end]
                )
                + 0.15 * centrality
            )
        else:
            relevance = centrality

        local_count = min(
            len(block),
            max(12, count)
        )

        chosen = mmr(
            block, relevance, local_count
        )

        candidates.extend(
            start + i for i in chosen
        )

    # Ограничиваем размер финального графа.

    if len(candidates) > 1500:

        candidate_array = np.array(candidates)

        if topic:
            preliminary = topic_scores[
                candidate_array
            ]
        else:
            center = vectors.mean(axis=0)
            preliminary = (
                vectors[candidate_array] @ center
            )

        best = np.argsort(
            preliminary
        )[-1500:]

        candidates = [
            candidates[i] for i in best
        ]

    candidate_vectors = vectors[candidates]

    relevance = normalize(
        lexrank(candidate_vectors)
    )

    if topic:
        relevance = (
            0.85 * normalize(
                candidate_vectors @ query_vector
            )
            + 0.15 * relevance
        )

    chosen = mmr(
        candidate_vectors,
        relevance,
        count
    )

    final_indices = [
        candidates[i] for i in chosen
    ]

    # Общий конспект сохраняет порядок книги.
    # Тематическая выдача — порядок релевантности.

    if not topic:
        final_indices.sort()

    results = [
        sentences[i] for i in final_indices
    ]

    original_words = sum(
        len(s.split()) for s in sentences
    )

    summary_words = sum(
        len(s.split()) for s in results
    )

    elapsed = time.perf_counter() - started

    stats = {
        "sentences": len(sentences),
        "original": original_words,
        "summary": summary_words,
        "time": round(elapsed, 2),
        "compression": round(
            100 * (
                1 - summary_words
                / max(original_words, 1)
            ), 2
        )
    }

    return results, stats


HTML = """
<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<title>MiniAI Summarizer</title>

<style>
body {
    background: #111;
    color: #eee;
    font-family: system-ui, sans-serif;
    max-width: 1000px;
    margin: 40px auto;
    padding: 20px;
}
input, select, button {
    background: #222;
    color: #eee;
    padding: 12px;
    border: 1px solid #555;
    border-radius: 5px;
    font-size: 16px;
}
select, input[type=text] {
    width: 95%;
}
button {
    cursor: pointer;
}
li {
    padding: 12px;
    line-height: 1.6;
    border-bottom: 1px solid #333;
}
.stats {
    padding: 15px;
    background: #202020;
}
small {
    color: #aaa;
}
</style>

</head>
<body>

<h1>MiniAI Summarizer</h1>

<small>
CPU only · E5 Small · LexRank · MMR
· Без генерации
</small>

<form method="post">

<p>Документ</p>

<select name="file" required>
{% for f in files %}
<option value="{{ f }}"
{% if f == selected %}selected{% endif %}>
{{ f }}
</option>
{% endfor %}
</select>

<p>Тема (необязательно)</p>

<input type="text"
name="topic"
value="{{ topic }}"
placeholder="Например: отношение автора к работе">

<p>Количество тезисов</p>

<select name="count">
{% for n in [5, 10, 20, 30, 50, 100] %}
<option value="{{ n }}"
{% if n == count %}selected{% endif %}>
{{ n }}
</option>
{% endfor %}
</select>

<p>
<button type="submit">
Сократить текст
</button>
</p>

</form>

{% if error %}
<p>{{ error }}</p>
{% endif %}

{% if stats %}

<div class="stats">
Предложений: {{ stats.sentences }} |
Слов до: {{ stats.original }} |
Слов после: {{ stats.summary }} |
Сокращение: {{ stats.compression }}% |
Время: {{ stats.time }} сек.
</div>

<h2>Ключевые мысли</h2>

<ol>
{% for s in results %}
<li>{{ s }}</li>
{% endfor %}
</ol>

{% endif %}

</body>
</html>
"""


@app.route("/", methods=["GET", "POST"])
def home():

    files = sorted(
        str(p.relative_to(DATA))
        for p in DATA.rglob("*")
        if p.is_file()
        and p.suffix.lower() in EXTENSIONS
    )

    results = []
    stats = None
    error = ""
    topic = ""
    selected = ""
    count = 10

    if request.method == "POST":

        selected = request.form.get("file", "")
        topic = request.form.get("topic", "").strip()

        try:
            count = max(
                1, min(
                    100,
                    int(request.form.get("count", 10))
                )
            )

            if selected not in files:
                raise ValueError("Документ не найден")

            results, stats = summarize(
                DATA / selected,
                count,
                topic
            )

        except Exception as e:
            error = str(e)

    return render_template_string(
        HTML,
        files=files,
        selected=selected,
        topic=topic,
        count=count,
        results=results,
        stats=stats,
        error=error
    )


if __name__ == "__main__":
    app.run(
        host="127.0.0.1",
        port=8086,
        debug=False,
        threaded=False
    )
PYTHON

cat > start_summarizer.sh <<'BASH'
#!/bin/bash

set -e

cd "$HOME/semantic-search"

exec .venv/bin/python summarizer.py
BASH

chmod +x start_summarizer.sh

.venv/bin/python -m py_compile summarizer.py

./start_summarizer.sh
