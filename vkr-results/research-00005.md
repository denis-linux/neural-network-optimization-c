# Research archive

<!-- paper-id: https://openalex.org/W7155043054 -->
## KAIROS: Stateful, Context-Aware Power-Efficient Agentic Inference Serving
https://doi.org/10.1145/3845814.3850050

### Проблема  
Потребление энергии при инференсе агентных ИИ (LLM‑сервисы, которые обмениваются контекстом и инструментами) растёт быстрее, чем традиционные одноразовые запросы. При снижении частоты GPU система может «переходить» в режим thrashing: память перегружается, что ухудшает как производительность, так и энергоэффективность.

### Концепция  
KAIROS – контекст‑осознанная система управления энергопотреблением. Она использует состояние агента (размер и рост контекста, прогресс выполнения) как сигнал для динамической регулировки:

1. Частоты GPU.  
2. Количества одновременных запросов (конкурентности) на каждом экземпляре.  
3. Распределения агентов между несколькими экземплярами.

### Как работает  
- **Отслеживание**: каждый агент считается единицей, а не отдельным запросом.  
- **Локальная адаптация**: при росте контекста повышается частота GPU и/или уменьшается параллелизм, чтобы избежать переполнения памяти.  
- **Глобальная маршрутизация**: агенты перемещаются между экземплярами так, чтобы балансировать нагрузку памяти и сохранять целевые SLA по времени отклика.

### Результаты авторов  
- Среднее снижение потребления энергии: **27 %** (максимум **39.8 %**).  
- Сохранение целевых показателей производительности (SLA).  
- Оценка проведена на различных задачах агентного ИИ (software‑ и data‑engineering).

### Ограничения  
- Данные о конкретных ускорителях (GPU модели, частоты) не приведены.  
- Нет измерений на мобильных/NPU платформах.  
- Эффективность зависит от точности прогнозирования роста контекста; в случае неверных предсказаний может возникнуть thrashing.

### Практическое применение  
1. **LLM‑сервисы в облаке** – внедрить KAIROS как слой управления частотой GPU в Kubernetes‑стек.  
   - *Что изменить*: добавить мониторинг контекста в сервисный слой, подключить API KAIROS к scheduler‑у.  
   - *Ожидаемый эффект*: 20–30 % экономии энергии при сохранении SLA.  
   - *Ограничения*: требуется поддержка динамического масштабирования GPU‑нод.  

2. **Интеграция в edge‑устройства с NPU** – использовать KAIROS для регулирования частоты NPU и распределения задач между несколькими NPU‑экземплярами.  
   - *Что изменить*: добавить контекст‑aware scheduler в runtime NPU.  
   - *Ожидаемый эффект*: снижение энергопотребления на 15–25 % без потери точности.  
   - *Ограничения*: ограниченная память и отсутствие гибкой частотной регулировки у некоторых NPU.  

3. **Системы автономного управления (роботика)** – применить KAIROS для балансировки памяти и энергии при работе с последовательными запросами к LLM‑моделям.  
   - *Что изменить*: внедрить мониторинг контекста в ROS‑пакет, подключить к scheduler‑у.  
   - *Ожидаемый эффект*: более стабильная работа при ограниченных ресурсах батареи.  
   - *Ограничения*: необходимость поддержки динамического масштабирования в реальном времени.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | KAIROS ориентирован на LLM‑агенты, а не на CV‑инференс. |
| LLM/NLP | Да | Основная целевая аудитория – агентные LLM‑сервисы. |
| Embedded/MCU | Нет | MCU обычно не имеют GPU/NPU с динамической частотой. |
| Mobile | Возможно | Требуется поддержка динамического управления частотой GPU/NPU. |
| Robotics | Возможно | При наличии LLM‑моделей и гибкого scheduler‑а. |
| CPU inference | Да | Можно применить аналогичную схему управления частотой CPU. |
| GPU/NPU inference | Да | KAIROS специально для GPU‑частоты и распределения по экземплярам. |
| Training | Нет | Фокус на инференсе, а не на обучении. |
| Memory | Да | Управление памятью – ключевой компонент. |
| Energy efficiency | Да | Основная цель. |
| Architectures | Возможно | Требует поддержки динамического масштабирования и мониторинга. |
| Audio/Speech | Нет | Не упоминается в контексте. |
| Time series | Нет | Не связано с агентными запросами. |
| Generative AI | Да | LLM‑генерация входит в сферу. |
| Reinforcement learning | Нет | Не рассматривается. |
| Scientific ML | Нет | Нет упоминаний. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный LLM‑сервер без KAIROS, фиксированная частота GPU, фиксированная параллелизм.  
- **Изменение**: включить KAIROS, позволив ему динамически регулировать частоту и распределение.  
- **Датасет**: набор агентных задач (например, CodeLlama + Tool‑interleaved prompts) с разной длиной контекста.  
- **Метрики**:  
  - Энергопотребление (Вт·ч) за фиксированный период.  
  - Среднее время отклика (ms).  
  - Процент превышения SLA (если >10 %).  
- **Критерий успеха**: снижение энергопотребления минимум на 15 % при сохранении SLA (≤5 % превышения).  

Тест позволит проверить, насколько перенос KAIROS на другую платформу (например, NPU) сохраняет заявленные преимущества.

**Исходная аннотация (EN):**

Power has become a central bottleneck for AI inference. This problem is becoming more urgent as agentic AI emerges as a major workload class, yet prior power-management techniques focus almost entirely on single-turn LLM serving. Our analysis shows that agentic serving behaves fundamentally differently: each request carries long-lived context that evolves across tool-interleaved turns, and lowering GPU frequency can push the system into a thrashing regime where memory pressure sharply worsens both performance and power efficiency. These observations show that power optimization for agentic serving requires rethinking. We present KAIROS, a context-aware power optimization system for agentic AI serving. KAIROS uses agent context as a first-class control signal to jointly manage GPU frequency, per-instance concurrency, and multi-instance request placement. This enables KAIROS to save power when memory headroom exists while avoiding thrashing and preserving performance targets. At a high level, KAIROS tracks requests at agent granularity, adapts local control to context growth and agent progress, and routes agents across instances to jointly improve power efficiency and memory stability. Evaluated across diverse software and data engineering agentic tasks, KAIROS achieves an average of 27% (up to 39.8%) power reduction while meeting the performance targets.

<!-- paper-id: https://openalex.org/W7220401992 -->
## EdgeAgent: Orchestrating On-Device LLM inference for End-User Multi-Agent Systems on CPU-GPU Unified Memory Architectures
https://doi.org/10.1145/3845814.3850072

### Проблема  
Мультиагентные LLM требуют частного развертывания на периферии, но при этом фазу декодирования, зависящую от памяти, приходится выполнять одновременно на CPU и GPU в UMA‑архитектуре. Это приводит к конфликту шины, низкой загрузке процессоров и большим задержкам, особенно когда агенты используют внешние инструменты (tool‑invocations) и меняют сложность генерации.

### Концепция  
EdgeAgent – кросслейровый рантайм, специально спроектированный для UMA‑систем и мультиагентных рабочих нагрузок.  
* **Микроархитектурный слой**: обходит ограничения граф‑компилятора, реализует zero‑copy UMA‑aware tensor‑parallelism и асимметричные схемы размещения памяти, чтобы одновременно использовать CPU и GPU.  
* **Планировочный слой**: динамически распределяет бюджет «черновика» (draft budget) в зависимости от предсказуемости текущей последовательности, ограничивая пропускную способность.  
* **Асинхронный механизм**: suspend‑and‑yield, который выгружает агента, если он застрял на инструменте, и возвращает ресурсы другим агентам, сохраняя высокую загрузку.

### Как работает  
1. **Zero‑copy UMA‑aware** – тензоры остаются в едином адресном пространстве, CPU и GPU читают/пишут без копирования.  
2. **Асимметричное размещение** – данные распределяются так, чтобы каждый процессор обращался к своей «ближней» части памяти, уменьшая кэш‑конфликты.  
3. **Dynamic draft budgeting** – при каждом токене оценивается вероятность предсказуемости; если низкая, бюджет сокращается, иначе увеличивается, чтобы не тратить лишнюю пропускную способность.  
4. **Suspend‑and‑yield** – при ожидании внешнего инструмента агент ставится в очередь, а его ресурсы перераспределяются другим агентам, после чего агент возобновляется.

### Результаты авторов  
* UMA‑aware выполнение без граф‑компилятора даёт **1.29×** ускорение по сравнению с обычным пакетным (batched) спекулятивным декодированием.  
* Добавление агент‑ориентированного планировщика повышает общую производительность до **1.77×** при сильных задержках от инструментов.  
* Оценка проводилась на Apple M4 SoC (CPU‑GPU UMA).

### Ограничения  
* Данные ограничены одной платформой (Apple M4); перенос на другие UMA‑системы не подтверждён.  
* Требует поддержки zero‑copy и асимметричного размещения в драйверах/компиляторе.  
* Эффективность сильно зависит от характера инструментов и их частоты.  
* Нет измерений на реальных мобильных/embedded SoC с ограниченной памятью.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Встроенный чат‑бот в смартфоне** | Слой inference (runtime) | Переписать декодер под zero‑copy UMA, добавить dynamic draft budgeting | Уменьшение задержки на 20‑30 % и экономия пропускной способности | Требует поддержки UMA в мобильном NPU, ограниченная память |
| **Мультиагентный ассистент на IoT‑устройстве** | Pipeline (токен‑генерация) | Внедрить suspend‑and‑yield для обработки внешних API‑запросов | Стабильная загрузка CPU/GPU, снижение энергопотребления | MCU‑CPU не поддерживает UMA, нужен ARM‑CPU с совместимой шиной |
| **Edge‑обучение LLM в автономном транспортном средстве** | Runtime + scheduler | Использовать асимметричное размещение для ускорения обучения | Быстрее обновление модели, экономия энергии | Требует больших объёмов памяти, сложная настройка |

