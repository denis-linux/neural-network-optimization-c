# Integer LLM V1

Экспериментальная авторегрессионная модель с обучаемым attention, целочисленным ядром C11 и обучением с учителем. CPU-only, INT32/INT64, масштаб 65536. Python используется для подготовки данных и интерфейса.

## Установка

```bash
curl -fL https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/install_integer_llm.sh -o install_integer_llm.sh
bash install_integer_llm.sh
```

Установщик скачивает Russian Turbo Alpaca и Alpaca Cleaned и запускает первоначальное обучение. Требуются Python 3, curl и компилятор C11. Существующая установка не перезаписывается.

```bash
~/integer-llm-v1/start.sh train --steps 1000000
~/integer-llm-v1/start.sh play --online 64 --top-k 5
~/integer-llm-v1/start.sh eval --steps 10000
```

Команда `/teach Правильный ответ` в чате позволяет исправить предыдущий ответ. Для сравнения случайности и непрерывного обучения используются `--top-k 1` или `5` и `--online 0` или `64`.

## Ограничения

Малый экспериментальный прототип, не эквивалент современной большой LLM. Качество на полном корпусе, скачивание данных и производительность на MacBook Intel ещё требуют проверки. Эталонные ответы датасетов преимущественно синтетические.

## Режим учителя

Новые установки уже включают `teach`. Для существующих установок:

```bash
curl -fL https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/update_integer_llm_teach.sh -o /tmp/update_integer_llm_teach.sh
bash /tmp/update_integer_llm_teach.sh
~/integer-llm-v1/start.sh teach
```

Вводите вопрос User и эталонный ответ AI. `/quit` завершает режим. Веса и словарь сохраняются. `teach --steps 1024` увеличивает число обновлений на пример.

## V1.2 Adaptive Play

Requires the replay update. Install `update_replay.sh`, then `update_adaptive.sh`. Run `~/integer-llm-v1/start.sh adaptive --adapt-steps 4096 --general-steps 128 --top-k 1`. Training happens before generation using existing weights, general corpus and teacher replay. Exact previously taught questions receive additional supervised updates. `/teach ANSWER` adds explicit feedback, `/check` evaluates memorized examples. This is an experimental adaptation protocol, not evidence of generalization or superiority over FP32.

## V1.3 Semantic Adaptive Learning

After installing V1.2 (`update_adaptive.sh`), run:

```bash
curl -fL --http1.1 --retry 5 https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/update_semantic.sh -o /tmp/update_semantic.sh && bash /tmp/update_semantic.sh
~/integer-llm-v1/start.sh semantic
```

The installer compiles a C11 integer bigram matcher and runs matching self-tests before patching app.py. Python normalizes Unicode and maps a small explicit synonym dictionary; this is lexical retrieval with hand-authored synonym rules, not an embedding model. It searches human teacher examples only. General corpus and teacher replay update the persistent model. A confidently matched novel question receives local supervised adaptation on a temporary checkpoint using the retrieved target; only explicitly taught examples persist. Generated output comes from the C11 model, not direct answer lookup. Use `/teach ANSWER` to approve/correct a novel question. Ambiguous matches are skipped. Options: `--adapt-steps 4096 --general-steps 128 --top-k 1 --threshold 700 --margin 100`. Backups preserve the previous model and app. Do not run multiple training sessions on the same checkpoint simultaneously.

Evaluation: compare `adaptive` and `semantic` on paraphrases from the same starting checkpoint. The greeting synonym rule is hand-authored and cannot establish general language understanding. Mac execution and generated answer quality remain to be tested.

## V1.4 — supervised learned semantic matcher

Requires the working V1.3 installation. Run `install_semantic_v14.sh` to compile the independent integer perceptron, run its synthetic smoke test, stream labeled ParaPhraser, MASSIVE ru-RU and Ru-HNP datasets, train and evaluate. Python 3.9+ prepares Unicode hashed features; all classifier weight updates and scoring run in C11 using integers. No GPU or PyTorch required. Same-intent MASSIVE pairs are weak similarity labels, not guaranteed paraphrases. ParaPhraser near-paraphrases are treated as negatives for strict answer transfer. Dataset download/schema failures are printed; inspect the log for actual coverage. The classifier is not a calibrated semantic probability or embedding model.

```bash
curl -fL --http1.1 --retry 5 https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/install_semantic_v14.sh -o /tmp/install_semantic_v14.sh && bash /tmp/install_semantic_v14.sh
~/integer-llm-v1/semantic14.sh train --epochs 20
~/integer-llm-v1/semantic14.sh eval
~/integer-llm-v1/semantic14.sh play
```

