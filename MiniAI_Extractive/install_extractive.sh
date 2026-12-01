#!/usr/bin/env bash
set -euo pipefail
BASE="$HOME/semantic-search"
PROJECT="$BASE/extractive"

if [ ! -x "$BASE/.venv/bin/python" ]; then
    echo "Сначала установите и запустите MiniAI Semantic Search." >&2
    exit 1
fi

mkdir -p "$PROJECT"
cd "$PROJECT"

cat > app.py <<'MINIAI_PYTHON'
import os
import re
import time
import hashlib
import threading
import tempfile
from pathlib import Path

os.environ["TOKENIZERS_PARALLELISM"] = "false"
os.environ["HF_HUB_OFFLINE"] = "1"

import numpy as np
import chardet

from flask import (
    Flask,
    request,
    jsonify,
    render_template_string
)

from sentence_transformers import SentenceTransformer
from pypdf import PdfReader
from docx import Document


# ==========================================
# CONFIGURATION
# ==========================================

BASE = Path(__file__).resolve().parent

DATA = BASE.parent / "data"
CACHE = BASE / "cache"

DATA.mkdir(exist_ok=True)
CACHE.mkdir(exist_ok=True)

INDEX = CACHE / "knowledge.npz"

MODEL_NAME = "intfloat/multilingual-e5-small"

EXTENSIONS = {
    ".txt", ".md", ".pdf", ".docx"
}

MIN_SCORE = float(os.environ.get("MINIAI_MIN_SCORE", "0.75"))
CANDIDATES = 40
ANSWER_SENTENCES = 3

LOCK = threading.RLock()

app = Flask(__name__)


# ==========================================
# NEURAL ENCODER
# ==========================================

print("Loading E5 Small...", flush=True)

try:
    model = SentenceTransformer(
        MODEL_NAME,
        cache_folder=str(BASE.parent / "models"),
        device="cpu",
        local_files_only=True
    )
except Exception:
    model = SentenceTransformer(
        MODEL_NAME,
        device="cpu",
        local_files_only=True
    )

print("Encoder ready", flush=True)


# ==========================================
# DOCUMENT READER
# ==========================================

def read_document(path):

    suffix = path.suffix.lower()

    if suffix == ".pdf":

        reader = PdfReader(str(path))

        for i, page in enumerate(reader.pages):
            yield i + 1, page.extract_text() or ""

    elif suffix == ".docx":

        doc = Document(str(path))

        yield 0, "\n".join(
            p.text for p in doc.paragraphs
        )

    else:

        raw = path.read_bytes()

        if raw.startswith(
            (b"\xff\xfe", b"\xfe\xff")
        ):
            text = raw.decode("utf-16")

        else:

            try:
                text = raw.decode("utf-8-sig")

            except UnicodeDecodeError:

                encoding = chardet.detect(
                    raw
                )["encoding"]

                text = raw.decode(
                    encoding or "cp1251"
                )

        yield 0, text


# ==========================================
# TEXT FRAGMENTS
# ==========================================

def split_sentences(text):

    boundary = re.compile(r"""[.!?…]+[»”"')\]]*(?=\s|$)|\n[ \t]*\n""")
    fragments = []
    start = 0
    for end in [*(match.end() for match in boundary.finditer(text)), len(text)]:
        raw = text[start:end]
        sentence = raw.strip()
        if sentence:
            offset = start + len(raw) - len(raw.lstrip())
            fragments.append({"text": sentence, "start": offset, "end": offset + len(sentence)})
        start = end
    return fragments


# ==========================================
# KNOWLEDGE DATABASE
# ==========================================

knowledge = {
    "texts": [],
    "contexts": [],
    "sources": [],
    "pages": [],
    "starts": [],
    "vectors": None,
    "context_vectors": None
}


def documents():

    return sorted(
        p for p in DATA.rglob("*")
        if p.is_file()
        and p.suffix.lower() in EXTENSIONS
    )


INDEX_FIELDS = ("texts", "contexts", "sources", "pages", "starts",
                "vectors", "context_vectors")
CACHE_VERSION = "e5-context-v2"