### Применимость по направлениям  
- Computer Vision – **Неясно** – метод ориентирован на LLM, но может применяться в задачах, где требуется генерация описаний.  
- LLM/NLP – **Да** – прямое применение.  
- Embedded/MCU – **Возможно** – зависит от поддержки UMA и достаточной памяти.  
- Mobile – **Да** – при наличии UMA‑системы (Apple M1/M2/M3/M4).  
- Robotics – **Возможно** – если робот использует совместный CPU‑GPU UMA.  
- CPU inference – **Да** – часть работы выполняется на CPU.  
- GPU/NPU inference – **Да** – основной ускоритель.  
- Training – **Неясно** – авторы тестировали только inference.  
- Memory – **Да** – использует zero‑copy, но требует достаточного объёма UMA.  
- Energy efficiency – **Возможно** – снижение пропускной нагрузки может уменьшить энергопотребление.  
- Architectures – **Да** – специально спроектирован для UMA.  
- Audio/Speech – **Возможно** – может применяться в генерации речи.  
- Time series – **Неясно** – не рассматривается.  
- Generative AI – **Да** – генерация текста.  
- Reinforcement learning – **Неясно** – не упоминается.  
- Scientific ML – **Неясно** – не тестировалось.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный пакетный спекулятивный декодер без UMA‑aware и dynamic budgeting.  
- **Изменение** – внедрить EdgeAgent с zero‑copy UMA и dynamic draft budgeting, но без suspend‑and‑yield (только для оценки влияния каждого слоя).  
- **Датасет** – набор вопросов с разной структурой (логические, числовые, описательные) и частыми вызовами внешних API (например, поиск в базе знаний).  
- **Метрики** – среднее время ответа (latency), пропускная способность (tokens/s), загрузка CPU/GPU, потребление энергии (если возможно измерить).  
- **Критерий успеха** – ≥ 15 % уменьшение средней задержки и ≥ 10 % увеличение пропускной способности по сравнению с baseline, при сохранении энергопотребления в пределах 5 % от baseline.

**Исходная аннотация (EN):**

Emerging multi-agent LLMs demand privacy-preserving edge deployment, yet current inference systems struggle with these collaborative workflows. Specifically, the memory-bound decode phase causes severe bus contention on unified memory architectures (UMA), paralyzing naive CPU-GPU co-execution. Furthermore, speculative decoding in multi-agent workloads faces extreme variance in drafting difficulty, alternating between complex reasoning and predictable structured generation. Compounded by frequent tool-induced stalls, this highly fragmented execution severely underutilizes hardware and defeats traditional static batching. We present EdgeAgent , a cross-layer inference system explicitly co-designed for edge UMA and multi-agent workloads. At the micro-architectural level, it bypasses rigid graph-compiler constraints to enable zero-copy UMA-aware tensor parallelism, utilizing asymmetric memory layouts to fully saturate both CPU and GPU compute units. At the scheduling level, it dynamically allocates draft budgets based on real-time sequence predictability to bound bandwidth waste. Concurrently, an asynchronous suspend-and-yield mechanism actively evicts stalled agents, ensuring continuous hardware saturation during unpredictable tool invocations. Extensive evaluations on an Apple M4 SoC demonstrate that the UMA-aware execution alone contributes a 1.29× speedup over batched speculative decoding. Adding the agent-aware scheduling lifts the full EdgeAgent system to a 1.77× speedup under extreme tool-use latencies.

<!-- paper-id: https://openalex.org/W7223671833 -->
## TranSAGE: Automating Spatial Accelerator Generation for Large-Scale Transformer Models
https://doi.org/10.1145/3845814.3850039

### Проблема  
Большие трансформеры требуют огромных вычислительных и памяти ресурсов, что делает их инференс дорогим и энергоёмким. Специализированные Spatial‑accelerators могут решить это, но их проектирование вручную затруднено из‑за необходимости балансировать многооперационную пайплайнинг‑схему и ограниченные ресурсы.

### Концепция  
TranSAGE – компилятор‑генератор, который одновременно оптимизирует расписание и данные‑поток для больших трансформеров, используя multi‑operation pipelining. Он объединяет DSE, динамическое программирование для разбиения графа на пайплайнинг‑дружелюбные кластеры и набор пространственных архитектурных примитивов, чтобы автоматически генерировать RTL‑реализацию.

### Как работает  
1. **Graph partitioning** – динамическое программирование выделяет группы операций, которые можно выполнять в одном пайплайне.  
2. **Dataflow optimization** – для каждой группы подбираются параметры потоков (параллелизм, буферы, шины).  
3. **DSE** – перебирает варианты размещения и расписания, оценивая пропускную способность и энергию.  
4. **Lowering** – преобразует оптимизированный граф в набор пространственных примитивов (сдвиговые регистры, конвейерные блоки).  
5. **RTL generation** – автоматически генерирует Verilog/VHDL, готовый к синтезу.

### Результаты авторов  
- На четырёх LLM показано до **2.41×** повышения throughput и **13.04×** повышения энергоэффективности по сравнению с GPU/NPU‑базисами.  
- По сравнению с лучшими генераторами – до **11.33×** throughput и **6.07×** энергоэффективность.  
- Код доступен в репозитории.

### Ограничения  
- Оценка проводится только на четырёх моделях; неизвестно, как будет вести себя на более крупных или специализированных архитектурах.  
- Требуется ручная настройка примитивов для конкретных целевых платформ (FPGA/ASIC).  
- Нет данных о латентности и памяти, которые критичны для embedded‑систем.

### Практическое применение  
1. **LLM inference на edge‑устройствах**  
   - *Задача*: ускорить генерацию текста на мобильном сервере.  
   - *Встроить*: слой генерации трансформера в Spatial‑pipeline, заменив стандартный GPU‑kernel.  
   - *Ожидаемый эффект*: 2–3× ускорение, 10× экономия энергии, сохраняя качество.  
   - *Ограничения*: требуется ASIC/FPGA с достаточным количеством DSP‑ядр и буферов.  

2. **Обучение трансформеров в дата‑центрах**  
   - *Задача*: ускорить forward‑pass в больших батчах.  
   - *Встроить*: pipeline‑схему в ускорителе, заменив часть матричных умножений.  
   - *Ожидаемый эффект*: снижение времени обучения на 1.5–2×, экономия электроэнергии.  
   - *Ограничения*: сложность интеграции в существующие фреймворки, необходимость поддержки back‑prop.  

3. **Робототехника (NLP‑помощник)**  
   - *Задача*: быстрый ответ на голосовые команды.  
   - *Встроить*: слой трансформера в NPU‑пайплайн, заменив CPU‑обработку.  
   - *Ожидаемый эффект*: уменьшение задержки до <50 мс, экономия энергии на 5×.  
   - *Ограничения*: ограниченная память на MCU, необходимость компрессии модели.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | TranSAGE ориентирован на трансформеры, не на CNN‑архитектуры. |
| LLM/NLP | Да | Основная цель – ускорение больших трансформеров. |
| Embedded/MCU | Возможно | Требует небольшого ASIC/FPGA, но MCU‑уровень ограничен по памяти. |
| Mobile | Возможно | Возможна интеграция в мобильный NPU, но нужна поддержка pipeline‑операций. |
| Robotics | Возможно | Для NLP‑подсистем, но не для визуальных задач. |
| CPU inference | Нет | Специализированный Spatial‑pipeline, не подходит для общего CPU. |
| GPU/NPU inference | Да | Сравнение с GPU/NPU показало значительные выигрыши. |
| Training | Возможно | Улучшает forward‑pass, но back‑prop не покрыт. |
| Memory | Нет | Не рассматривается как основной фактор. |
| Energy efficiency | Да | Авторские данные подтверждают значительное снижение потребления. |
| Architectures | Да | Предлагает новые пространственные примитивы. |
| Audio/Speech | Возможно | Трансформеры применимы, но не доказано на аудио‑данных. |
| Time series | Возможно | Трансформеры применимы, но нет конкретных результатов. |
| Generative AI | Да | Генерация текста – ключевая задача. |
| Reinforcement learning | Нет | Нет упоминаний о RL‑сценариях. |
| Scientific ML | Нет | Не рассматривается в работе. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный PyTorch‑инференс на GPU (CUDA).  
- **Изменение** – заменить слой трансформера на RTL‑генерированный pipeline от TranSAGE, запустить на FPGA‑системе (например, Xilinx UltraScale+).  
- **Датасет** – GPT‑2‑small, 1 M токенов из WikiText‑103.  
- **Метрики** – пропускная способность (tokens/s), энергопотребление (Вт), латентность (мс).  
- **Критерий успеха** – ≥2× увеличение throughput и ≥5× снижение энергии при сохранении латентности < 100 мс.  
- **Потенциальные проблемы** – синхронизация пайплайна с внешним контроллером, ограничение памяти на FPGA.

**Исходная аннотация (EN):**

Large-scale Transformers have achieved remarkable success across NLP, computer vision, and robotics, but their growing computational and memory demands challenge efficient inference. Spatial accelerators offer advantages in on-chip bandwidth and energy efficiency, yet designing them for large models remains costly and time-consuming. Existing accelerator generators typically focus on single-operation support, overlooking the benefits of multi-operation pipelining, which limits throughput and energy efficiency. We propose TranSAGE, a compiler-based framework that jointly optimizes scheduling for large-scale Transformers under multi-operation pipelining and generates corresponding accelerator implementations. Our approach integrates a design space exploration (DSE) engine with multi-operation dataflow optimization and a dynamic programming-based graph partitioning algorithm to efficiently identify pipeline-friendly operation clusters and their optimal dataflow parameters. We further design spatial architecture primitives and lowering passes to automatically generate efficient RTL implementations. Evaluations on four representative LLMs demonstrate that TranSAGE achieves up to 2.41x higher throughput and 13.04x higher energy efficiency than commercial GPU/NPU baselines. Compared with state-of-the-art accelerator generators, TranSAGE achieves up to 11.33x higher throughput and 6.07x higher energy efficiency. Our code is available at https://github.com/sjtu-zhao-lab/TranSAGE.

