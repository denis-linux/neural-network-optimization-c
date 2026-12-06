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