def build_index():
    started = time.perf_counter()
    previous = {}
    if INDEX.exists():
        with np.load(INDEX, allow_pickle=False) as archive:
            if "version" in archive and archive["version"].item() == CACHE_VERSION:
                hashes = dict(zip(archive["files"], archive["hashes"]))
                source_rows = {}
                for index, source in enumerate(archive["sources"]):
                    source_rows.setdefault(source, []).append(index)
                arrays = {key: archive[key] for key in INDEX_FIELDS}
                for source, indices in source_rows.items():
                    previous[source] = (
                        hashes[source], {key: values[indices] for key, values in arrays.items()}
                    )

    chunks = []
    hashes = {}
    errors = []
    reused = 0
    for path in documents():
        source = str(path.relative_to(DATA))
        try:
            checksum = hashlib.sha256(path.read_bytes()).hexdigest()
            cached = previous.get(source)
            if cached and cached[0] == checksum:
                chunks.append(cached[1])
                hashes[source] = checksum
                reused += 1
                continue
            rows = []
            for page, text in read_document(path):
                sentences = split_sentences(text)
                for i, item in enumerate(sentences):
                    left = sentences[max(0, i - 1)]["start"]
                    right = sentences[min(len(sentences) - 1, i + 1)]["end"]
                    rows.append((item["text"], text[left:right].strip(),
                                 source, page, item["start"]))
            if not rows:
                continue
        except Exception as error:
            errors.append(f"{source}: {error}")
            continue

        batch = {key: np.array(values) for key, values in zip(INDEX_FIELDS, zip(*rows))}
        for text_key, vector_key in (("texts", "vectors"), ("contexts", "context_vectors")):
            batch[vector_key] = model.encode(
                ["passage: " + text for text in batch[text_key]],
                batch_size=32, normalize_embeddings=True, show_progress_bar=True,
            ).astype(np.float32)
        chunks.append(batch)
        hashes[source] = checksum

    arrays = {}
    if chunks:
        arrays = {key: np.concatenate([chunk[key] for chunk in chunks]) for key in INDEX_FIELDS}
    else:
        arrays = {key: np.array([]) for key in INDEX_FIELDS}
    with tempfile.NamedTemporaryFile(dir=CACHE, delete=False) as temporary:
        temporary_path = Path(temporary.name)
        try:
            np.savez_compressed(temporary, **arrays, version=CACHE_VERSION,
                                files=list(hashes), hashes=list(hashes.values()))
            temporary.close()
            os.replace(temporary_path, INDEX)
        finally:
            temporary_path.unlink(missing_ok=True)
    knowledge.update(arrays)
    return {
        "sentences": len(arrays["texts"]), "documents": len(hashes),
        "reused": reused, "errors": errors,
        "seconds": round(time.perf_counter() - started, 2),
    }


def load_index():

    if not INDEX.exists():
        return False

    with np.load(
        INDEX,
        allow_pickle=False
    ) as data:

        for key in [
            "texts",
            "contexts",
            "sources",
            "pages",
            "starts",
            "vectors",
            "context_vectors"
        ]:
            knowledge[key] = data[key]

    print(
        "Knowledge loaded:",
        len(knowledge["texts"]),
        flush=True
    )

    return True


# ==========================================
# SCORE NORMALIZATION
# ==========================================

def normalize(values):

    low = float(values.min())
    high = float(values.max())

    if high - low < 1e-8:
        return np.ones_like(values)

    return (
        values - low
    ) / (high - low)


# ==========================================
# SEMANTIC LEXRANK
# ==========================================

def lexrank(vectors):

    n = len(vectors)

    if n <= 1:
        return np.ones(n)

    similarity = vectors @ vectors.T

    np.fill_diagonal(similarity, 0)

    threshold = max(
        0.0,
        float(
            np.quantile(similarity, 0.8)
        )
    )

    similarity[
        similarity < threshold
    ] = 0

    sums = similarity.sum(
        axis=1,
        keepdims=True
    )

    transition = np.divide(
        similarity,
        sums,
        out=np.zeros_like(similarity),
        where=sums > 0
    )

    transition[
        sums[:, 0] == 0
    ] = 1.0 / n

    rank = np.ones(n) / n

    for _ in range(30):

        updated = (
            0.15 / n
            + 0.85 * transition.T @ rank
        )

        if np.abs(
            updated - rank
        ).sum() < 1e-6:

            rank = updated
            break

        rank = updated

    return rank