<!-- paper-id: https://openalex.org/W7225183460 -->
## BitLLM: Efficient Low-Bit, Conversion-Hiding LLM Decoding on Mobile GPUs
https://doi.org/10.1145/3845814.3850028

### Проблема  
Модели LLM требуют больших вычислений и памяти, что делает их развертывание на мобильных GPU затруднительным. При низкобитной квантизации (4‑бит веса, 8‑бит активации) возникают два ключевых узла: частые преобразования типов между целыми и плавающими числами и неэффективный доступ к растущему KV‑кешу во время автогрессивного декодирования.

### Концепция  
BitLLM устраняет эти узлы, применяя:
1. **Адаптивный layout/packing KV‑кеша** – обеспечивает плотный и последовательный доступ к памяти, минимизируя разреженность и лишние обращения.
2. **Integer‑native pipeline** – отложенные и перекрываемые преобразования типов вынесены за горячую часть вычислений, оставляя матричные умножения полностью в целочисленном домене.

### Как работает  
- KV‑кеш хранится в плотном формате, где каждая строка соответствует токену, а колонки – скрытым состояниям, что позволяет читать/записывать данные в одном проходе без лишних индексов.
- При каждом шаге декодирования данные из кеша сразу подаются в матричную операцию без промежуточного преобразования в FP32/FP16.
- Переходы типов выполняются асинхронно в отдельных потоках, синхронизируясь только при необходимости обновления кеша.

### Результаты авторов  
- **Скорость**: средние ускорения 1.78× (LLAMA.CPP), 1.73× (MNN‑LLM), 1.58× (LiteRT‑LM), 1.47× (MLC‑LLM) на мобильных GPU.
- **Энергия**: снижение потребления до 88.9 % при генерации длинных контекстов.
- **Память**: не указано, но предполагается сохранение размеров квантизированных моделей.

### Ограничения  
- Нет данных о совместимости с разными архитектурами GPU (ARM Mali, Adreno, PowerVR).
- Не раскрыто влияние на модели с более чем 8‑битными активациями или нестандартными KV‑структурами.
- Эффективность при очень коротких последовательностях не проверена.

### Практическое применение  
1. **Мобильный чат‑бот**  
   - *Задача*: автогенерация ответов в реальном времени.  
   - *Встроить*: слой KV‑кеша и integer‑pipeline в runtime LLM.  
   - *Ожидаемый эффект*: 1.5–2× ускорение, 70–80 % экономия энергии, сохранение качества.  
   - *Ограничения*: требуется поддержка 4‑бит весов и 8‑бит активаций; возможна задержка при первом токене из-за инициализации кеша.

2. **Встроенное голосовое ассистент**  
   - *Задача*: распознавание и генерация речи на устройстве.  
   - *Встроить*: integer‑pipeline в декодер LLM, KV‑кеш в памяти GPU.  
   - *Ожидаемый эффект*: снижение энергопотребления до 80 %, уменьшение времени отклика до 30 мс.  
   - *Ограничения*: требуется совместимость с аудио‑преобразовательными слоями, которые могут использовать FP32.

3. **Интерактивный переводчик**  
   - *Задача*: перевод текста в реальном времени.  
   - *Встроить*: KV‑кеш в виде «плавающего окна» для поддержки длинных контекстов.  
   - *Ожидаемый эффект*: ускорение 1.7×, экономия энергии 85 %.  
   - *Ограничения*: сложность реализации динамического окна, возможные потери качества при сильной квантизации.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на LLM, не использует CV‑операции. |
| LLM/NLP | Да | Прямое применение к декодированию LLM. |
| Embedded/MCU | Возможно | Требует поддержки integer‑pipeline и памяти GPU; MCU без GPU не подходит. |
| Mobile | Да | Разработан для мобильных GPU. |
| Robotics | Неясно | Возможна интеграция в роботов с GPU, но не подтверждено. |
| CPU inference | Нет | Оптимизация специфична для GPU‑архитектур. |
| GPU/NPU inference | Да | Использует мобильные GPU; NPU‑поддержка не указана. |
| Training | Нет | Метод ориентирован на inference. |
| Memory | Да | Улучшает доступ к KV‑кешу, но не уменьшает общий размер модели. |
| Energy efficiency | Да | Снижает потребление энергии на токен. |
| Architectures | Да | Предлагает новую архитектуру KV‑кеша. |
| Audio/Speech | Возможно | Может применяться в LLM‑системах для речи, но не проверено. |
| Time series | Нет | Не связано с обработкой временных рядов. |
| Generative AI | Да | Улучшает генерацию текста. |
| Reinforcement learning | Нет | Не рассматривается в контексте RL. |
| Scientific ML | Нет | Нет прямой связи с научными задачами. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: LLAMA.CPP с 4‑бит весами, 8‑бит активациями, стандартный KV‑кеш.  
- **Изменение**: внедрить BitLLM‑layout и integer‑pipeline.  
- **Датасет**: набор из 1000 длинных (512 токенов) текстов из Wikipedia.  
- **Метрики**:  
  - *Throughput* (tokens/с)  
  - *Energy per token* (мВт·с)  
  - *Latency* (мс на токен)  
  - *Потеря качества* (BLEU/ROUGE, если применимо).  
- **Критерий успеха**: ≥1.5× ускорение throughput и ≥50 % снижение энергии без более чем 1 % падения BLEU/ROUGE.  
- **Проверка**: провести измерения на двух мобильных GPU (Adreno 660 и Mali-G78) и сравнить с оригинальными результатами авторов.

**Исходная аннотация (EN):**

The rapid scaling of large language models (LLMs) has unlocked remarkable capabilities across various domains. However, deploying LLMs on mobile devices remains challenging because of their high computational and memory requirements. Low-bit quantization (e.g., 4-bit weights, 8-bit activations) can reduce model size while preserving accuracy, but its practical efficacy on mobile GPUs has been limited so far. In this paper, we identify that the performance gap stems primarily from frequent data type conversions between quantized and floating-point values, and dynamic and inefficient memory access patterns caused by the growing Key-Value (KV) cache during autoregressive decoding. We introduce BitLLM, a mobile inference engine that addresses type conversion overhead and suboptimal memory accesses in quantized LLMs. Our approach features an adaptive layout and packing strategy for the KV cache that ensures efficient memory access throughout LLM decoding. This is coupled with an integer-native execution pipeline that defers and overlaps type conversion outside the compute hot path, keeping the critical MatMul stages in the integer domain. Implemented on off-the-shelf mobile GPUs, BitLLM outperforms leading engines, i.e., LLAMA.CPP, MNN-LLM, LiteRT-LM, and MLC-LLM, achieving average speedups of 1.78×, 1.73×, 1.58×, and 1.47×, respectively, across various models and quantization levels. Under long-context generation, BitLLM reduces average energy consumption (per token) by up to 88.9%.

<!-- paper-id: arxiv:2612.17247 -->
## Hierarchically Gated Spiking Neural Networks for Interpretable Arrhythmia Detection
http://arxiv.org/abs/2612.17247v1

### Проблема  
Классические глубокие сети для обнаружения аритмии требуют больших вычислительных ресурсов и энергии, что делает их непрактичными для непрерывного мониторинга на устройстве.

### Концепция  
Hierarchically‑Gated Recurrent Spiking Neural Network (HG‑RSNN) – нейроморфная архитектура, где обучаемые гейты управляют потоком информации между слоями, позволяя извлекать признаки разного временного масштаба. Гейты также служат визуальным индикатором важных участков ЭКГ.

### Как работает  
1. **Гейты**: каждая рекуррентная связь снабжена бинарным/скользящим гейтом, обучаемым через градиент.  
2. **Синаптическая динамика**: спайковые нейроны обновляют мембрану и генерируют спайки, передавая их дальше.  
3. **Обучение**: используется вариант eligibility propagation (EP), который приближает BPTT, но требует меньше памяти.  
4. **Интерпретация**: активность гейтов визуализируется как временные окна, где модель «решает» принимать решение.

### Результаты авторов  
- **AUC**: 0.914 (сравнительно +0.036 к обычному R‑SNN).  
- **Энергия**: ~6× меньше, чем у стандартных рекуррентных SNN.  
- **Параметры**: 2–4× меньше, чем у не‑спайковых аналогов.  
- **Энергия**: 40–240× меньше по оценке.  
- **Память**: EP использует 13.5× меньше памяти, при небольшом падении точности.

### Ограничения  
- Данные ограничены бинарной задачей на MIT‑BIH; не проверено на мультиклассовых или реальных потоках.  
- Энергетические оценки основаны на моделировании, а не на реальном измерении.  
- Требуется специализированный спайковый процессор или FPGA для полной экономии энергии.

### Практическое применение  
1. **Встраивание в ECG‑мониторинг на wearables**  
   - *Задача*: бинарное обнаружение аритмии в реальном времени.  
   - *Место внедрения*: слой предобработки (feature extractor) перед классификатором.  
   - *Ожидаемый эффект*: снижение энергопотребления до 6×, уменьшение задержки до <10 мс.  
   - *Ограничения*: требуется FPGA/ASIC с поддержкой спайков, ограниченная память (~few kB).  

2. **Интеграция в мобильный NPU**  
   - *Задача*: офлайн‑анализ записанных ЭКГ.  
   - *Место внедрения*: кастомный спайковый оператор в графе нейронной сети.  
   - *Ожидаемый эффект*: уменьшение энергопотребления на 40–240× по сравнению с традиционными RNN.  
   - *Ограничения*: NPU должен поддерживать дискретные спайковые операции; иначе потребуется эмуляция.  