Original `start.sh semantic` is unchanged. V1.4 play uses the trained matcher only as a fallback to V1.3 and retains temporary-weight adaptation for inferred matches. Additional training updates `data/semantic_v14/matcher.bin`. Existing LLM weights and teacher dataset are not overwritten by installation. Dialogue generator training remains separate (`fit-teacher`, `train`, and adaptive play); this release does not import additional dialogue corpora. Synthetic smoke test runs on installation; actual dataset download and held-out accuracy require execution on the user's machine.

## AALM — Approximate Adaptive Language Model

Independent C11 implementation of binary VSA/BSC operations (XOR binding, permutation, majority bundling, Hamming distance), inspired by [TorchHD](https://www.jmlr.org/papers/v24/23-0300.html). No TorchHD/PyTorch runtime dependency or copied upstream code. Existing V1.3 installation and saved vocabulary required. Reuses supervised teacher examples and V1.5 train.jsonl if present, not the held-out test file. Exact text remains in external memory. 1024-bit addresses use nested 64-bit blocks; Hamming lower-bound pruning preserves the best two distances and winning index versus full search. Search costs include process/serialization overhead. This is not a trained semantic embedding model.

```bash
curl -fL --http1.1 --retry 5 https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/install_aalm.sh -o /tmp/install_aalm.sh && bash /tmp/install_aalm.sh
~/integer-llm-v1/aalm.sh play
~/integer-llm-v1/aalm.sh teach
~/integer-llm-v1/aalm.sh train --steps 100000
~/integer-llm-v1/aalm.sh bench
```

The installer compiles C11, runs smoke tests, builds the index, benchmarks full versus early Hamming search, and opens adaptive chat. Uses independent `data/aalm/model.bin`, preserving original weights. Explicit user teaching is shared through corrections.jsonl. Inferred labels are trained on temporary checkpoints only. `/teach ANSWER` explicitly confirms or corrects a response. Similarity is not truth; numeric/negation guards and ambiguity margins reduce but do not eliminate incorrect associations. Default local adaptation budget 16384 updates, block size 4096, stops on exact target reproduction. The supplied target is known at adaptation time; reproduction does not prove generalization. Existing datasets are reused, not downloaded again. Do not run simultaneous writers. Installer readback verified; on-device tests and comparative quality remain pending.

## AALM-EQ V1 — quantization utility boundary

```bash
curl -fL --http1.1 --retry 5 https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/install_aalm_eq.sh -o /tmp/install_aalm_eq.sh && bash /tmp/install_aalm_eq.sh
~/integer-llm-v1/eq.sh sweep --samples 50000
~/integer-llm-v1/eq.sh play --quant int3
```

Uses one frozen AALM checkpoint (falls back to original model.bin), post-training per-tensor quantization, INT32/8/6/4/3/2, ternary and binary. INT2 uses four symmetric levels; ternary uses two physical bits per code. Actual packed files and dequantized fixed-point checkpoints are saved under data/aalm_eq. No compressed execution or memory/speed improvement is claimed: the original C11 kernel executes unpacked INT32 weights. All variants use identical sampled positions per split. Existing held-out corpus is partitioned by input token prefix for validation selection and subsequent test; this cannot establish independence from every previous experiment. Selection heuristic: retain at least 80% of INT32 accuracy improvement above training-corpus majority-token baseline and 70% of its mean target probability on validation; teacher exact reproduction is reported separately. If no compressed mode passes, report NONE. No adaptation or HDC retrieval during this baseline. The next smaller failed storage tier is an experimental compensation candidate, not an optimality claim. Source hash verified unchanged by sweep. Reports: data/aalm_eq/results.csv and report.json. Installer compiles Python source and runs packing self-tests on the target machine; full execution remains pending.

## AALM-EQ V2 — INT3 compensation laboratory

```bash
curl -fL --http1.1 --retry 5 https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/main/Integer_LLM_V1/install_eq_lab.sh -o /tmp/install_eq_lab.sh && bash /tmp/install_eq_lab.sh
~/integer-llm-v1/eq_lab.sh --queries 40 --steps 1024 --seeds 3
```

Requires existing AALM and EQ sweep files. Tests frozen INT32/4/3, three direct grid-constrained SGD update rules (nearest rounding, stochastic rounding, probabilistic single-level movement) crossed with random or HDC-selected support examples, and retrieval-only control. Inspired by https://arxiv.org/abs/2412.04787, https://arxiv.org/abs/2009.13108 and https://arxiv.org/abs/2305.18466; not exact reproductions. All adaptive trials start from same INT3 checkpoint, with immutable per-tensor scales, no persistent master weights. Training uses unpacked integer grid values and wider gradients; no packed arithmetic speedup claimed. Separate RNG for sampling and rounding. Held-out target used only for scoring; exact decoded held-out questions excluded from support corpus. Character edit similarity and exact equality to INT32 and reference labels reported separately. These are not semantic quality metrics. Validation default; use --split test only after choosing settings. Timing excludes shared retrieval/indexing. CSV files under data/eq_lab. Smoke tests run on target installation; full experimental execution not yet verified by author.