# ==========================================
# MAXIMAL MARGINAL RELEVANCE
# ==========================================

def select_fragments(
    vectors,
    relevance,
    count
):

    selected = []

    available = np.ones(
        len(vectors),
        dtype=bool
    )

    redundancy = np.zeros(
        len(vectors),
        dtype=np.float32
    )

    for _ in range(
        min(count, len(vectors))
    ):

        scores = (
            0.85 * relevance
            - 0.15 * redundancy
        )

        scores[~available] = -np.inf

        index = int(np.argmax(scores))

        selected.append(index)

        available[index] = False

        similarities = (
            vectors @ vectors[index]
        )

        # Не выводим почти одинаковые цитаты.

        available[
            similarities >= 0.97
        ] = False

        redundancy = np.maximum(
            redundancy,
            similarities
        )

        if not available.any():
            break

    return selected


# ==========================================
# EXTRACTIVE ANSWER ENGINE
# ==========================================

def answer(query, count=ANSWER_SENTENCES, previous_query=""):

    started = time.perf_counter()

    vectors = knowledge["vectors"]

    if vectors is None or not len(vectors):

        return {
            "error":
                "Сначала обновите базу знаний"
        }

    # Единственный вызов нейросети
    # для нового запроса.

    query_vector = model.encode(
        ["query: " + (f"{query}\n{previous_query}" if previous_query else query)],
        normalize_embeddings=True
    )[0]

    # Сходство отдельных предложений.

    sentence_scores = (
        vectors @ query_vector
    )

    # Сходство окружающего контекста.

    context_scores = (
        knowledge["context_vectors"]
        @ query_vector
    )

    # Совмещаем точность отдельной мысли
    # и информативность её контекста.

    scores = (
        0.8 * sentence_scores
        + 0.2 * context_scores
    )

    eligible = np.flatnonzero(scores >= MIN_SCORE)
    if not len(eligible):
        return {
            "fragments": [], "message": "В базе не найдено достаточно близких фрагментов.",
            "seconds": round(time.perf_counter() - started, 3),
            "neural_calls": 1, "generated_tokens": 0,
        }
    order = np.argsort(scores[eligible], kind="stable")[-CANDIDATES:][::-1]
    ids = eligible[order]

    candidate_vectors = vectors[ids]

    # Центральность найденных мыслей.

    importance = normalize(
        lexrank(candidate_vectors)
    )

    relevance = (
        0.90 * normalize(scores[ids])
        + 0.10 * importance
    )

    # Отбор неповторяющихся предложений.

    chosen = select_fragments(
        candidate_vectors,
        relevance,
        count
    )

    final_ids = [
        int(ids[i]) for i in chosen
    ]

    # Preserve the original order of quotes within each source.
    source_order = {source: i for i, source in reversed(list(enumerate(
        knowledge["sources"][final_ids]
    )))}
    final_ids.sort(key=lambda i: (
        source_order[knowledge["sources"][i]], knowledge["pages"][i], knowledge["starts"][i]
    ))
    results = []

    for index in final_ids:

        results.append({

            # Никакой генерации:
            # непосредственное чтение из базы.

            "text": str(
                knowledge["texts"][index]
            ),

            "context": str(
                knowledge["contexts"][index]
            ),

            "source": str(
                knowledge["sources"][index]
            ),

            "page": int(
                knowledge["pages"][index]
            ),

            "position": int(
                knowledge["starts"][index]
            ),

            "score": round(
                float(scores[index]), 4
            ),

            "fragment_id": index
        })

    return {
        "fragments": results,
        "seconds": round(
            time.perf_counter() - started, 3
        ),
        "neural_calls": 1,
        "generated_tokens": 0
    }


# ==========================================
# WEB INTERFACE
# ==========================================