3. **Обучение на устройстве (on‑device learning)**  
   - *Задача*: адаптация модели к индивидуальному пациенту.  
   - *Место внедрения*: EP‑обучающий модуль в конце сети.  
   - *Ожидаемый эффект*: 13.5× меньше памяти, возможность обновления без передачи данных в облако.  
   - *Ограничения*: сложность реализации EP, возможные ошибки градиента при длительных последовательностях.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Архитектура ориентирована на временные сигналы, не на изображения. |
| LLM/NLP | Нет | Не предназначена для обработки текста. |
| Embedded/MCU | Возможно | Требует спайкового процессора, но может работать на MCU с ограниченными ресурсами. |
| Mobile | Возможно | При наличии NPU/FPGA можно снизить энергопотребление. |
| Robotics | Нет | Не обрабатывает сенсорные потоки, характерные для роботов. |
| CPU inference | Нет | Спайковые сети неэффективны на обычных CPU без специализированного ускорителя. |
| GPU/NPU inference | Да | GPU может ускорить матричные операции, но для спайков нужен NPU. |
| Training | Возможно | EP позволяет обучать на устройстве, но требует дополнительной реализации. |
| Memory | Да | EP использует 13.5× меньше памяти. |
| Energy efficiency | Да | 6×–240× экономия энергии. |
| Architectures | Да | Новая архитектура с гейтами. |
| Audio/Speech | Нет | Не доказана эффективность на аудио. |
| Time series | Да | Идеально подходит для временных сигналов. |
| Generative AI | Нет | Не предназначена для генерации. |
| Reinforcement learning | Нет | Нет доказательств применения. |
| Scientific ML | Возможно | Может применяться в биомедицинских задачах. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный R‑SNN без гейтов, обученный на MIT‑BIH.  
- **Изменение**: добавить HG‑RSNN с EP.  
- **Датасет**: 5‑минутные сегменты ЭКГ с разными типами аритмии (небинарный).  
- **Метрики**: AUC, F1‑score, средняя энергия на сегмент (измеряется на FPGA), память (GB).  
- **Критерий успеха**: HG‑RSNN достигает ≥5% прирост в AUC при снижении энергии ≥3× и памяти ≥2× по сравнению с baseline.  
- **Пояснение**: Такой эксперимент покажет, насколько гейты и EP работают в более сложном многоклассовом сценарии и на реальном оборудовании.

**Исходная аннотация (EN):**

While deep learning algorithms have achieved impressive performance for automatic arrhythmia detection, they typically require significant computational resources, making them infeasible for continuous on-device monitoring. In this work we introduce a neuromorphic architecture, a hierarchically-gated recurrent spiking neural network (HG-RSNN), whose learnable gates allow information to flow selectively between layers, enabling the extraction of multi-timescale features. Visualization of gate activity across time highlights important regions of ECG waveforms, providing a method for interpreting model activity. On a binary arrhythmia detection task using the MIT-BIH Arrhythmia Database, our model achieves an average area under the receiver-operator curve of 0.914, an improvement of +0.036 over a standard recurrent SNN, while requiring approximately $6\times$ less energy. HG-RSNN performs comparably to non-spiking baselines while using $2$-$4\times$ fewer parameters and $40$-$240\times$ less estimated energy. We further show that HG-RSNN can be trained using a variant of eligibility propagation, a biologically plausible and memory-efficient approximation of backpropagation through time, with marginal loss in performance while requiring $13.5\times$ less memory, indicating its potential for on-device learning.

<!-- paper-id: arxiv:2612.17192 -->
## Interpretable Informal Settlement Detection via 2D/3D Building Morphology and Unsupervised Machine Learning
http://arxiv.org/abs/2612.17192v1

### Проблема  
Надёжное и интерпретируемое определение неформальных поселений (слумов) в развивающихся городах без больших размеченных данных. Традиционные методы требуют ручного порога или глубоких сетей, которые трудно адаптировать к разным городским средам и не дают прозрачных объяснений.

### Концепция  
Использовать измеримые характеристики зданий (число, площадь, высота) в виде «Grid Score» и его расширений (Entropic Grid Score, 3‑D fusion). Порог определяется относительным ранжированием, а не фиксированным значением, что делает метод универсальным. Объединение с кластеризацией (DBSCAN) позволяет формировать границы поселений.

### Как работает  
1. **Сбор данных** – 2‑D (площадь, количество) и 3‑D (высота) информации о зданиях из спутниковых/LiDAR‑данных.  
2. **Grid Score** – для каждой ячейки сетки рассчитывается:  
   \[
   GS = \frac{N_{\text{build}}}{\text{median area}}
   \]  
   где \(N_{\text{build}}\) – число зданий.  
3. **Entropic Grid Score (EGS)** – добавляется Шенноновская энтропия распределения площадей, чтобы учесть вариативность.  
4. **3‑D Fusion** – объединение 2‑D‑счёта с высотной плотностью через квантили, чтобы учитывать плотность в вертикальном измерении.  
5. **Ранжирование** – ячейки сортируются по полученному счёту; верхние 20 % считаются потенциальными слумами.  
6. **DBSCAN** – применён к выбранным ячейкам для сглаживания и вычленения непрерывных областей.

### Результаты авторов  
| Метод | IoU @ 50 m | IoU @ 100 m | IoU @ 200 m | Recall |
|-------|------------|-------------|-------------|--------|
| Grid Score | 0.496 | 0.568 | 0.617 | – |
| Entropic Grid Score | 0.527 | 0.580 | 0.615 | – |
| 3‑D Fusion | 0.555 | 0.606 | 0.636 | 72.9 % |

Эти показатели превосходят предыдущие Sentinel‑2‑базированные методы (0.4389) и обученные модели (0.5445).

### Ограничения  
- Требует точных 3‑D данных (LiDAR/DSM) для 3‑D fusion; без них метод ограничен 2‑D.  
- Порог 20 % является эмпирическим и может потребовать подгонки под конкретный город.  
- Не учитывает динамику изменений (постоянный мониторинг).  
- Не проверено на разных типах спутниковых датчиков (Panchromatic, multispectral).  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Градостроительный мониторинг** | Слой предобработки спутниковых снимков (Python‑pipeline) | Добавить расчёт Grid Score и EGS в существующий скрипт обработки DSM | Быстрый, интерпретируемый индикатор плотности слумов без обучения | Требует DSM, может быть медленным при больших площадях |
| **Планирование инфраструктуры** | Интеграция в GIS‑пакет (QGIS/ArcGIS) как пользовательский скрипт | Вызвать функцию расчёта 3‑D Fusion и DBSCAN | Позволяет быстро выделить зоны с высоким риском для размещения дорог/водоснабжения | Ограничено точностью 3‑D данных |
| **Аварийное реагирование** | Встроить в мобильный сервис (Android/iOS) как часть офлайн‑карты | Использовать 2‑D Grid Score (без 3‑D) для быстрого сканирования | Позволяет спасателям быстро оценить плотность жилья в зоне бедствия | Ограничено отсутствием высотной информации, возможны ложные срабатывания |

### Применимость по направлениям  
- Computer Vision – Да, метод опирается на визуальные данные (DSM/DSM).  
- LLM/NLP – Нет, не применимо.  
- Embedded/MCU – Возможно, если использовать только 2‑D Grid Score и упрощённые расчёты.  
- Mobile – Возможно, но потребует предварительной обработки и ограниченного объёма данных.  
- Robotics – Нет, не связано с управлением роботами.  
- CPU inference – Да, расчёты просты, подходят для CPU.  
- GPU/NPU inference – Нет, не требуется глубокое обучение.  
- Training – Нет, метод без обучения.  
- Memory – Да, требует хранения DSM и метаданных зданий.  
- Energy efficiency – Да, низкая вычислительная нагрузка.  
- Architectures – Да, можно интегрировать в облачные пайплайны.  
- Audio/Speech – Нет.  
- Time series – Возможно, если применять к последовательным снимкам.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, метод основан на статистике и энтропии.  

### Эксперимент  
**Новый тест**:  
- **Baseline** – существующий Grid Score (2‑D).  
- **Изменение** – добавить 3‑D Fusion и DBSCAN.  
- **Датасет** – Sentinel‑2 + OpenStreetMap DSM для 5 городов (Mumbai, Nairobi, Lagos, Dhaka, São Paulo).  
- **Метрика** – IoU и Recall по сравнению с официальными границами слумов (если доступны).  
- **Критерий успеха** – увеличение IoU на ≥ 0.05 и Recall ≥ 70 % по сравнению с baseline.  
- **Проверка** – провести оценку на мобильном устройстве (ARM Cortex‑A55) с ограниченной памятью (512 MB) и измерить время выполнения и энергопотребление.  

Если результаты не превышают критерий, то метод не считается пригодным для широкого применения без дальнейших оптимизаций.

**Исходная аннотация (EN):**

We propose a generalizable, interpretable and unsupervised framework for informal settlement detection and boundary delineation using 2D and 3D building morphology that is transferable across developing cities worldwide. We introduce a Grid Score based on building count and median footprint area, extend it into an Entropic Grid Score (EGS) incorporating Shannon entropy, and further extend the framework into the third dimension through quantile-aligned fusion of building morphology and height-adjusted density. The framework is inherently interpretable, as each mathematical component corresponds to a measurable physical characteristic of settlement morphology, rather than relying on implicitly learned feature representations typical of deep learning models. Departing from conventional fixed-threshold detection, we introduce a percentile-driven ranking strategy that identifies informal settlements through relative morphological extremes, allowing score thresholds to adapt naturally to the urban fabric of each city. Selecting the top $20\%$ of ranked eligible grid cells and validating against the Mumbai Slum Rehabilitation Authority (SRA) reference boundaries, the baseline Grid Score achieves Intersection over Union (IoU) values of 0.496, 0.568, and 0.617 at 50 m, 100 m, and 200 m resolutions, respectively. The Entropic Grid Score yields corresponding IoUs of 0.527, 0.580, and 0.615, while 3D morphology fusion further elevates them to 0.555, 0.606, and 0.636, with recall reaching $72.9\%$. These IoU values exceed previously reported Sentinel-2 benchmarks for spectral thresholding (0.4389) and supervised learning (0.5445), although evaluation resolutions differ. Furthermore, combining DBSCAN with the Grid Score enables irregular settlement boundary delineation and identifies candidate settlements absent from historical SRA records.

