# Neural Network Research Searcher — Xeon / Apple M5

Автономный мониторинг научных статей по нейронным сетям. На M5 используется существующий корпоративный GigaCode, НЕ устанавливать gigacode/xeon-install.sh, локальную модель, CUDA или llama.cpp.

## Задание для агента GigaCode на M5

1. Прочитай этот README и research.py. Проверь git, python3, command -v gigacode и gigacode --help. Не устанавливай ничего и не используй sudo без согласования.
2. Проверь доступ к GitHub командой git ls-remote https://github.com/denis-linux/neural-network-optimization-c.git HEAD. Проверь доступ к export.arxiv.org, huggingface.co и api.openalex.org штатными средствами. Не обходи корпоративные ограничения, не отключай TLS.
3. Проверь реальный неинтерактивный интерфейс установленного GigaCode. Текущий Python вызывает subprocess.run(["gigacode", prompt], capture_output=True, text=True, timeout=650, check=True). Требуется ответ в stdout, без интерактивного меню. Проверь коротким запросом с публичным текстом. Если CLI отличается, адаптируй только этот вызов к документированному интерфейсу. Не заменяй установленный GigaCode.
4. Запусти bash m5-start.sh --once и проверь хотя бы один ANALYZED и локальный отчет. При ошибке покажи причину и исправь совместимость. Затем запусти непрерывный цикл bash m5-start.sh.
5. MCP не обязателен. Источники уже доступны через Python urllib. Если нужен дополнительный поиск, выясни поддерживает ли конкретная версия GigaCode MCP и какие серверы разрешены организацией. Возможные источники: arXiv, Crossref, Semantic Scholar, Europe PMC. Не выдумывай названия пакетов или параметры MCP; проверь официальную документацию и согласуй установку.
6. Не отправляй корпоративные файлы, секреты, логи или результаты на публичный GitHub. Публикация M5 отключена. Если разрешена владельцем и организацией, реализуй отдельный путь отчетов M5, не перезаписывай vkr-results/latest.md Xeon.

## Что делает код

Python 3, стандартная библиотека, SQLite WAL. Получает публичные аннотации из Hugging Face daily papers, arXiv Atom API и OpenAlex; сохраняет ID, заголовок, аннотацию, ссылку. Дубликаты по ID пропускаются. OpenAlex 429 вызывает часовой cooldown. 18 поисковых тематик, обработка очереди партиями по 20. Модель возвращает Markdown, не JSON. Проверяются восемь разделов и наличие 16 направлений применимости: Vision, NLP, embedded, mobile, robotics, CPU, GPU/NPU, training, memory, energy, architectures, speech, time series, generative AI, RL, scientific ML. Результаты авторов необходимо отличать от гипотез переноса; отсутствие измерений на мобильном устройстве не означает доказанную применимость. Исходная аннотация включена в отчет. Полные PDF не скачиваются. Охват не исчерпывающий.

## Запуск macOS

```bash
bash m5-start.sh --once
bash m5-start.sh
```

Локальные данные: ~/neural-searcher-m5/research.db и reports/latest.md. Можно изменить RESEARCH_HOME. Для фонового запуска после успешного теста:

```bash
mkdir -p "$HOME/neural-searcher-m5"
nohup bash m5-start.sh > "$HOME/neural-searcher-m5/searcher.log" 2>&1 < /dev/null &
tail -f "$HOME/neural-searcher-m5/searcher.log"
```

Запускай только один экземпляр на каталог данных. Остановка foreground: Ctrl+C. Не используй Linux-скрипты start-install.sh и shortcuts-install.sh на macOS: они предполагают Linux flock и другие особенности. На Xeon прежний запуск остается без изменений.

## Ограничения

M5 CLI и сеть пока не проверены. Если GitHub или публичные API недоступны, сообщи об этом и используй только разрешенные организацией источники. Root не гарантирует сетевой доступ. Не требуется GitHub CLI, MCP, Homebrew или pip для базового запуска. 