HTML = """
<!DOCTYPE html>
<html lang="ru">

<head>

<meta charset="UTF-8">

<meta name="viewport"
content="width=device-width, initial-scale=1">

<title>MiniAI Extractive</title>

<style>

* {
    box-sizing: border-box;
}

body {
    margin: 0;
    background: #171717;
    color: #eee;
    font-family: system-ui, sans-serif;
}

header {
    position: sticky;
    top: 0;
    background: #171717;
    padding: 18px;
    border-bottom: 1px solid #333;
    z-index: 1;
}

small {
    color: #999;
}

main {
    max-width: 850px;
    margin: auto;
    padding: 20px 20px 180px;
}

.message {
    margin: 24px 0;
    line-height: 1.7;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
}

.user {
    background: #303030;
    border-radius: 20px;
    padding: 14px 20px;
    max-width: 80%;
    margin-left: auto;
    width: fit-content;
}

.answer {
    padding: 10px 0;
    font-size: 17px;
}

.source {
    color: #aaa;
    font-size: 12px;
    margin-top: 6px;
}

.fragment {
    margin-bottom: 22px;
}

details {
    color: #aaa;
    font-size: 13px;
    margin-top: 7px;
}

summary {
    cursor: pointer;
}

footer {
    position: fixed;
    bottom: 0;
    background: #171717;
    width: 100%;
    padding: 18px;
    border-top: 1px solid #333;
}

form {
    max-width: 850px;
    margin: auto;
    display: flex;
    gap: 10px;
}

textarea {
    flex: 1;
    resize: none;
    background: #282828;
    border: 1px solid #444;
    color: white;
    border-radius: 16px;
    padding: 15px;
    font-size: 16px;
}

button, select {
    background: #333;
    color: white;
    border: 1px solid #555;
    border-radius: 8px;
    padding: 10px 15px;
    cursor: pointer;
}

button:disabled {
    opacity: 0.5;
    cursor: default;
}

#status {
    margin-top: 8px;
    color: #aaa;
    font-size: 12px;
}

</style>

</head>

<body>

<header>

<strong>MiniAI Extractive</strong>



<p>

<button id="indexButton"
onclick="indexKnowledge()">
Обновить знания
</button>

<button onclick="clearChat()">
Новый чат
</button>

<select id="count">
<option value="1">Короткий ответ</option>
<option value="3" selected>Обычный ответ</option>
<option value="7">Подробный ответ</option>
<option value="20">Тезисы</option>
</select>
<label><input type="checkbox" id="followUp"> Учесть предыдущий вопрос</label>

</p>

<div id="status">
Загружено фрагментов: {{ count }}
</div>

</header>

<main id="chat"></main>

<footer>

<form id="form">

<textarea id="question"
rows="2"
placeholder="Задайте вопрос..."
required></textarea>

<button id="send">
Отправить
</button>

</form>

</footer>

<script>

const chat = document.getElementById("chat");
const question = document.getElementById("question");
const send = document.getElementById("send");
const statusText = document.getElementById("status");

let busy = false;
let previousQuery = "";

function addMessage(role, text) {

    const element = document.createElement("div");

    element.className = "message " + role;

    element.textContent = text;

    chat.appendChild(element);

    window.scrollTo(
        0, document.body.scrollHeight
    );

    return element;
}

function clearChat() {

    if (busy) return;

    chat.replaceChildren();
    previousQuery = "";
}

function setBusy(value) {

    busy = value;

    send.disabled = value;

    document.getElementById(
        "indexButton"
    ).disabled = value;
}

async function indexKnowledge() {

    if (busy) return;

    setBusy(true);

    statusText.textContent =
        "Индексирование документов...";

    try {

        const response = await fetch(
            "/api/index",
            {method: "POST"}
        );

        const data = await response.json();

        if (data.error)
            throw new Error(data.error);

        statusText.textContent =
            "Документов: " + data.documents +
            " | Фрагментов: " + data.sentences +
            " | Время: " + data.seconds + " сек." +
            " | Ошибок чтения: " + data.errors.length;

        if (data.errors.length) {

            addMessage(
                "answer",
                data.errors.join("\\n")
            );
        }

    } catch (error) {

        statusText.textContent = error.message;

    } finally {

        setBusy(false);
    }
}

document.getElementById("form")
.addEventListener("submit", async event => {

    event.preventDefault();

    if (busy) return;

    const query = question.value.trim();

    if (!query) return;

    addMessage("user", query);

    question.value = "";

    const result = addMessage(
        "answer",
        "Поиск в локальной базе..."
    );

    setBusy(true);

    try {

        const response = await fetch(
            "/api/chat",
            {
                method: "POST",

                headers: {
                    "Content-Type": "application/json"
                },

                body: JSON.stringify({

                    query: query,
                    previous_query: document.getElementById("followUp").checked ? previousQuery : "",

                    count: Number(
                        document.getElementById(
                            "count"
                        ).value
                    )
                })
            }
        );

        const data = await response.json();

        if (data.error)
            throw new Error(data.error);

        previousQuery = query;
        result.textContent = data.message || "";

        for (const fragment of data.fragments) {

            const block =
                document.createElement("div");

            block.className = "fragment";

            const text =
                document.createElement("div");

            text.textContent = fragment.text;

            block.appendChild(text);

            const source =
                document.createElement("div");

            source.className = "source";

            source.textContent =
                "Источник: " + fragment.source +
                (fragment.page
                    ? " | Страница " + fragment.page
                    : "") +
                " | Сходство: " + fragment.score;

            block.appendChild(source);

            const details =
                document.createElement("details");

            const title =
                document.createElement("summary");

            title.textContent = "Контекст";

            details.appendChild(title);

            const context =
                document.createElement("p");

            context.textContent = fragment.context;

            details.appendChild(context);

            block.appendChild(details);

            result.appendChild(block);
        }

        const stats =
            document.createElement("small");

        stats.textContent =
            "Время: " + data.seconds + " сек." +
            " | Вызовов нейросети: " +
            data.neural_calls +
            " | Сгенерировано токенов: 0";

        result.appendChild(stats);

    } catch (error) {

        result.textContent = error.message;

    } finally {

        setBusy(false);

        window.scrollTo(
            0, document.body.scrollHeight
        );

        question.focus();
    }
});

question.addEventListener(
    "keydown",
    event => {

        if (
            event.key === "Enter"
            && !event.shiftKey
            && !event.isComposing
        ) {

            event.preventDefault();

            if (!busy)
                document.getElementById(
                    "form"
                ).requestSubmit();
        }
    }
);

</script>

</body>
</html>
"""