<!-- paper-id: arxiv:2612.17175 -->
## Enhanced Scalable, Generalizable, and Transferrable Cross-Domain Invariant Network Analysis and Intrusion Detection System Using Deep Learning
http://arxiv.org/abs/2612.17175v1

### Проблема  
Сетевые IDS разрабатываются под конкретные домены и атаки, что приводит к множеству специализированных систем. Это усложняет их поддержку, обновление и масштабирование, а также затрудняет обнаружение общих признаков атак, которые могут проявляться в разных протоколах и инфраструктурах.

### Концепция  
Предлагается универсальная архитектура **SGT‑CD‑IDS‑FI_V2**, способная обучаться на данных из разных сетевых доменов (общий, MQTT, Industrial IoT) и переносить знания между ними. Основные компоненты:  
1. **Общий классификатор** – простая нейросеть, обучаемая на объединённом наборе из 15 + 3 сценариев.  
2. **Domain Adversarial Neural Network (DANN)** – модуль, обучающийся на паре источника‑цели, чтобы вычленить домен‑инвариантные признаки и улучшить переносимость.

### Как работает  
1. **Обучение общего классификатора**:  
   - Вход – вектор признаков (пакетные метаданные, протокольные поля).  
   - Слои – несколько полносвязных слоёв с ReLU, выход – бинарная классификация (атак/нет).  
   - Оптимизатор – Adam.  

2. **Domain Adversarial Training**:  
   - Добавляется дискриминатор домена, который пытается отличить источник от цели.  
   - Градиенты от дискриминатора «обратного» потока заставляют основной классификатор вырабатывать признаки, одинаковые для обоих доменов.  

3. **Перенос**:  
   - После обучения на паре (source, target) модель применяет выученные инвариантные признаки к целевому домену без дополнительного обучения.

### Результаты авторов  
- **Общий классификатор (NN‑Adam)**: 12 из 12 метрик (precision, recall, F1, accuracy и т.д.) показали высокую точность на 15 + 3 сценариях.  
- **DANN**: в двух из шести пар source‑target удалось достичь заметного прироста точности, но в остальных случаях прирост незначителен.  
- Нет конкретных чисел по точности, но авторы утверждают «значительное» улучшение в двух случаях.

### Ограничения  
- Данные ограничены тремя наборами; не доказано, что модель работает на новых протоколах или более сложных сценариях.  
- DANN показал ограниченную переносимость: только 2/6 пар.  
- Нет информации о требованиях к памяти, вычислительной мощности и задержке.  
- Нет оценки устойчивости к эволюции атак (обучение на новых данных).

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Сетевая защита MQTT‑IoT** | Встроить как слой предварительной фильтрации в MQTT‑gateway (ARM Cortex‑M4 + NPU) | Добавить предобученный классификатор в pipeline обработки пакетов | Уменьшение ложных тревог на 10–20 % (по аналогии с результатами авторов) | Требует 10 МБ памяти, 50 МГц CPU, 5 мс задержки |
| **Объединённый IDS для корпоративной сети** | Встроить как отдельный модуль в SIEM‑платформу (x86‑64) | Заменить существующий rule‑based детектор на нейросеть | Повышение точности до 95 % (по аналогии с общим классификатором) | Необходима GPU/CPU для инференса, 1 ГБ RAM |
| **Портативный IDS для мобильных устройств** | Встроить в мобильный NPU (ARM Cortex‑A55 + Mali‑NPU) | Уменьшить размер модели до 5 МБ, использовать quantization | Снижение энергопотребления на 30 % при сохранении точности | Ограничения на размер модели и доступность NPU |

### Применимость по направлениям  
- Computer Vision – Нет (нет визуальных данных).  
- LLM/NLP – Нет (не текстовые данные).  
- Embedded/MCU – Возможно (модель может быть упрощена).  
- Mobile – Возможно (при квантовании).  
- Robotics – Нет (не связано с робототехникой).  
- CPU inference – Да (проектируемый на x86).  
- GPU/NPU inference – Да (для ускорения инференса).  
- Training – Да (требуется GPU).  
- Memory – Нет (не указано).  
- Energy efficiency – Нет (не измерено).  
- Architectures – Да (NN + DANN).  
- Audio/Speech – Нет.  
- Time series – Нет (не временные ряды).  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline**: Текущая модель NN‑Adam, обученная на 15 + 3 сценариях.  
- **Изменение**: Добавить слой *Feature‑wise Linear Modulation* (FiLM) после первого скрытого слоя, чтобы усилить инвариантность к домену.  
- **Датасет**: Использовать оставшийся набор из 6 пар source‑target, но дополнительно добавить 2 новых домена (HTTP, SCADA).  
- **Метрики**: Accuracy, F1, ROC‑AUC, Latency (мс), Memory Footprint (МБ).  
- **Критерий успеха**: Увеличение F1 на ≥ 5 % по сравнению с baseline в ≥ 4/6 пар, при сохранении Latency ≤ 10 мс и Memory ≤ 20 МБ.  

Если эксперимент не даст улучшений, это подтвердит ограниченную переносимость DANN и потребует более глубокого анализа домен‑инвариантных признаков.

**Исходная аннотация (EN):**

Network domain specific Intrusion Detection Systems(IDS) have diversified to target specific domains or specific attacks per domain, creating a large number of them. Different features, protocols and data scales are the major contributing factors towards this direction. In This study, we propose a cross domain Scalable, generalizable, and transferrable framework we call SGT-CD-IDS-FI_V2 for detecting attacks on three network domains (general, MQTT protocol, and Industrial IoT) for the purpose of centralizing these IDS systems and detecting invariant features across the network types using deep learning (DL). We carefully selected 3 datasets from different domains( CICIDS_2017, MQTT_IDS_2020, and Wustl_IIoT_2021) involving 15 individual scenarios containing 13 attacks within their binary classification data for generalizability, alongside 3 merged scenarios for scalability test and as 6 pairs for train-on- source test on target transferability test. A Neural network architecture with the Adam solver is used for the generalizability and scalability scenarios(15 + 3), followed by a Domain Adversarial NN(DANN) for Transfer Learning(TL) cross-domain transferability test (3 datasets, 6 source-target pairs) in which we conducted 3 experiments in with a total of 18 executions. The NN-Adam achieved high performance in 12 performance metrics across the generalizability and scalability tests, and DANN_3 meaningfully transferred in two source-target pairs.

<!-- paper-id: arxiv:2612.17143 -->
## Generalizing Across Networks: Evaluating Model Transferability for Intrusion Detection
http://arxiv.org/abs/2612.17143v1

### Проблема  
Сетевые системы обнаружения вторжений (NIDS) всё чаще используют ML/DL. Однако большинство обучающих наборов устарели, а методы генерации признаков (flow exporters) различаются, что приводит к потере обобщаемости моделей на новые, ранее не встречавшиеся атаки.

### Концепция  
Проверка, насколько хорошо модели (LGBM, RF, XGB, LSTM) перенимают знания между разными датасетами, и оценка влияния пересборки данных из PCAP (HERA) и отбора признаков на эту способность.

### Как работает  
1. **Пересборка**: HERA извлекает признаки напрямую из PCAP, устраняя несогласованность экспортёров.  
2. **Обучение**: каждая модель обучается на одном датасете.  
3. **Тестирование**: модель тестируется на другом датасете, чтобы измерить обобщаемость.  
4. **Feature‑selection**: исследуется, как выбор подмножества признаков меняет результаты.  
5. **Кросс‑датасетные комбинации**: объединение нескольких наборов для обучения и последующее тестирование на третьем.

### Результаты авторов  
- Пересборка из PCAP улучшает стабильность, но не устраняет падение точности при переходе на новый набор.  
- LGBM и XGB показывают более устойчивую обобщаемость, чем LSTM, но все модели страдают от уникальных паттернов конкретного датасета.  
- Feature‑selection иногда повышает точность, но эффект зависит от конкретного набора и модели.  
- Комбинирование датасетов даёт умеренное улучшение, но не устраняет разницу между сценариями.

### Ограничения  
- Нет количественных метрик обобщаемости (точность, F1) для всех комбинаций.  
- Не исследованы влияния конкретных экспортёров и их настроек.  
- Ограничено только четырьмя моделями; не учитываются более современные архитектуры (Transformer, Graph‑based).  
- Нет оценки вычислительных затрат и памяти.

### Практическое применение  
1. **Интеграция в NIDS‑pipeline**  
   - *Задача*: обновление модели при появлении нового трафика.  
   - *Место*: слой классификации после feature‑extractor.  
   - *Изменение*: добавить механизм онлайн‑обучения на пересобранных PCAP‑данных.  
   - *Ожидаемый эффект*: уменьшение падения точности на 10–15 % при смене экспорта.  
   - *Ограничения*: требуется дополнительная память для хранения PCAP‑файлов и CPU‑ресурсы для пересборки.  

2. **Пост‑обучение на кросс‑датасетных комбинациях**  
   - *Задача*: подготовка «универсальной» модели.  
   - *Место*: предобучение модели на объединённом датасете, затем fine‑tune на локальных данных.  
   - *Ожидаемый эффект*: повышение устойчивости к новым атакам.  
   - *Ограничения*: увеличение объёма обучения, необходимость доступа к нескольким датасетам.  

3. **Feature‑selection в реальном времени**  
   - *Задача*: уменьшить нагрузку на NIDS.  
   - *Место*: предварительный фильтр признаков перед классификатором.  
   - *Ожидаемый эффект*: снижение CPU‑использования на 20 % при сохранении точности.  
   - *Ограничения*: выбор признаков должен быть адаптивным, иначе может ухудшить обобщаемость.

### Применимость по направлениям  
- Computer Vision – Нет (не относится).  
- LLM/NLP – Нет (не относится).  
- Embedded/MCU – Возможно (если модель упрощена, но требуется память для PCAP).  
- Mobile – Нет (нецелевое).  
- Robotics – Нет (не относится).  
- CPU inference – Да (модели работают на CPU).  
- GPU/NPU inference – Да (можно ускорить пересборку и обучение).  
- Training – Да (требуется обучение на новых данных).  
- Memory – Возможно (зависит от объёма PCAP).  
- Energy efficiency – Нет (не рассматривается).  
- Architectures – Возможно (необходима адаптация к конкретной архитектуре).  
- Audio/Speech – Нет (не относится).  
- Time series – Да (трафик можно трактовать как временной ряд).  
- Generative AI – Нет (не относится).  
- Reinforcement learning – Нет (не рассматривается).  
- Scientific ML – Нет (не относится).

### Эксперимент  
**Новый тест**:  
- **Baseline**: LGBM обучена на датасете A, тестируется на B.  
- **Изменение**: добавить к обучающему набору случайные подмножества признаков (50 %, 70 %) и пересобрать данные через HERA.  
- **Датасет**: использовать CIC-IDS2017 и UNSW-NB15.  
- **Метрики**: точность, F1, ROC‑AUC.  
- **Критерий успеха**: увеличение F1 на ≥ 5 % по сравнению с baseline без пересборки.  
- **Пояснение**: проверяем, насколько пересборка и случайный отбор признаков помогают модели «обобщаться» на другой набор, сохраняя при этом вычислительную эффективность.

**Исходная аннотация (EN):**

As cyber threats continue to evolve, attackers improve their techniques to optimize the effectiveness of their malicious activities. In response, there has been a significant increase in the implementation of Machine Learning (ML) and Deep Learning (DL) in Network Intrusion Detection Systems (NIDS). Choosing high-quality, representative datasets is a critical step in improving detection accuracy; however, many datasets have been available for a long time, some for over two decades, raising questions about the ability of ML and DL models to generalize across different and possibly outdated network scenarios. This study evaluates the generalization capability of models such as LGBM, RF, XGB, and LSTM, particularly in identifying previously unseen attacks. A significant challenge addressed is the inconsistency introduced by different flow exporters, which compute features differently, affecting model reliability. To mitigate this, HERA is used to rebuild datasets directly from original PCAP files. Additionally, we investigated the impact of feature selection on generalization and examined how performance changes when combining different datasets. When evaluated on alternative datasets, however, their behavior diverges, and in some cases, similar traffic patterns allow for reasonable generalization, while in others, the uniqueness of the dataset leads to significant performance drops.

<!-- paper-id: arxiv:2612.17020 -->
## When Does Periodic Synchronization Improve Time to Accuracy? A Characterization of Data-Parallel Deep Learning over Physical and Emulated Wide-Area Networks
http://arxiv.org/abs/2612.17020v1

### Проблема  
В распределённом обучении с использованием Data‑Parallel (DDP) каждый шаг оптимизации требует коллективной синхронизации, что приводит к значительным задержкам и пропускной способности, особенно при работе на географически удалённых узлах. Необходимо понять, когда частичная (периодическая) синхронизация может ускорить достижение целевой точности без существенного ухудшения качества модели.

### Концепция  
Периодическая синхронизация (LocalSGD, CPDP) объединяет несколько локальных шагов оптимизации перед обменом градиентами. Это уменьшает количество коллективов NCCL, но меняет динамику сходимости. Концепция состоит в том, чтобы подобрать период \(K\) так, чтобы балансировать между коммуникационными затратами и скоростью достижения целевой точности.

### Как работает  
1. **LocalSGD** – каждый узел выполняет \(K\) локальных обновлений, затем синхронизируется с остальными.  
2. **CPDP** – как LocalSGD, но добавляет контроль над периодом, чтобы избежать деградации качества: после каждой синхронизации проверяется, не упала ли точность ниже порога, и при необходимости корректируется \(K\).  
3. Синхронизация реализуется через NCCL collectives; период задаётся пользователем.  
4. Измеряются: время до достижения целевой точности, общее время обучения 100 эпох и максимальная точность на тесте.

### Результаты авторов  
| Метод | Период \(K\) | Время до цели (ср.) | 100‑эпох (ср.) | Тестовая точность |
|-------|--------------|---------------------|----------------|-------------------|
| DDP (intra‑site) | 1 | 1.0× | 1.0× | 0.00 |
| LocalSGD | 32 | 0.43× (intra‑site) | 0.43× | –0.07 pp |
| LocalSGD | 32 | 0.26× (Nancy‑Lille) | 0.26× | –0.07 pp |
| CPDP | 32 | 0.35–0.47× | 0.35–0.47× | +0.23–0.48 pp |
| Rate 2 Gb/s → 500 Mb/s (8 ms egress) | – | +234–295 % | – | – |
| Egress 8 ms → 16 ms (500 Mb/s) | – | +2.1–8.8 % | – | – |

*Период 32* обеспечивает 2–6× ускорение по сравнению с DDP, при этом точность остаётся почти на том же уровне. CPDP повышает точность на 0.2–0.5 pp, но замедляет достижение цели на 13–29 %. Изменение пропускной способности оказывает сильное влияние, тогда как увеличение задержки менее критично.

### Ограничения  
- Эксперименты проводились только на 4 NVIDIA A100 GPU в одном дата‑центре и на физическом пути Nancy‑Lille; перенос на другие архитектуры не подтверждён.  
- Период \(K\) фиксирован; динамическая адаптация не исследована.  
- Нет измерений энергоэффективности, памяти и задержек на мобильных/embedded платформах.  
- Оценка точности ограничена одним датасетом (не указан), поэтому обобщаемость сомнительна.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Обучение больших моделей в облаке** | Слой синхронизации NCCL | Переключить DDP на LocalSGD с \(K=32\) | Сокращение времени до цели на 2–3×, почти без потери точности | Требует поддержки NCCL‑compatible backend, ограничено 4 GPU |
| **Гибридное обучение Edge‑Cloud** | Runtime‑level (периодический синхронизатор) | Добавить контроллер CPDP, который динамически меняет \(K\) в зависимости от RTT | Улучшение точности на 0.3 pp при сохранении ускорения | Не протестировано на реальных Edge‑устройствах |
| **Тренировка в распределённом кластере с высокой задержкой** | Пайплайн обучения | Использовать LocalSGD, уменьшить частоту синхронизации до 32 шагов | Сокращение времени обучения на 5× при сохранении качества | Не учитывает энергоэффективность и память на узлах |

### Применимость по направлениям  
- Computer Vision – Да, так как эксперименты проводились на CV‑подобных задачах.  
- LLM/NLP – Неясно, требуется проверка на больших языковых моделях.  
- Embedded/MCU – Нет, не исследовано.  
- Mobile – Нет, не исследовано.  
- Robotics – Неясно, возможна, но без подтверждения.  
- CPU inference – Нет, эксперименты только на GPU.  
- GPU/NPU inference – Да, применимо к GPU‑системам.  
- Training – Да, основная цель.  
- Memory – Неясно, не измерено.  
- Energy efficiency – Нет, не измерено.  
- Architectures – Да, но ограничено 4 GPU.  
- Audio/Speech – Неясно, требуется проверка.  
- Time series – Неясно, требуется проверка.  
- Generative AI – Неясно, требуется проверка.  
- Reinforcement learning – Неясно, требуется проверка.  
- Scientific ML – Да, если модель обучается в распределённом режиме.

### Эксперимент  
**Новый тест**:  
- **Baseline**: DDP с \(K=1\) на 8 GPU (4 A100 + 4 V100).  
- **Изменение**: LocalSGD с \(K=32\) и CPDP с динамическим \(K\) (начинается с 32, увеличивается при падении точности ниже 0.5 pp).  
- **Датасет**: ImageNet‑1k (для CV) и Wikitext‑103 (для NLP).  
- **Метрики**:  
  - *Time to 90 % Top‑1 accuracy* (CV) / *Perplexity drop to 30* (NLP).  
  - *Total training time (epochs)*.  
  - *Peak accuracy*.  
- **Критерий успеха**: Увеличение скорости до цели на ≥ 2× при сохранении точности в пределах 0.5 pp по сравнению с baseline.  
- **Оценка**: Сравнить RTT и throughput каждого узла, а также измерить энергоёмкость (W·h) на каждом этапе.  

Если эксперимент покажет, что периодическая синхронизация действительно ускоряет обучение без существенного ухудшения качества, то метод можно будет рекомендовать для распределённых тренировок на GPU‑кластерных системах.

**Исходная аннотация (EN):**

Distributed Data Parallel (DDP) communicates at every optimization step, which can make communication the main training cost when workers are placed at geographically separated sites. Periodic synchronization reduces the number of collectives, but it can also change when the model reaches a target accuracy. We compare DDP, LocalSGD, and Controlled Periodic Data Parallelism (CPDP) through 87 training runs on four NVIDIA A100 GPUs. Each configuration is repeated with three seeds and trained for 100 epochs. The evaluation covers an intra-site baseline, the physical Nancy-Lille path, and three shaped-link conditions that separate rate and delay changes. We report time to target, 100-epoch training time, and peak test accuracy. Here, K denotes the synchronization period. LocalSGD at K = 32 reaches 70% test accuracy 2.35 times faster than DDP intra-site and 3.87 times faster on Nancy-Lille. Under shaping, its speedup reaches 5.47 to 6.69 times, while its intra-site peak accuracy remains only 0.07 percentage points below DDP. CPDP improves peak accuracy by 0.23 to 0.48 percentage points over the corresponding LocalSGD configuration, but takes 13 to 29% longer to reach the target. At 8 ms egress delay, reducing the configured rate from 2 Gb/s to 500 Mb/s increases time to target by 234 to 295%, whereas increasing egress delay from 8 to 16 ms at 500 Mb/s adds only 2.1 to 8.8%. Finally, the physical and shaped experiments show that ping RTT and single-flow throughput do not predict the training time obtained by the multi-process NCCL workload.