# ==========================================
# API
# ==========================================

@app.route("/")
def home():

    return render_template_string(
        HTML,
        count=len(knowledge["texts"])
    )


@app.route("/api/index", methods=["POST"])
def index_api():

    try:

        with LOCK:
            result = build_index()

        return jsonify(result)

    except Exception as error:

        return jsonify({
            "error": str(error)
        }), 500


@app.route("/api/chat", methods=["POST"])
def chat_api():

    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify(error="Ожидается объект JSON"), 400

    query = data.get("query", "")
    previous_query = data.get("previous_query", "")
    if not isinstance(query, str) or not isinstance(previous_query, str):
        return jsonify(error="Вопрос и контекст должны быть строками"), 400
    query = query.strip()[:4000]

    if not query:

        return jsonify({
            "error": "Пустой запрос"
        }), 400

    count = data.get("count", ANSWER_SENTENCES)
    if type(count) is not int or not 1 <= count <= 20:
        return jsonify(error="Число фрагментов должно быть целым от 1 до 20"), 400

    try:
        with LOCK:
            result = answer(query, count, previous_query.strip()[:1000])

        return jsonify(result)

    except Exception as error:

        return jsonify({
            "error": str(error)
        }), 500


# ==========================================
# START
# ==========================================

if __name__ == "__main__":

    load_index()

    app.run(
        host="127.0.0.1",
        port=8087,
        debug=False,
        threaded=False
    )

MINIAI_PYTHON

cat > start.sh <<'MINIAI_BASH'
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
exec ../.venv/bin/python app.py
MINIAI_BASH

cat > .gitignore <<'MINIAI_IGNORE'
cache/
__pycache__/
MINIAI_IGNORE

chmod +x start.sh
"$BASE/.venv/bin/python" -m py_compile app.py
echo "MiniAI Extractive: http://127.0.0.1:8087"
exec ./start.sh