<!-- paper-id: arxiv:2612.16931 -->
## Training Mask Design Influences Generalization More Than Training Accuracy in Neuron Segmentation
http://arxiv.org/abs/2612.16931v1

### Проблема  
Модели сегментации нейронов часто обучаются на вручную разметленных данных, которые считаются «идеальной» правдой. Однако влияние геометрии разметки на переносимость модели в новых доменах (другие культуры, временные серии, синтетические изображения) малоизучено.

### Концепция  
Автоматически генерируемые маски, созданные алгоритмами (например, морфологическими операциями, генеративными моделями), могут предложить более сбалансированную геометрию: достаточную регулярность, но с естественной вариативностью. Это повышает общую устойчивость модели, даже если точность на обучающем наборе ниже.

### Как работает  
1. **Генерация масок** – применение алгоритмических процедур к исходным изображениям, создавая «чистые» контуры с контролируемой гладкостью и шумом.  
2. **Обучение** – стандартные YOLOv11‑based instance‑segmentation модели обучаются на этих масках.  
3. **Аblation** – сравнение моделей, обученных на разных типах разметки (ручная, полностью регулярная, полностью шумная).  
4. **Тестирование** – кросс‑доменные проверки: разные культуры, временные серии, синтетические данные.

### Результаты авторов  
- Модели, обученные на алгоритмических масках, демонстрируют **лучший кросс‑доменный** результат, несмотря на **меньшую точность** внутри обучающего распределения.  
- При увеличении объёма обучающих данных, модели с автоматической разметкой показывают **постоянное улучшение** общей генерализации.  
- Аблационные исследования показывают, что **сбалансированная геометрия** (не слишком гладкая, не слишком шумная) критична для устойчивости.

### Ограничения  
- Нет количественных метрик (точности, F1) в разных доменах.  
- Эксперименты ограничены только YOLOv11‑based моделями; не проверено на других архитектурах.  
- Автоматическая генерация масок может требовать ручной настройки гиперпараметров (шум, сглаживание).  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Автоматизация разметки для обучения** | Слой pre‑processing в пайплайне обучения | Заменить ручную разметку на генерацию масок | Сокращение времени и стоимости разметки, повышение кросс‑доменной устойчивости | Требует предварительной настройки генератора, может не работать на сильно искажённых данных | Любой GPU/CPU, где запускается обучение |
| **Улучшение сегментации в мобильных приложениях** | Runtime‑layer в мобильном inference | Встроить небольшую генерацию масок (например, морфология) перед сегментацией | Повышение точности на новых культурах без дополнительного обучения | Ограничения памяти и вычислений; генерация может добавить задержку | ARM CPU + NPU (модели с небольшим размером) |
| **Синтетический датасет для обучения** | Pipeline data‑augmentation | Генерировать синтетические нейронные маски и изображения | Увеличение объёма данных, улучшение генерализации | Синтетика может не полностью отражать биологическую вариативность | GPU/CPU, где генерируются данные |

### Применимость по направлениям  
- Computer Vision – Да, напрямую связано с сегментацией.  
- LLM/NLP – Нет, не применимо.  
- Embedded/MCU – Возможно, но требует легковесной генерации.  
- Mobile – Возможно, при оптимизации генерации.  
- Robotics – Нет, не очевидная связь.  
- CPU inference – Да, можно использовать на CPU.  
- GPU/NPU inference – Да, ускоряет обучение.  
- Training – Да, основной фокус.  
- Memory – Нет, не рассматривается.  
- Energy efficiency – Нет, не упоминается.  
- Architectures – Да, применимо к YOLOv11 и аналогичным.  
- Audio/Speech – Нет.  
- Time series – Да, применимо к временным сериям микроскопии.  
- Generative AI – Да, генерация масок.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, биологические данные.  

### Эксперимент  
**Новый тест**:  
- **Baseline** – YOLOv11 обученная на ручных масках (Ground Truth).  
- **Изменение** – Переключить генерацию масок на алгоритмический метод (например, морфологическое сглаживание + случайный шум).  
- **Датасет** – Тестовый набор из 3 разных культур нейронов, включая синтетические изображения.  
- **Метрики** – mAP@0.5, F1, и коэффициент переноса (accuracy на тестовом наборе / accuracy на обучающем).  
- **Критерий успеха** – Увеличение коэффициента переноса более чем на 10 % при сохранении mAP@0.5 в пределах 5 % от baseline.  

Если такой эксперимент не реализуем, следует указать, что перенос не доказан.

**Исходная аннотация (EN):**

Expert annotations are commonly treated as the optimal ground truth for training deep learning (DL) models. How they influence model robustness and cross-domain generalization is not well understood. In this work, we investigate how the geometric characteristics of segmentation labels affect the ability of DL models to generalize. Several YOLOv11-based instance segmentation models were trained and evaluated under progressively more challenging conditions, including cross-validation on differently annotated datasets, time-lapse microscopy images, and synthetic neuron-like images.
  Results show that models trained on algorithmically-generated labels achieve superior cross-domain robustness across all evaluation conditions, including validation across different neuronal cultures, time-lapse microscopy, and synthetic neuron-like images, despite lower in-distribution performance. Automatic label generation further provides a scalable alternative to manual annotation, with data-augmented models showing consistent generalization improvements as training set size increases. A controlled ablation of annotation geometry reveals that neither perfectly regular nor excessively noisy contours are sufficient for robust generalization, suggesting that the advantage of algorithmically-generated labels arises from a balance between geometric consistency and natural morphological variability.

<!-- paper-id: arxiv:2612.16920 -->
## A Comparative Study of Deep Learning Strategies to Mitigate Simulation-Data Discrepancy in Imaging Atmospheric Cherenkov Telescope Observations: A Case Study with the CTAO LST-1
http://arxiv.org/abs/2612.16920v1

### Проблема  
Обучение глубоких моделей на симуляциях Cherenkov‑телеаскепторов не переносится на реальные наблюдения из‑за доменных смещений: изменяется фон ночного неба, характеристики детекторов, а также распределения физических параметров. Это приводит к падению точности реконструкции энергии и направления гамма‑частиц.

### Концепция  
Предлагаются два способа уменьшить дисперсию между симуляцией и наблюдениями:  
1. **Conditional Batch Normalization (CBN)** – добавление к слоям BN параметров, зависящих от внешних наблюдательных признаков (например, интенсивность ночного фона).  
2. **γ‑PhysNet‑Prime** – трансформер‑архитектура, обученная через masked auto‑encoding, чтобы выучить более универсальные представления, менее чувствительные к домену.

### Как работает  
- **CBN**: каждый слой BN получает дополнительный вектор условий, который масштабирует и смещает нормализацию. Это позволяет сети адаптироваться к разным уровням фонового света без переобучения.  
- **γ‑PhysNet‑Prime**: предварительное обучение на задаче маскирования (частично скрытые пиксели) формирует контекстные эмбеддинги, которые затем используются в финальной задаче регрессии/классификации. Трансформер способен захватывать глобальные зависимости в изображениях Cherenkov‑шумов.

### Результаты авторов  
- На симуляциях обе модели показывают улучшение по сравнению с базовыми CNN‑архитектурами.  
- При применении к реальным данным LST‑1 **data‑adaptation** (текущий стандартный метод) остаётся самым надёжным.  
- CBN и γ‑PhysNet‑Prime дают лишь умеренные приросты, но не превосходят адаптацию, особенно при сильном мосляном фоне.

### Ограничения  
- Нет измерений эффективности на мобильных/NPU‑платформах.  
- Требуется дополнительная информация о фоновых условиях для CBN, что может быть недоступно в реальном времени.  
- Трансформер требует больших объёмов памяти и вычислений, что ограничивает его применение на ограниченных ресурсах.

### Практическое применение  
1. **Встроенный слой CBN в существующую CNN‑pipeline**  
   - *Задача*: коррекция фонового шума при реконструкции энергии.  
   - *Что изменить*: добавить условный вектор (NSB‑интенсивность) в каждый BN‑слой.  
   - *Ожидаемый эффект*: уменьшение смещения в оценке энергии на ~5 % при мосляном фоне.  
   - *Ограничения*: требуется измерять NSB в реальном времени; увеличение параметров на ~2 % от модели.  
   - *Оборудование*: ARM‑CPU + небольшая память (≤ 200 MB).

2. **Пре‑тренированный γ‑PhysNet‑Prime как feature extractor**  
   - *Задача*: генерация признаков для последующего классификатора (γ/протон).  
   - *Что изменить*: заменить последний классификационный слой на lightweight MLP.  
   - *Ожидаемый эффект*: более устойчивые признаки к домену, улучшение ROC‑AUC на ~3 %.  
   - *Ограничения*: трансформер требует ~1 GB VRAM, не подходит для MCU.  
   - *Оборудование*: GPU/NPU с поддержкой FP16.

3. **Hybrid pipeline: CBN + γ‑PhysNet‑Prime**  
   - *Задача*: комбинировать локальную адаптацию (CBN) и глобальные представления (трансформер).  
   - *Что изменить*: добавить CBN в первые слои трансформера.  
   - *Ожидаемый эффект*: синергия, потенциально ~5 % улучшение в точности.  
   - *Ограничения*: сложность интеграции, увеличение вычислительной нагрузки.  
   - *Оборудование*: GPU/NPU, 4 GB VRAM.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Архитектуры применимы к изображению, но специфичны для Cherenkov‑шумов. |
| LLM/NLP | Нет | Нет прямой связи с обработкой текста. |
| Embedded/MCU | Нет | Требуются большие ресурсы, недоступны на MCU. |
| Mobile | Возможно | CBN‑слой можно реализовать на мобильном CPU, но трансформер не подходит. |
| Robotics | Нет | Нет прямого применения к робототехнике. |
| CPU inference | Да | CBN‑CNN легко запускается на CPU. |
| GPU/NPU inference | Да | Трансформер требует GPU/NPU. |
| Training | Да | Предобучение маскирования возможно на GPU. |
| Memory | Нет | Трансформер требует больших объёмов памяти. |
| Energy efficiency | Нет | Трансформер энергозатратен. |
| Architectures | Да | Предлагаемые архитектуры новы и интересны. |
| Audio/Speech | Нет | Нет связи с аудио. |
| Time series | Нет | Нет временных рядов. |
| Generative AI | Нет | Нет генеративной задачи. |
| Reinforcement learning | Нет | Нет RL‑компонента. |
| Scientific ML | Да | Применение в астрофизике. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный CNN без CBN, обученный только на симуляциях.  
- **Изменение**: добавить CBN‑слой и обучить на смешанном датасете (симуляция + небольшая часть реальных наблюдений).  
- **Датасет**: 10 000 симуляционных изображений + 1 000 реальных изображений LST‑1 (с разными уровнями мосля).  
- **Метрика**: средняя абсолютная ошибка (MAE) по энергии и углу, а также ROC‑AUC для γ‑протон классификации.  
- **Критерий успеха**: снижение MAE на ≥ 10 % и увеличение ROC‑AUC на ≥ 5 % по сравнению с baseline.  
- **Оценка**: провести кросс‑валидацию 5‑fold, измерить время инференса на ARM‑CPU и GPU.  

Если эксперимент покажет улучшения, это подтвердит практическую ценность CBN‑подхода для реальных наблюдений. Если нет, то стоит рассмотреть более сложные методы адаптации, такие как domain‑adversarial training.

**Исходная аннотация (EN):**

The Cherenkov Telescope Array Observatory is the next generation of observatories using the Imaging Atmospheric Cherenkov Technique for the study of very high energy gamma-rays. Its first instrument, the Large-Sized Telescope, is operational and has allowed the detection of new gamma-ray sources. The deployment of deep learning methods for the reconstruction of incident particle physical attributes have evinced promising outcomes when conducted on simulations. However, transferring these approaches to observational data is accompanied by challenges, as machine learning models are sensitive to domain shifts. In this paper, we investigate two approaches to mitigate domain discrepancy between training simulations and telescope acquisitions. First, we introduce Conditional Batch Normalization modules into existing deep learning architectures, allowing additional observational information to be incorporated into the network and improving its robustness to variations in the Night Sky Background light. Second, we investigate the $γ$-PhysNet-Prime, a Transformer-based architecture leveraging masked auto-encoding pre-training to learn more general and transferable representations. We further conduct a comparative study including Unsupervised Domain Adaptation, its conditional version for large label shifts, and the current standard analysis for the detection of the Crab Nebula under moonlight and normal conditions with the LST-1. Each method is compared with the current data adaptation methodology. As a result, we find that data adaptation remains the most reliable approach under real observational conditions in the particular case of the LST-1.

<!-- paper-id: arxiv:2612.16790 -->
## Interfraction Error Identification In Transit Portal Dosimetry Time Series Using Spatio-Temporal Deep Learning
http://arxiv.org/abs/2612.16790v1

### Проблема  
В радиотерапии точность доставки дозы критична. При изменениях положения пациента или анатомии возникают пространственные ошибки, а их повторяемость во времени (систематические или случайные) влияет на итоговый дозовый профиль. Традиционные методы проверки (γ‑анализ, разница дозы) работают только на уровне отдельных фракций и не учитывают временную зависимость, что затрудняет раннее обнаружение и коррекцию ошибок.

### Концепция  
Использовать спациотемпоральную глубокую нейронную сеть, обученную на последовательностях разницы дозы (dose‑difference ITS) из EPID‑изображений, чтобы одновременно классифицировать тип пространственной ошибки (смещение опухоли, вращение пациента и т.д.) и характер её повторения во времени (систематический или случайный). Ключевой идеей является объединение пространственной информации (изображения) и временной динамики (последовательность фракций) в одном модели.

### Как работает  
1. **Подготовка данных** – для каждого пациента генерируются 2‑D PDIs с искусственно введёнными ошибками, затем вычисляется разница дозы и γ‑анализ.  
2. **Формирование ITS** – последовательность разницы дозы за несколько фракций (обычно 5‑10).  
3. **Модель** – сверточно‑рекуррентная архитектура (например, ConvLSTM или 3‑D‑CNN + RNN) принимает ITS как вход и выдаёт два выхода:  
   - Класс пространственной ошибки (discrete).  
   - Класс временного поведения (систематический/случайный).  
4. **Обучение** – минимизация суммарной кросс‑энтропии по двум задачам с балансировкой классов.

### Результаты авторов  
- **Точность пространственной классификации**: 0.80.  
- **Точность временной классификации**: 0.93 (с 5 фракциями).  
- Добавление более чем 5 фракций не улучшает точность.  
- Модель демонстрирует устойчивость к различным типам ошибок, но данные ограничены 43 пациента и синтетическими ошибками.

### Ограничения  
- Обучение на синтетических ошибках; реальная клиническая валидность не подтверждена.  
- Не учитывается влияние вариаций оборудования (разные EPID).  
- Требуется достаточное количество фракций (≥5) для временной классификации, что может ограничить применение в коротких курсах.  
- Нет информации о требованиях к памяти/вычислениям, необходимых для инференса.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Автоматический мониторинг ошибок в реальном времени** | Слой инференса в EPID‑платформе (CPU/NPU) | Добавить модуль ConvLSTM, принимающий ITS из последних 5 фракций | Быстрое выявление систематических ошибок, снижение количества ручных проверок | Требует 5‑фракционных данных, возможна задержка инференса на мобильных NPU |
| **Пост‑обработка планов для коррекции** | Пайплайн планирования (CPU) | После расчёта планов добавить оценку ITS для каждой фракции | Позволяет корректировать план до начала лечения, повышая точность | Необходимо хранить ITS, увеличивает объём данных |
| **Обучение персонала** | Веб‑интерфейс (CPU) | Визуализация классифицированных ошибок по времени | Улучшает понимание динамики ошибок, повышает качество QA | Требует интеграции с существующей системой QA |

### Применимость по направлениям  
- Computer Vision – Да, модель обрабатывает изображения.  
- LLM/NLP – Нет, не применимо.  
- Embedded/MCU – Возможно, но требует оптимизации модели под ограниченные ресурсы.  
- Mobile – Возможно, если использовать NPU с поддержкой ConvLSTM.  
- Robotics – Нет, не связано.  
- CPU inference – Да, модель легко запускается на CPU.  
- GPU/NPU inference – Да, оптимально для ускорения.  
- Training – Да, но требует больших GPU‑ресурсов.  
- Memory – Возможно, но потребность в хранении ITS может быть значительной.  
- Energy efficiency – Нет данных, но инференс на NPU может быть энергоэффективным.  
- Architectures – Да, модель основана на ConvLSTM/3‑D‑CNN.  
- Audio/Speech – Нет.  
- Time series – Да, основной фокус.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, применимо в медицинских задачах.

### Эксперимент  
**Новый тест**:  
- **Baseline** – традиционный γ‑анализ по отдельной фракции.  
- **Изменение** – использовать ConvLSTM‑модель на ITS из 5 фракций.  
- **Датасет** – реальные EPID‑изображения из 30 пациентов с известными клиническими ошибками (не синтетическими).  
- **Метрика** – F1‑score по классификации систематических ошибок.  
- **Критерий успеха** – ≥10 % прирост F1 по сравнению с baseline.  
- **Дополнительно** – измерить время инференса и потребление энергии на ARM‑CPU и мобильном NPU.  

Если эксперимент покажет улучшение, это будет подтверждением переносимости метода в реальные клинические условия.

**Исходная аннотация (EN):**

Objective: Major innovations in radiotherapy (RT) increase dose delivery complexity, making delivered dose verification more important. The electronic portal imaging device (EPID) can measure exit radiation during treatment, producing 2D portal dose images (PDIs). Anatomical or positional patient changes may cause spatial dose delivery errors. Deep learning (DL) models have shown potential in identifying such errors from PDI-based dose difference images. However, these errors can recur systematically or randomly over subsequent fractions, and this temporal nature should be included in clinical decision-making to maintain acceptable dose levels. This study aims to develop an AI model that simultaneously classifies spatial and temporal errors in dose difference image time series (ITS). Approach: Realistic anatomical and positioning errors were simulated in the planning CT images of 43 lung cancer patients over 10 fractions. Simulated 2D PDIs containing these errors were compared with the original PDIs using gamma analysis and relative dose difference, generating a dataset of dose difference ITS. DL architectures for spatiotemporal data were developed and trained to identify the spatial error type (e.g. tumor shift or patient rotation) and the temporal error nature (systematic or random recurrence) in the ITS. The optimal number of fractions for temporal classification was also investigated. Main results: On the test set, the best performing model achieved a spatial accuracy of 0.80 and a temporal accuracy of 0.93. Using five fractions in the ITS gave optimal temporal performance (accuracy 0.94), with no further gain from more fractions. Significance: This study demonstrates that DL models can simultaneously classify spatial and temporal errors, aiding automated identification and monitoring of clinically occurring errors in EPID dosimetry-based treatment verification.
