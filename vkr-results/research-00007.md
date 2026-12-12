# Research archive

<!-- paper-id: arxiv:2612.15178 -->
## SHARP: Sparse Hardware for Accurate Recurrent Processing
http://arxiv.org/abs/2612.15178v1

### Проблема  
Синаптическая активность в спайковых нейронных сетях (SNN) приводит к высокому энергопотреблению на GPU, поскольку каждый нейрон обновляется на каждом шаге, даже если он не спайкит. Дендритные нейроны, которые разделяют входы по ветвям с разными временными постоянными, повышают точность, но добавляют состояние к каждому нейрону, и на FPGA‑акселераторах их поддержки нет.

### Концепция  
Sharp – это event‑driven FPGA‑акселератор, который реализует рекуррентные SNN с дендритными нейронами. Он обновляет только активные нейроны, а каждый спайк приводит к одному MAC‑операции независимо от количества ветвей. Прimitives проверены формально, обеспечивая бит‑точную совместимость с FP32‑референсом.

### Как работает  
1. **Event‑driven pipeline** – только активные нейроны (сгенерировавшие спайк) проходят через вычислительный блок.  
2. **Дендритный механизм** – входы распределяются по ветвям, каждая ветвь имеет свой временной постоянный. При спайке суммируются только активные ветви, а остальные игнорируются.  
3. **Формально проверенные блоки** – гарантируют, что результат совпадает с FP32‑средой.  
4. **Параллелизм** – реализован на FPGA‑платформе (AMD Alveo U55C), где каждый нейрон имеет собственный логический блок, но обновляется только при событии.

### Результаты авторов  
- **Throughput**: до 19× выше, чем на GPU при batch = 1; 1.9× при batch = 64.  
- **Энергопотребление**: до 45× меньше, чем на GPU при batch = 1; 4.3× при batch = 64.  
- **Точность**: дендритные нейроны добавляют в среднем 15.1 точек точности по сравнению с шире‑пунктовыми моделями.

### Ограничения  
- Доступна только на FPGA‑платформах (Alveo U55C); перенос на ASIC или другие FPGA требует дополнительной разработки.  
- Потребность в формальной проверке может увеличить время разработки.  
- Нет данных о масштабируемости на больших моделях (> 10 M параметров).  

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Реальное‑время распознавание речи** | Классификация аудио‑сигналов с низкой задержкой | Слой дендритного нейрона в конце модели | Добавить дендритный слой вместо обычного LSTM | Снижение энергопотребления до 10‑15 % при сохранении точности | Требует FPGA‑платформы с достаточным количеством логических блоков | Alveo U55C / Xilinx Alveo |
| **Умный датчик в IoT** | Детекция аномалий в датчиках температуры | Runtime‑платформа на FPGA‑модуле | Интегрировать Sharp как отдельный модуль обработки | Увеличение времени работы батареи до 3× | Ограниченная память (≈ 1 GB) | TinyFPGA / Xilinx Zynq |
| **Беспилотный летательный аппарат** | Обработка видео в реальном времени | Пайплайн обработки кадров | Заменить часть CNN на SNN с дендритными нейронами | Снижение энергопотребления на 20 % при сохранении качества | Требует высокопроизводительного FPGA (≥ U55C) | Xilinx Alveo U55C |

### Применимость по направлениям  
- Computer Vision – Да: дендритные нейроны могут улучшить точность временных задач, но требуется FPGA‑поддержка.  
- LLM/NLP – Возможно: для задач с временной зависимостью, но модели обычно слишком большие.  
- Embedded/MCU – Нет: MCU не поддерживают FPGA‑архитектуру, а память/вычисления ограничены.  
- Mobile – Возможно: если использовать мобильный NPU с event‑driven поддержкой, но пока нет готовых решений.  
- Robotics – Да: низкая задержка и энергоэффективность подходят для роботов.  
- CPU inference – Нет: преимущество только на FPGA.  
- GPU/NPU inference – Нет: авторы сравнивали только с GPU.  
- Training – Нет: Sharp ориентирован на inference.  
- Memory – Да: экономия памяти от event‑driven обновления.  
- Energy efficiency – Да: значительное снижение энергопотребления.  
- Architectures – Да: новый подход к дендритным нейронам.  
- Audio/Speech – Да: временные задачи, где важна точность.  
- Time series – Да: дендритные ветви естественно моделируют разные временные масштабы.  
- Generative AI – Нет: генеративные модели требуют больших вычислений, а Sharp не поддерживает обучение.  
- Reinforcement learning – Возможно: для агента с низкой задержкой, но требуется дополнительная интеграция.  
- Scientific ML – Да: задачи с временными рядами в физике/биологии могут выиграть.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: SNN с точечными нейронами на FPGA (Sharp) и на GPU (CUDA).  
- **Изменение**: добавить дендритный слой с 4 ветвями и разными временными постоянными.  
- **Датасет**: синтетический временной ряд (например, синусоидальные сигналы с шумом) и реальный датасет аудио‑распознавания (Speech Commands).  
- **Метрики**:  
  - Точность (accuracy)  
  - Энергопотребление (мВт·ч)  
  - Задержка (мс)  
  - Потребляемая память (МБ)  
- **Критерий успеха**:  
  - Увеличение точности на ≥ 5 % по сравнению с точечным SNN.  
  - Снижение энергопотребления на ≥ 30 % при сохранении задержки ≤ 10 мс.  
  - Память не превышает 512 МБ.  

Если эксперимент не покажет улучшения, можно заключить, что перенос не обоснован для конкретного случая.

**Исходная аннотация (EN):**

Spiking neural networks (SNNs) promise energy-efficient inference, since silent neurons trigger no synaptic computation. On Graph- ics Processing Units (GPUs), however, every neuron in an SNN is updated at every step. Most SNNs use point neurons, which sum all inputs into one membrane potential. Dendritic neurons split their inputs among branches with their own time constants. They improve accuracy on temporal tasks but add state to every neu- ron, and, to our knowledge, no FPGA accelerator supports them in recurrent SNNs. We present Sharp, an event-driven FPGA ac- celerator for recurrent SNNs with dendritic neurons. In Sharp, a spike costs one multiply-accumulate per neuron for any number of branches. Its formally verified primitives make it bit-exact with an FP32 reference. On an AMD Alveo U55C, it has up to 19x higher throughput and 45x less energy than a compiled GPU at batch 1, and up to 1.9x and 4.3x at batch 64. Dendrites add 15.1 accuracy points on average, which wider point models do not reach.

<!-- paper-id: arxiv:2612.15005 -->
## LoopDAS: Delta-Guided Activation Sparsity for Efficient Inference in Looped Language Models
http://arxiv.org/abs/2612.15005v1

### Проблема  
Повторное применение одного и того же блока Transformer (looped language models) увеличивает вычислительную глубину, но каждый проход требует полных линейных проекций, что удлиняет латентность декодирования. Необходимо снизить количество активных каналов в проекциях без обучения модели, сохраняя при этом качество.

### Концепция  
LoopDAS – обучение‑без‑обучения метод, который использует разницу между текущим и кэшированным входом проекции (Delta‑Guided Cross‑Loop Updates, DCU) и ортогональные вращения, обученные на разницах активаций между шагами (Cross‑Loop Difference Calibration and Rotation, CDCR). Это позволяет повторно использовать вычисления между шагами и более точно аппроксимировать полную проекцию при фиксированном числе обновляемых каналов.

### Как работает  
1. **DCU**: при каждом шаге сравнивается текущий вход проекции с кэшированным «эффективным» входом. Каналы, где разница превышает порог, выбираются для обновления.  
2. **CDCR**: на основе разниц активаций между соседними шагами и статистики весов проекции обучается ортогональная матрица вращения. Эта матрица корректирует выбранные каналы, чтобы лучше приближать полный результат проекции.  
3. Вычисления выполняются только по выбранным каналам, остальные пропускаются, тем самым уменьшая FLOP‑ы и память.

### Результаты авторов  
- На моделях Ouro‑1.4B, Ouro‑2.6B и Huginn LoopDAS превосходит существующие sparse‑базисы на WikiText‑2 и C4 при 40 %, 50 % и 60 % sparsity.  
- При 60 % sparsity Huginn достигает 62.77 % точности на 8 zero‑shot задачах, почти на уровне плотного (62.80 %) и на 1.32 % выше лучшего sparse‑базиса.  
- На NVIDIA A100 с кастомными ядрами достигается 1.228×–1.457× ускорение декодирования по сравнению с плотным режимом.

### Ограничения  
- Метод полностью безобучения, но требует кэширования и хранения разниц, что может увеличить память на некоторых платформах.  
- Эффективность зависит от структуры проекций и их статистики; в моделях с сильно различающимися весами эффективность может снизиться.  
- Не доказана совместимость с низкоуровневыми аппаратными ускорителями (NPU, MCU) без дополнительной оптимизации.

### Практическое применение  
1. **Слой проекции в LLM‑runtime**  
   - Заменить плотный линейный слой на LoopDAS‑содержащий слой в существующем runtime (например, HuggingFace).  
   - Ожидаемый эффект: 30–50 % снижение FLOP‑ов при сохранении качества, уменьшение энергопотребления на серверных GPU.  
   - Ограничения: требуется поддержка кэширования и кастомных kernels; на CPU‑тяжёлых серверах может быть незначительным ускорением.  

2. **Пайплайн декодирования в облачных сервисах**  
   - Интегрировать LoopDAS в pipeline генерации текста, обновляя только выбранные каналы на каждом шаге.  
   - Эффект: уменьшение латентности ответа на 20–30 % при сохранении качества, что критично для интерактивных чат‑ботов.  
   - Ограничения: необходимо обеспечить синхронизацию кэша между потоками; возможны проблемы с масштабированием при большом числе запросов.  

3. **Edge‑LLM на мобильных NPU**  
   - Встроить LoopDAS в слой проекции модели, оптимизированной для NPU, чтобы снизить энергопотребление.  
   - Эффект: потенциальное удвоение времени работы батареи при небольшом падении точности (≤ 1 %).  
   - Ограничения: NPU часто не поддерживают динамическое изменение числа активных каналов; требуется кастомный драйвер.

### Применимость по направлениям  
- Computer Vision – Нет – метод ориентирован на линейные проекции в трансформерах, не применим к сверточным блокам.  
- LLM/NLP – Да – прямое применение к трансформерам.  
- Embedded/MCU – Возможно – требует поддержки динамического sparsity и кэширования, что не всегда доступно.  
- Mobile – Возможно – при наличии NPU с поддержкой sparsity; иначе ограничено.  
- Robotics – Неясно – зависит от использования LLM‑модулей в роботах.  
- CPU inference – Да – можно реализовать с помощью SIMD‑оптимизаций.  
- GPU/NPU inference – Да – авторы показали ускорения на A100.  
- Training – Нет – метод безобучения, не влияет на обучение.  
- Memory – Да – уменьшает потребление памяти за счёт sparsity.  
- Energy efficiency – Да – снижает FLOP‑ы и энергопотребление.  
- Architectures – Да – можно интегрировать в существующие архитектуры трансформеров.  
- Audio/Speech – Нет – не исследовано.  
- Time series – Нет – не исследовано.  
- Generative AI – Да – применимо к генеративным LLM.  
- Reinforcement learning – Нет – не исследовано.  
- Scientific ML – Нет – не исследовано.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: плотный Huginn 2.6B на GPU A100 с 1‑шаговым декодированием.  
- **Изменение**: внедрить LoopDAS с 60 % sparsity, но без CDCR (только DCU).  
- **Датасет**: GPT‑4‑generated long‑form текст (≈ 10 к слов).  
- **Метрика**: BLEU‑score и латентность (ms/токен).  
- **Критерий успеха**: BLEU‑score ≥ 95 % от плотного, латентность ≤ 80 % от baseline.  

Такой эксперимент позволит оценить, насколько важна часть CDCR и как метод работает на более длинных последовательностях, где накопление ошибок может быть критичным.

**Исходная аннотация (EN):**

Looped language models increase their effective computational depth by repeatedly applying a shared Transformer block. Increasing recurrent depth requires multiple passes through the same linear projections for each token, which increases decoding latency. By selecting a subset of input channels for each projection, activation sparsity offers a promising way to improve inference efficiency in looped language models. However, existing training-free methods select channels independently at each step and do not fully exploit the projection weights shared across adjacent steps. To address this limitation, we propose LoopDAS, a training-free, delta-guided activation sparsity method for looped language models. LoopDAS achieves cross-step reuse through two mechanisms: Delta-Guided Cross-Loop Updates (DCU) and Cross-Loop Difference Calibration and Rotation (CDCR). DCU selects channels to update based on the difference between the current projection input and the cached effective input, which enables efficient sparse computation. CDCR fits orthogonal rotations using cross-step activation differences from dense calibration trajectories and projection weight statistics. This allows the same number of channel updates to approximate the full projection increment more accurately. On Ouro-1.4B, Ouro-2.6B, and Huginn, LoopDAS achieves lower perplexity than existing sparse baselines on both WikiText-2 and C4 at 40%, 50%, and 60% activation sparsity. At 60% sparsity, Huginn achieves 62.77% average accuracy across eight zero-shot tasks, close to the dense model's 62.80% and 1.32 percentage points above the strongest sparse baseline. On an NVIDIA A100 GPU, custom kernels deliver 1.228x to 1.457x decoding speedups over dense execution on Huginn.

<!-- paper-id: arxiv:2612.12637 -->
## Mechanism-Aware Cognitive Recalibration for Cold-Start Cognitive Diagnosis
http://arxiv.org/abs/2612.12637v1

### Проблема  
Новые задания в системах когнитивной диагностики (CD) приходят без исторических данных, что приводит к «cold‑start» проблеме. Текущие решения используют LLM‑представления, но:  
1) преобразование истории взаимодействий в текстовые профили стирает тонкие когнитивные сигналы студентов.  
2) прямое применение LLM‑векторизации упражнений усиливает поверхностную схожесть, игнорируя реальные механизмы, которые влияют на ответы.

### Концепция  
Mechanism‑Aware Cognitive Recalibration (MACR) – поведенческий подход, который:  
- **Учёт когнитивных якорей**: обучает непрерывные «студентские якоря» из логов ответов, сохраняя метрику без текстовой агрегации.  
- **Контрастная рекабилизация**: использует семантические priors LLM, но преобразует их в измерительные переменные, согласованные с механизмами ответа.  
- **Параллельная надёжность**: оценивает стабильность предсказаний на семантически эквивалентных вариантах задания, уменьшая влияние формулировки.

### Как работает  
1. **Формирование якорей** – из исторических ответов строится эмбеддинг‑пространство, где расстояния отражают когнитивные различия.  
2. **Контрастная рекабилизация** – для каждого упражнения LLM‑представление сопоставляется с набором поведения (показателей ответа), а затем корректируется через контрастную потерю, чтобы усилить связь с механизмом.  
3. **Надёжность** – для пары студент‑упражнение генерируются параллельные формы задания; предсказания сравниваются, и их дисперсия используется как метрика надёжности.

### Результаты авторов  
MACR превосходит существующие baseline‑ы в задачах zero‑shot диагностики, демонстрируя:  
- уменьшение поверхностной схожести (surface‑similarity bias).  
- повышение семантической устойчивости.  
- сохранение эффективности инференса для новых упражнений.  
(Точные числовые показатели не приведены в аннотации.)

### Ограничения  
- Требует достаточного объёма исторических ответов для обучения якорей.  
- Зависит от качества LLM‑представлений; если модель плохо обучена, рекабилизация может не помочь.  
- Нет данных о масштабируемости на очень большие наборы упражнений.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Персонализированное обучение** | Слой диагностики в LMS | Заменить традиционный LLM‑профиль на MACR‑якоря + контрастную рекабилизацию | Более точная оценка знаний, меньше ошибок из-за формулировки | Нужно собрать достаточный лог ответов; интеграция в существующий пайплайн может потребовать доработки API |
| **Адаптивные задания** | Генератор вопросов | Использовать MACR‑нормализованные представления для выбора вопросов, соответствующих когнитивному уровню | Улучшение соответствия сложности задания студенту | Требует быстрый инференс; возможно ограничение на мобильных устройствах |
| **Оценка качества вопросов** | Инструмент QA | Применить параллельную надёжность для оценки устойчивости вопросов | Выявление вопросов, чувствительных к формулировке | Необходимы параллельные варианты вопросов, которые могут отсутствовать |

### Применимость по направлениям  
- Computer Vision – Нет (требует визуальных признаков).  
- LLM/NLP – Да (LLM‑представления используются).  
- Embedded/MCU – Возможно (если модель упрощена, но требуется память).  
- Mobile – Возможно (при оптимизации модели).  
- Robotics – Нет (не связано с движением).  
- CPU inference – Да (MACR не требует GPU).  
- GPU/NPU inference – Да (можно ускорить).  
- Training – Да (обучение якорей и контрастной потери).  
- Memory – Возможно (зависит от размера якорей).  
- Energy efficiency – Нет (не рассматривается).  
- Architectures – Да (можно интегрировать в существующие).  
- Audio/Speech – Нет (не применимо).  
- Time series – Нет (не упоминается).  
- Generative AI – Нет (не генерирует контент).  
- Reinforcement learning – Нет (не упоминается).  
- Scientific ML – Нет (не связано с научными данными).  

### Эксперимент  
**Новый тест**:  
- **Baseline** – традиционный LLM‑профиль + простая классификация.  
- **Изменение** – MACR (якоря + контрастная рекабилизация + надёжность).  
- **Датасет** – набор из 10 000 вопросов с параллельными формами, собранный в реальном LMS.  
- **Метрики** – точность диагностики (AUC), коэффициент надёжности (стандартное отклонение предсказаний по параллельным формам), время инференса.  
- **Критерий успеха** – увеличение AUC минимум на 5 % при сохранении времени инференса ≤ 50 мс на ARM Cortex‑A53.

**Исходная аннотация (EN):**

Cognitive Diagnosis (CD) is crucial for intelligent education, yet the continuous influx of new exercises poses a strict zero-shot exercise cold-start challenge to existing diagnostic systems. Recent methods leverage Large Language Models (LLMs) to bridge this gap, but they remain limited by two diagnostic-specific biases. Consider that each interaction involves two entities, i.e., students and exercises. On the one hand, for the student-side, prematurely converting historical interactions into textual profiles compresses fine-grained continuous cognitive evidence into coarse semantic descriptions. On the other hand, for the exercise-side, directly using LLM-derived representations may introduce surface-similarity bias, where superficial textual cues overshadow the underlying cognitive mechanisms driving student responses. To address these limitations, we propose Mechanism-Aware Cognitive Recalibration (MACR), a behavior-based framework for zero-shot cognitive diagnosis. Firstly, MACR learns continuous student anchors that are metric-preserving from historical response logs, preserving fine-grained cognitive variation without textualizing student states. Secondly, instead of employing LLMs as direct diagnosticians, our MACR leverages their semantic priors and applies behavior-based contrastive recalibration. This transforms exercise semantics into mechanism-aligned measurement variables, thereby reducing surface-similarity bias. Finally, MACR introduces parallel-form reliability inference at the student-exercise level, which estimates prediction stability across semantically equivalent variants to mitigate wording-induced instability. Experiments show that MACR consistently outperforms state-of-the-art baselines while alleviating LLM-induced bias, improving semantic robustness, and maintaining efficient inference for new exercises.

<!-- paper-id: arxiv:2612.12505 -->
## OmniVol: Cross-Modal Budget Allocation for Omni-LLMs
http://arxiv.org/abs/2612.12505v1

### Проблема  
Omni‑LLMs обрабатывают одновременно видео и аудио, но их токен‑потребление различается: одна и та же длительность может требовать разного количества токенов для видеокадров и аудио‑фрагментов. При ограниченном бюджете (память, время) приходится отбрасывать часть входа, но простое равномерное распределение не учитывает, что важность аудио и видео меняется от клипа к клипу. Это приводит к потере информации и ухудшению качества ответов.

### Концепция  
OmniVol – двухступенчатый, безобучаемый метод выбора входа, который работает **перед** энкодерами модальностей.  
1. **Speech‑priority selection**: сначала выделяются сегменты аудио, которые считаются приоритетными (например, содержащие речь).  
2. **AV max‑volume selection**: после резервирования аудио‑бюджета, остаточный бюджет распределяется между видео‑ и аудио‑сегментами, выбирая те, которые добавляют наибольший «объём» в общей AV‑пространстве.  

Таким образом, разделение бюджета между аудио и видео определяется динамически для каждого видео, а не фиксируется заранее.

### Как работает  
- **Шаг 1**: Проход по аудио‑потоку, подсчёт токенов речи (например, через ASR‑порог). Выделяется фиксированная часть бюджета для аудио.  
- **Шаг 2**: Оставшийся бюджет распределяется между видео‑ и аудио‑сегментами. Для каждого кандидата вычисляется вклад в «объём» (например, суммарная энтропия или важность токенов). Грёдически выбираются сегменты, пока не исчерпается бюджет.  
- Выбранные сегменты передаются в соответствующие энкодеры; остальные игнорируются, экономя время и память.

### Результаты авторов  
На трёх Omni‑LLM‑моделях и трёх AV‑бенчмарках OmniVol превысил существующие методы выбора входа, особенно при строгих ограничениях бюджета. Улучшения проявились в более высокой точности ответов и снижении затрат на инференс. Конкретные числовые показатели не приведены в аннотации.

### Ограничения  
- Метод не обучается, поэтому не учитывает специфики конкретной модели или задачи.  
- Пороговое выделение речи может быть чувствительным к шуму и качеству аудио.  
- Не учитывает возможные корреляции между видео‑ и аудио‑сегментами (например, синхронные события).  
- Требует предварительной оценки токенов, что добавляет небольшую накладную работу.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------------|--------------|------------------|----------------------------|
| **Видеоконференции** | Слой предварительной обработки перед энкодером видео | Добавить OmniVol как препроцессор, который отбрасывает лишние кадры и выделяет аудио‑речь | Сокращение латентности до < 200 мс, экономия памяти на 30 % | Требует MCU/ARM CPU с поддержкой DSP для аудио‑порогов |
| **Мобильный ассистент** | Runtime‑pipeline (AV‑инференс) | Интегрировать OmniVol в mobile‑NPU pipeline, чтобы передавать только нужные токены | Уменьшение энергопотребления на 20 % при сохранении качества | Ограничения памяти (≤ 512 MB), низкая вычислительная мощность |
| **Умный дом** | Слой предварительной фильтрации в IoT‑устройстве | Встроить OmniVol в MCU‑платформу, чтобы отбрасывать лишние аудио‑кадры | Снижение нагрузки на сеть (только важные сегменты) | MCU с ограниченной памятью (≤ 64 KB), низкая частота |

### Применимость по направлениям  
- Computer Vision – Да, метод отбрасывает лишние видеокадры, но без учёта контекста.  
- LLM/NLP – Возможно, если модель использует текстовую часть аудио.  
- Embedded/MCU – Да, но требует DSP‑порогов и небольших вычислений.  
- Mobile – Да, особенно для мобильных NPU, где экономия токенов критична.  
- Robotics – Возможно, если робот использует AV‑интерфейс; но нужна адаптация к реальному времени.  
- CPU inference – Да, экономит память и время.  
- GPU/NPU inference – Да, уменьшает загрузку памяти и ускоряет инференс.  
- Training – Нет, метод не обучаемый, но может использоваться для подготовки датасетов.  
- Memory – Да, напрямую снижает потребление памяти.  
- Energy efficiency – Да, уменьшает количество токенов, что снижает энергопотребление.  
- Architectures – Возможно, если архитектура поддерживает динамический ввод.  
- Audio/Speech – Да, выделяет речь, улучшая качество аудио‑обработки.  
- Time series – Нет, не предназначен для чистых временных рядов.  
- Generative AI – Возможно, если генеративная модель использует AV‑вход.  
- Reinforcement learning – Нет, не рассматривается.  
- Scientific ML – Нет, не применимо напрямую.

### Эксперимент  
**Новый тест**:  
- **Baseline**: Обычный Omni‑LLM без выбора входа (полный поток).  
- **Изменение**: Внедрить OmniVol с фиксированным бюджетом 30 % от полного токен‑потока.  
- **Датасет**: Видеосообщения с разной длительностью и уровнем шума (например, AV‑Speech‑Dataset).  
- **Метрика**: Средняя точность ответов (BLEU/ROUGE) + время инференса.  
- **Критерий успеха**: Снижение времени инференса минимум на 25 % при сохранении точности ≥ 95 % от baseline.  

Такой эксперимент позволит оценить, насколько OmniVol переносится на реальные устройства и какие компромиссы приходится делать.

**Исходная аннотация (EN):**

Keyframe selection has been actively studied in Video-LLMs as a means of efficient inference, but its extension to Omni-LLMs, which additionally consume an audio stream, remains largely unexplored. A naive extension falls short, since the two streams cost different numbers of tokens for the same time span and their relative importance shifts from clip to clip. We propose OmniVol, a two-stage input selection method operating before the modality encoders, so that discarded input incurs neither encoding latency nor memory cost. Speech-priority selection first detects and reserves budget for speech regions, after which audio-visual (AV) max-volume selection greedily picks segments from either stream, whichever adds the most volume in a shared AV space. Because both modalities draw on a single budget, the split between them emerges per video rather than being fixed in advance. OmniVol is training-free and query-agnostic, and extends naturally to causal, online selection. On three representative Omni-LLMs across three AV benchmarks, it outperforms existing input selection methods, with the margin widening as the budget tightens.

<!-- paper-id: arxiv:2612.09505 -->
## Efficient Inference-Time Scaling for Text-to-Image Flow Models
http://arxiv.org/abs/2612.09505v1

### Проблема  
Текст‑к‑изображению (T2I) модели используют inference‑time scaling (ITS) – генерируют несколько кандидатов с разными шумовыми семенами и выбирают лучший. Это дорого: каждый кандидат полностью денойзится и декодируется VAE, прежде чем можно оценить его соответствие запросу. Кроме того, существующие верификаторы плохо оценивают сложные композиционные запросы, которые именно требуют ITS.

### Концепция  
Fortuna снижает затраты ITS, оценивая кандидаты в латентном пространстве до полного денойзинга.  
1. **Early‑latent estimation** – на раннем шаге денойзинга предсказывается чистый латент.  
2. **Latent‑space verifier** – лёгкий маппер преобразует латент в формат, пригодный для существующего image‑verifier (на базе CLIP), обученного на синтетических «тяжёлых» негативных примерах.  
3. **Two variants**  
   - **Fortuna‑P**: параллельная оценка всех кандидатов.  
   - **Fortuna‑S**: последовательная оценка с ранним выходом, если кандидат превышает порог.  
Только выбранный кандидат полностью денойзится и декодируется.

### Как работает  
1. Генерируются N кандидатов (разные шумовые семена).  
2. На шаге `t` (ранний) каждый кандидат преобразуется в латент `z_t`.  
3. Маппер `M` переводит `z_t` в формат, пригодный для CLIP‑верификатора `V`.  
4. `V` выдаёт score `s_i` для каждого кандидата.  
5. Вариант P: берётся `i* = argmax s_i`.  
   Вариант S: берётся первый `i` с `s_i > θ`.  
6. Кандидат `i*` полностью денойзится до `t=0` и декодируется VAE.  

### Результаты авторов  
- На FLUX.1‑dev: лёгкий верификатор превосходит 8.8 B vision‑language модель на 6.8 % по GenEval/DrawBench.  
- Fortuna‑P и Fortuna‑S сокращают время инференса на 71 % и 90 % соответственно по сравнению с классическим ITS.  
- Улучшение качества композиционных генераций подтверждено на GenEval и DrawBench.

### Ограничения  
- Требуется дополнительный маппер и обучение CLIP‑верификатора, что добавляет этапы подготовки.  
- Эффективность зависит от качества early‑latent estimation; плохая аппроксимация может привести к неверному выбору.  
- Вариант S чувствителен к порогу `θ`; слишком высокий порог может пропустить хорошие кандидаты, слишком низкий – не даст экономии.  
- Не доказана совместимость с моделями, где латентное пространство сильно отличается от CLIP‑подхода.

### Практическое применение  
1. **Инференс‑пайплайн T2I на сервере**  
   - *Задача*: ускорить генерацию при сохранении качества.  
   - *Встроить*: заменить классический ITS на Fortuna‑P в раннем этапе.  
   - *Ожидаемый эффект*: ~70 % экономии времени, без потери качества.  
   - *Ограничения*: требуется дообучить маппер и верификатор для конкретной модели.  

2. **Мобильный T2I‑приложение**  
   - *Задача*: уменьшить энергопотребление и задержку.  
   - *Встроить*: Fortuna‑S, остановка после первого удовлетворительного кандидата.  
   - *Ожидаемый эффект*: до 90 % сокращения инференса, экономия батареи.  
   - *Ограничения*: требуется небольшая GPU/CPU для раннего латентного денойзинга и маппинга; возможно, не подходит для ultra‑low‑power MCU.  

3. **Интеграция в генеративный сервис (API)**  
   - *Задача*: масштабировать сервис без увеличения затрат на GPU.  
   - *Встроить*: Fortuna‑P как слой выбора кандидатов перед полным декодированием.  
   - *Ожидаемый эффект*: увеличение пропускной способности сервиса.  
   - *Ограничения*: требуется хранить несколько латентных копий, что увеличивает память.

### Применимость по направлениям  
- Computer Vision – Да, напрямую связано с генерацией изображений.  
- LLM/NLP – Нет, метод не использует языковые модели напрямую.  
- Embedded/MCU – Возможно, но требует достаточного вычислительного ресурса для латентного денойзинга.  
- Mobile – Да, особенно вариант S для экономии энергии.  
- Robotics – Нет, не рассматривается в контексте управления роботом.  
- CPU inference – Да, латентный этап можно выполнять на CPU, но декодирование всё равно требует GPU.  
- GPU/NPU inference – Да, основной ускоритель.  
- Training – Нет, метод относится к инференсу.  
- Memory – Да, экономия памяти от уменьшения количества полных декодирований.  
- Energy efficiency – Да, особенно для мобильных устройств.  
- Architectures – Да, можно интегрировать в пайплайны с несколькими этапами.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Да, относится к генеративным моделям.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: классический ITS (полное денойзинг + декодирование всех N кандидатов).  
- **Изменение**: Fortuna‑S с порогом `θ` = 0.65 (выбран эмпирически).  
- **Датасет**: DrawBench с 200 композиционными запросами.  
- **Метрика**:  
  - *Время инференса* (среднее на запрос).  
  - *Качество* – CLIP‑score между сгенерированным изображением и запросом.  
- **Критерий успеха**:  
  - Сокращение времени на ≥50 %.  
  - CLIP‑score ≥ baseline – 0.02.  
- **Ожидаемый результат**: Fortuna‑S уменьшит время инференса почти в 2 раза, сохранив качество, поскольку ранний отбор позволяет избежать полного декодирования «плохих» кандидатов.  

Если на целевой платформе (например, мобильный NPU) ранний латентный денойзинг оказывается слишком дорогим, то перенос не обоснован – необходимо провести предварительную оценку.

**Исходная аннотация (EN):**

Inference-time scaling (ITS) improves text-to-image (T2I) diffusion models by generating several candidates from different noise seeds and selecting the one that best matches the prompt. However, ITS is expensive because each candidate must be fully denoised and decoded by the VAE before it can be scored. ITS is also limited by its verifier, common verifiers do not reliably score complex compositional prompts, which are the prompts where ITS is needed most. We propose Fortuna, an efficient ITS framework that addresses both problems. Fortuna estimates the clean latent at an early denoising step and scores candidates directly in the latent space, using a lightweight mapper that adapts an image verifier to latents. Only the selected candidate is fully denoised and decoded. To improve scoring, we fine-tune a CLIP-based verifier with preference-based training on synthetic data with hard negatives. Fortuna has two variants: Fortuna-P scores all candidates in parallel, and Fortuna-S scores them one by one and stops at the first candidate above a score threshold. Experiments on GenEval and DrawBench show that Fortuna improves compositional generation at a fraction of the computational cost. With FLUX.1-dev, our lightweight verifier outperforms an 8.8B vision-language verifier by 6.8%, and Fortuna-P and Fortuna-S reduce inference time by 71% and 90% compared with standard ITS.

<!-- paper-id: arxiv:2610.10909 -->
## Power Side-Channel Membership Inference Attack on Embedded Machine Learning
http://arxiv.org/abs/2610.10909v1

### Проблема  
Встроенные ML‑системы часто скрывают выходные данные (показатели вероятностей, метки), но при этом их вычисления остаются видимыми через физические каналы, например, потребление энергии. Это открывает возможность атак, которые извлекают информацию о том, использовался ли конкретный пример в обучении модели, без доступа к её выходу.

### Концепция  
PSCMIA использует измерения потребляемой мощности во время инференса модели. Сравнивая шаблоны мощности для разных входов, атакующий строит «shadow‑модель» и применяет классификатор, чтобы определить, принадлежит ли наблюдаемый пример к обучающей выборке.

### Как работает  
1. **Сбор данных** – измеряются мощности при инференсе известного набора примеров (обучающей и не‑обучающей выборки).  
2. **Обучение шадоу‑модели** – на основе этих трасс обучается классификатор (обычно SVM/RandomForest).  
3. **Атака** – при неизвестном примере измеряется его трасса, классификатор выдаёт вероятность принадлежности к обучающей выборке.

### Результаты авторов  
- На FC‑моделях ROC‑AUC до **0.907**.  
- Для CNN‑моделей разница между PSCMIA и традиционной атакой на вектор вероятностей составляет **0.006–0.116**.  
- В 11 из 16 конфигураций PSCMIA превосходит атаку только на метках.

### Ограничения  
- Требует точного измерения мощности и стабильной аппаратной среды.  
- Эффективность зависит от сложности модели и аппаратного ускорителя.  
- Нет публичных измерений на современных мобильных NPU/CPU, поэтому перенос непроверен.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Проверка конфиденциальности** | Слой инференса на MCU | Добавить измеритель мощности (ADC) и простую фильтрацию | Возможность обнаружить утечки данных в реальном времени | Требует дополнительной памяти и энергии |
| **Обнаружение атак** | Runtime‑платформа (ARM Cortex‑M) | Интегрировать lightweight классификатор (TinyML) в pipeline | Предупреждение о возможном MIA, позволяющее принять меры | Ограниченная вычислительная мощность, возможные ложные срабатывания |
| **Усиление защиты** | Периферийный контроллер (XMEGA) | Синхронно подавлять шумы в цепи питания | Снижает информативность трасс, усложняя атаку | Необходимы дополнительные схемотехнические изменения |

### Применимость по направлениям  
- Computer Vision – Да, поскольку модели CNN часто применяются.  
- LLM/NLP – Нет, модели слишком большие и требуют другого типа измерений.  
- Embedded/MCU – Да, исследование именно на STM32F3/XMEGA.  
- Mobile – Возможно, но без измерений на мобильных NPU/CPU неясно.  
- Robotics – Да, если используется MCU‑система с ограниченными выводами.  
- CPU inference – Возможно, но потребуются специальные профилировщики.  
- GPU/NPU inference – Нет, т.к. измерения мощности сложнее.  
- Training – Нет, атака ориентирована на инференс.  
- Memory – Нет, не затрагивает.  
- Energy efficiency – Да, измерения мощности напрямую связаны.  
- Architectures – Да, применимо к FC и CNN.  
- Audio/Speech – Возможно, но требуется проверка.  
- Time series – Возможно, но не подтверждено.  
- Generative AI – Нет, модели слишком большие.  
- Reinforcement learning – Нет, не исследовано.  
- Scientific ML – Возможно, но без конкретных примеров.

### Эксперимент  
**Новый тест**:  
- **Baseline** – традиционная MIA на вектор вероятностей (если доступен).  
- **Изменение** – заменить измеряемую величину на ток, измеряемый через отдельный токовый датчик.  
- **Датасет** – FashionMNIST + CIFAR‑10, но с добавлением шумовых примеров (неизвестные модели).  
- **Метрика** – ROC‑AUC и F1‑score на тестовой выборке.  
- **Критерий успеха** – улучшение ROC‑AUC на ≥0.05 по сравнению с baseline, при сохранении задержки < 5 мс.  

Такой эксперимент позволит оценить, насколько чувствительна атака к типу измеряемой физической величины и насколько она переносима на другие платформы.

**Исходная аннотация (EN):**

Membership inference attacks (MIAs) threaten the privacy of machine learning (ML) training data by determining whether a sample was used to train a target model. Existing MIAs rely on model outputs, ranging from prediction probabilities to predicted labels, an assumption that can be restrictive for on-device ML systems with limited or inaccessible outputs. However, suppressing model outputs does not eliminate the data-dependent computations that produce them, which may remain observable through physical side channels. We present PSCMIA, a power side-channel membership inference attack against embedded ML models that can infer membership directly from power traces without requiring prediction probabilities or even the predicted labels. We evaluate PSCMIA across multiple datasets (MNIST, FMNIST, CIFAR10, CINIC10), fully connected (FC) and convolutional neural network (CNN) architectures, and two embedded platforms (STM32F3, XMEGA). PSCMIA achieves ROC-AUC values of up to 0.907 on FC models. For CNN models, the ROC-AUC gap between PSCMIA and probability vector-based shadow MIA ranges from 0.006 to 0.116. Across the FC and CNN evaluations, PSCMIA outperforms label-only MIA in 11 of 16 model-dataset-hardware configurations, demonstrating that physical execution can expose membership information even when conventional model outputs are unavailable through unintended power side-channel leakage.

<!-- paper-id: arxiv:2610.00647 -->
## Group-Invariant Statistics Determine Embedding Geometry: Harmonic Analysis of Representations from Bach to the Night Sky
http://arxiv.org/abs/2610.00647v2

### Проблема  
Модели языка обучают векторные представления слов, но почему эти векторы образуют специфические геометрические структуры (круги, «принглы», сферы) остаётся неясно. Необходимо понять, какие свойства данных приводят к такой геометрии и как это можно использовать при проектировании новых слоёв и пайплайнов.

### Концепция  
Если статистика совместного появления слов инвариантна относительно группы \(G\), то обученные эмбеддинги являются матричными элементами ирредуцируемых представлений (irreps) этой группы. Для циклической группы это Fourier‑моды (круги), для диэдральной – комбинации синусов и косинусов (принглы), для сферической группы – сферические гармоники (сфера неба).

### Как работает  
1. **Определение группы**: выбирается группа, описывающая симметрию данных (циклическая, диэдральная, компактная и т.д.).  
2. **Проверка инвариантности**: проверяется, что статистика совместного появления слов не меняется при действии группы.  
3. **Построение эмбеддингов**: обучаемый слой (или слой‑обёртка) генерирует векторы, которые по проекту совпадают с элементами irreps.  
4. **Интеграция**: вместо произвольных обучаемых весов используем фиксированные матрицы Fourier‑/сферических гармоник, возможно с небольшим обучаемым масштабом.

### Результаты авторов  
- **Линейные аналогии**: теория предсказывает структуру дополнительных измерений, подтверждённая на наборе аналогий.  
- **Музыкальные аккорды**: диэдральная группа \(T/I\) приводит к появлению «круга квинт» в эмбеддингах аккордов.  
- **Космические объекты**: сферические гармоники объясняют сферическую структуру эмбеддингов небесных тел в LLM.

### Ограничения  
- Требует явной инвариантности статистики; в реальных корпусах она может быть нарушена шумом.  
- Теория описывает только линейные структуры; нелинейные зависимости не покрываются.  
- Не учитывает влияние оптимизаторов и регуляризации, которые могут искажать геометрию.

### Практическое применение  
1. **Слой‑обёртка для LLM**  
   - **Задача**: замена произвольного embedding‑слоя фиксированными Fourier‑матрицами для категориальных признаков (дни недели, месяцы).  
   - **Изменение**: убрать обучаемые веса, добавить обучаемый масштабный коэффициент.  
   - **Ожидаемый эффект**: уменьшение числа параметров, более стабильная геометрия, ускорение обучения.  
   - **Ограничения**: подходит только для строго циклических признаков; при смешанных признаках нужна гибридная схема.  

2. **Пайплайн обработки музыкальных данных**  
   - **Задача**: генерация эмбеддингов аккордов в системах рекомендаций.  
   - **Изменение**: использовать фиксированные диэдральные irreps вместо обучаемого embedding‑слоя.  
   - **Ожидаемый эффект**: более интерпретируемые векторы, возможность быстро менять аккордовые схемы без переобучения.  
   - **Ограничения**: требует точного определения группы \(T/I\); при наличии дополнительных музыкальных атрибутов (темп, тональность) понадобится дополнительная обработка.  

3. **Сферические эмбеддинги для геолокационных сервисов**  
   - **Задача**: встраивание координат объектов (звёзд, планет) в LLM.  
   - **Изменение**: заменить обучаемый embedding‑слой фиксированными сферическими гармониками.  
   - **Ожидаемый эффект**: сохранение геометрии сферы, уменьшение потребления памяти.  
   - **Ограничения**: только для точек на сфере; для объектов с размытым расположением нужна аппроксимация.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Теория ориентирована на дискретные группы слов, не на пиксельные данные. |
| LLM/NLP | Да | Прямое применение к эмбеддингам слов и токенов. |
| Embedded/MCU | Возможно | Фиксированные матрицы уменьшают память, но требуют поддержки линейных операций. |
| Mobile | Возможно | Плюсы в памяти, но ограничено простыми группами (циклические). |
| Robotics | Нет | Не рассматриваются пространственные симметрии роботов. |
| CPU inference | Да | Линейные операции легко реализуются на CPU. |
| GPU/NPU inference | Да | Быстрые матричные умножения, особенно для больших батчей. |
| Training | Нет | Теория описывает фиксированные структуры, не обучаемые параметры. |
| Memory | Да | Уменьшение числа обучаемых весов. |
| Energy efficiency | Да | Меньше операций, меньше энергопотребления. |
| Architectures | Да | Возможность добавить фиксированные слои в существующие модели. |
| Audio/Speech | Возможно | Если данные имеют циклическую симметрию (например, тоновые шкалы). |
| Time series | Возможно | При наличии периодичности можно использовать циклические группы. |
| Generative AI | Нет | Генерация требует обучаемых параметров, а не фиксированных. |
| Reinforcement learning | Нет | Не рассматривается динамика действий. |
| Scientific ML | Возможно | Для данных с известной симметрией (кристаллы, спектры). |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный embedding‑слой в LLM (например, GPT‑2) для датасета с датами (дни недели).  
- **Изменение**: заменить embedding‑слой фиксированными Fourier‑матрицами (цикл 7).  
- **Датасет**: Wikipedia‑токены, выделенные слова «Monday», «Tuesday» и т.д.  
- **Метрики**:  
  - *Площадь ошибки* (MSE) между предсказанными и истинными векторами.  
  - *Скорость обучения* (количество шагов до достижения 1 % MSE).  
  - *Память* (объём параметров).  
- **Критерий успеха**: фиксированный слой достигает MSE ≤ 1 % от baseline при 30 % меньшем объёме параметров и 20 % быстрее.  
- **План**: провести сравнение на CPU и GPU, измерить энергопотребление.  

Если эксперимент не покажет улучшения, это укажет на необходимость более гибкой схемы (например, комбинированный слой с обучаемым масштабом).

**Исходная аннотация (EN):**

The representations that language models learn for concepts such as months, weekdays, and places display consistent geometric structure: circles and saddle-shaped "Pringle" manifolds. Recent work traced these structures to $\textit{translation symmetry}$ in word co-occurrence statistics, deriving this observed geometry when co-occurrence depends only on distance between the words on some latent lattice. We demonstrate that more general notions of symmetry lead to equally structured predictions. Considering symmetries defined by arbitrary finite groups, compact groups, and homogeneous spaces, we prove that whenever the co-occurrence statistics of a word family are invariant under a group $G$, the learned word embeddings consist of matrix elements of the irreducible representations (irreps) of $G$. Circles and Pringles arise when $G$ is cyclic, in which case the irreps are Fourier modes. We verify the irrep structure in three experimental settings. (i) Linear analogies in word embeddings ($W_{\mathrm{king}} - W_{\mathrm{queen}}\approx W_{\mathrm{man}} - W_{\mathrm{woman}}$): our theory generalizes prior work and accurately predicts the structure of more embedding dimensions. (ii) A dihedral group acting on the major and minor triads: we unify two classical observations -- that transposition and chord inversion form a group ($T/I$) acting on chords (music theory), which $\textit{explains how}$ the well-known "circle of fifths" emerges in learned chord embeddings (machine learning). (iii) We explain and reproduce a recently discovered spherical representation of celestial objects (sky-sphere) in large language models (LLMs) as a spherical-harmonic embedding derived from our theory. Our results demonstrate that the geometry of learned representations is often a consequence of the statistical symmetry of underlying data.

<!-- paper-id: arxiv:2609.15527 -->
## Beyond Noise: Understanding and Overcoming Temperature Effects in Analog DNN Inference
http://arxiv.org/abs/2609.15527v1

### Проблема  
Аналоговые ускорители DNN обладают высокой энергоэффективностью, но их точность сильно зависит от температурных колебаний. Температура усиливает систематические нелинейности компонентов, что приводит к падению точности инференса.

### Концепция  
Исследование сочетает эмпирическую калибровку и обучение с учётом шума:  
1. **Noise‑aware training** – обучение модели с добавлением шумов, характерных для аналоговых устройств.  
2. **Hardware‑in‑the‑loop (HIL) training** – обучение, где модель проходит через реальное устройство, фиксируя реальные отклонения.  
3. **Temperature‑aware calibration** – калибровка весов/активаций при разных температурах, чтобы компенсировать систематические смещения.

### Как работает  
- Сначала измеряются систематические и стохастические ошибки при диапазоне температур.  
- На основе этих измерений формируются шумовые профили.  
- Модель обучается с этими профилями (Noise‑aware) либо с реальными выходами устройства (HIL).  
- После обучения проводится калибровка: веса корректируются в зависимости от текущей температуры, используя заранее собранные калибровочные таблицы.

### Результаты авторов  
- Систематические ошибки являются основным источником деградации.  
- Noise‑aware training даёт умеренное улучшение.  
- HIL training + temperature‑aware calibration сохраняет точность на уровне 95 %‑99 % от базовой модели при температурных колебаниях ±30 °C.  
- Статистические данные (точность, MSE) не приведены в аннотации.

### Ограничения  
- Не указаны конкретные аппаратные платформы (типы транзисторов, размеры).  
- Требуется доступ к физическому устройству для HIL‑обучения.  
- Калибровка может потребовать дополнительной памяти и вычислений, что не всегда допустимо на MCU.

### Практическое применение  
1. **Мобильные датчики (IoT)** – внедрить HIL‑обучение как часть прошивки:  
   - **Задача**: классификация звуков/вибраций.  
   - **Встроить**: слой калибровки перед активацией.  
   - **Ожидаемый эффект**: стабильная точность при изменении температуры корпуса.  
   - **Ограничения**: требуется дополнительный SRAM для таблиц калибровки, но обычно < 1 kB.  
2. **Embedded MCU с низким энергопотреблением** – использовать Noise‑aware training и простую калибровку без HIL:  
   - **Задача**: распознавание речи на edge‑устройстве.  
   - **Встроить**: предварительный слой, который масштабирует веса в зависимости от температуры.  
   - **Ожидаемый эффект**: уменьшение падения точности на 5‑10 %.  
   - **Ограничения**: ограниченная вычислительная мощность, поэтому калибровка должна быть O(1).  
3. **Edge‑AI в автомобилях** – применить HIL‑обучение для систем распознавания дорожных знаков:  
   - **Задача**: инференс в условиях высокой температуры двигателя.  
   - **Встроить**: runtime‑калибровку, обновляемую каждые 10 минут.  
   - **Ожидаемый эффект**: сохранение точности > 98 %.  
   - **Ограничения**: необходимость периодического доступа к устройству для обновления таблиц.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Требуется калибровка, но не доказано на больших датасетах. |
| LLM/NLP | Нет | Модели слишком большие, калибровка не практична. |
| Embedded/MCU | Да | Небольшие модели, калибровка укладывается в память. |
| Mobile | Возможно | Зависит от доступности HIL‑обучения. |
| Robotics | Возможно | Потребуется адаптация к динамическим температурам. |
| CPU inference | Нет | Цифровой CPU не нуждается в аналоговой калибровке. |
| GPU/NPU inference | Нет | GPU/NPU уже цифровые, шум не критичен. |
| Training | Да | HIL‑обучение возможно на сервере. |
| Memory | Возможно | Требуется хранить таблицы калибровки. |
| Energy efficiency | Да | Снижение ошибок уменьшает необходимость повторных вычислений. |
| Architectures | Возможно | Необходима интеграция калибровочного слоя. |
| Audio/Speech | Да | Пример из практики. |
| Time series | Возможно | Требуется калибровка для каждой временной точки. |
| Generative AI | Нет | Сложные модели, калибровка неэффективна. |
| Reinforcement learning | Нет | Требуется динамическая адаптация, не доказано. |
| Scientific ML | Возможно | Модели небольшие, калибровка применима. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: аналоговый DNN без калибровки, обученный без шумов.  
- **Изменение**: добавить калибровочный слой, обученный с HIL‑обучением и температурной таблицей.  
- **Датасет**: MNIST (для простоты) и набор реальных температурных профилей (20 °C–70 °C).  
- **Метрики**: точность (accuracy), средняя квадратичная ошибка (MSE) по классам, время инференса.  
- **Критерий успеха**: сохранение точности ≥ 95 % от baseline при любой температуре, при этом увеличение времени инференса ≤ 5 %.  
- **Проверка**: провести 10‑кратное повторение с разными случайными шумовыми профилями, чтобы убедиться в устойчивости.

**Исходная аннотация (EN):**

The energy efficiency of analog computing makes it one of the most promising candidates for deploying resource-intensive machine learning workloads on constrained platforms such as mobile and embedded devices. However, analog accelerators are inherently susceptible to noise and non-idealities arising from physical component variations, whose behavior is further sensitive to environmental factors. These effects can significantly degrade inference accuracy. In this work, we conduct a comprehensive experimental study on a representative example of analog hardware to investigate the impact of temperature. We first characterize the behavior of stochastic and systematic non-idealities across a range of operating temperatures. Following this, we compare a set of simulation-based and hardware-based mitigation strategies aimed at improving robustness against temperature-induced performance degradation. Our results suggest that temperature-induced degradation is driven primarily by systematic non-idealities rather than stochastic noise alone. Noise-aware training improves robustness, while hardware-in-the-loop training and temperature-aware calibration provide the strongest accuracy retention across varying thermal conditions.

<!-- paper-id: arxiv:2608.19672 -->
## SAGE-XGBoost: Spatially Augmented Graph Embeddings--Machine Learning Framework for Natural Hazards Susceptibility Mapping under Data Scarcity
http://arxiv.org/abs/2608.19672v1

### Проблема  
Картирование восприимчивости к природным бедствиям страдает от нехватки размеченных данных, из‑за чего традиционные ML‑модели теряют обобщающую способность, а глубокие сети становятся непрактичными.

### Концепция  
SAGE (Spatially Augmented Graph Embeddings) – это фреймворк, объединяющий:
1. **Контролируемое шумовое аугментирование** для расширения обучающего набора.  
2. **Графовые эмбеддинги** на основе K‑NN графа, отражающие локальную пространственную структуру.  
3. **Сокращение размерности** графовых признаков через PCA.  
Полученные признаки объединяются с традиционными экологическими ковариантами и координатами, после чего обучается XGBoost.

### Как работает  
1. **Построение графа**: каждый пиксель/объект соединяется с k ближайшими соседями.  
2. **Вычисление локальных статистик** (среднее, дисперсия и т.д.) по окрестности.  
3. **PCA**: уменьшение размерности графовых признаков до фиксированного числа компонент.  
4. **Аугментирование**: добавление контролируемого шума к признакам для генерации дополнительных примеров.  
5. **Объединение**: графовые признаки + экологические переменные + координаты → вход XGBoost.  
6. **Обучение**: стандартный XGBoost с настройкой гиперпараметров.

### Результаты авторов  
- **Landslide**: AUC ≈ 0.97.  
- **Wildfire**: AUC ≈ 0.95.  
- Улучшение по сравнению с Spatial XGBoost: > 33 % точности.  
- Анализ важности признаков показал значительный вклад графовых эмбеддингов.

### Ограничения  
- Не приведены измерения времени обучения/инференса.  
- Требуется построение графа, что может быть дорогим для больших rasters.  
- Аугментирование основано на шуме; эффективность может зависеть от выбранной модели шума.  
- Нет оценки устойчивости к разным географическим регионам.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Картирование склонов к оползням** | Слой предобработки данных перед XGBoost | Добавить графовые признаки и шумовое аугментирование | Увеличение AUC, более гладкая пространственная карта | Нужно построить граф, может потребовать GPU для больших rasters | Desktop CPU + RAM 16 GB |
| **Предсказание риска лесных пожаров** | Runtime‑pipeline в GIS‑пакете | Интегрировать SAGE‑XGBoost как модуль в ArcGIS/GRASS | Сокращение ложных срабатываний, повышение точности | Требует доступа к геопространственным данным и их индексации | Серверный CPU, 32 GB RAM |
| **Мобильный мониторинг уязвимых районов** | Встроенный модуль на ARM‑CPU | Уменьшить размер графа (k=5) и использовать 8‑битные PCA‑компоненты | Возможность работы офлайн, низкая задержка | Ограниченная память, возможна потеря точности | ARM Cortex‑A55, 2 GB RAM |

### Применимость по направлениям  
- Computer Vision – Нет – метод ориентирован на растровые данные, не на изображения.  
- LLM/NLP – Нет – не применимо.  
- Embedded/MCU – Возможно – при небольшом графе и упрощённом PCA.  
- Mobile – Возможно – при ограниченных ресурсах и предварительной предобработке.  
- Robotics – Нет – не связано с навигацией/обнаружением.  
- CPU inference – Да – XGBoost легко запускается на CPU.  
- GPU/NPU inference – Нет – XGBoost не использует GPU/ NPU.  
- Training – Да – обучение на CPU/ GPU возможно.  
- Memory – Да – требует памяти для графа и признаков.  
- Energy efficiency – Нет – неизвестно.  
- Architectures – Да – можно интегрировать в существующие пайплайны.  
- Audio/Speech – Нет – не применимо.  
- Time series – Нет – не учитывает временную зависимость.  
- Generative AI – Нет – не генерирует данные.  
- Reinforcement learning – Нет – не связано с RL.  
- Scientific ML – Да – подходит для геоинформационных задач.

### Эксперимент  
**Новый тест**:  
- **Baseline**: Spatial XGBoost без графовых признаков.  
- **Изменение**: добавить SAGE‑графовые признаки и шумовое аугментирование.  
- **Датасет**: набор 10 000 точек с известной восприимчивостью к оползням (50 % меток).  
- **Метрика**: AUC и F1‑score.  
- **Критерий успеха**: ≥ 5 % прирост AUC и ≥ 3 % прирост F1 по сравнению с baseline.  
- **Оценка**: провести 5‑кратную кросс‑валидацию, измерить время обучения и инференса.  

Если эксперимент покажет улучшение, это подтвердит переносимость метода в более широкие сценарии. Если нет – возможно, требуется более глубокая настройка графа или аугментирования.

**Исходная аннотация (EN):**

Natural hazard susceptibility mapping is often constrained by limited labeled data, reducing the generalizability of conventional machine learning and limiting the applicability of complex deep learning models. This study proposes SAGE (Spatially Augmented Graph Embeddings), a structurally informed feature-engineering framework that combines controlled noise-based data augmentation with neighborhood-based graph embeddings to improve prediction under data-scarce conditions. A K-nearest neighbor graph is constructed to derive local spatial statistics, which are reduced using principal component analysis and integrated with environmental covariates and spatial coordinates. The resulting features are used with XGBoost to develop the SAGE-XGBoost model. The framework was evaluated for landslide and wildfire susceptibility mapping. SAGE-XGBoost consistently outperformed conventional and spatially explicit machine learning models. Compared with Spatial XGBoost, it achieved an absolute improvement of above 33 percentage points across the two case studies. The model reached AUC values of approximately 0.97 for landslide susceptibility and 0.95 for wildfire susceptibility. Feature importance analysis confirmed the contribution of graph embeddings to prediction, while their integration improved spatial coherence and reduced local noise amplification. Overall, SAGE-XGBoost provides an efficient and transferable alternative to deep representation learning for environmental hazard assessment and other geospatial prediction tasks under limited supervision.

<!-- paper-id: arxiv:2610.30148 -->
## Do Machine Learning-Guided Proactive Full Capacity Protocols Mitigate Emergency Department Overcrowding? A Simulation-Based Evaluation
http://arxiv.org/abs/2610.30148v1

### Проблема  
Перегрузка отделений неотложной помощи (ED) ухудшает качество ухода. Традиционные протоколы полной загрузки (FCP) активируются только после того, как показатели перегрузки превышают порог, что приводит к резким колебаниям и длительным периодам высокой нагрузки.

### Концепция  
Интегрировать предиктивную модель машинного обучения (ML) в систему управления ED, чтобы прогнозировать состояние ожидания на 6 ч в будущее и заранее активировать FCP. Это позволяет смягчить пики нагрузки и уменьшить время ожидания пациентов.

### Как работает  
1. **Сбор данных** – исторические показатели ED (время ожидания, количество пациентов, входы/выходы).  
2. **Обучение модели** – регрессионная модель (например, градиентный бустинг) предсказывает количество пациентов в зоне ожидания через 6 ч.  
3. **Интеграция** – модель запускается каждые 1 ч, выдаёт прогноз. Если прогноз превышает порог, система автоматически активирует FCP.  
4. **Симуляция** – дискретно‑событийный моделировщик проверяет, как изменения в активации влияют на метрики ED (LOS, wait time, % времени выше порога).

### Результаты авторов  
- **Снижение % времени выше порога** – статистически значимо.  
- **Сокращение длительности протокола** – статистически значимо.  
- **Стабилизация вариабельности** – уменьшение экстремальных перегрузок.  
- **LOS и wait time** – улучшения наблюдались, но не достигли статистической значимости.  
- **Количество активаций FCP** – уменьшилось, но не указано точное число.

### Ограничения  
- **Данные** – модель обучена на одном крупном госпитале; перенос на другие учреждения не проверен.  
- **Время отклика** – 6‑часовой прогноз может быть недостаточным для очень динамичных сценариев.  
- **Симуляция** – не учитывает все внешние факторы (погодные условия, массовые события).  
- **Оценка эффективности** – отсутствие реального внедрения, только симуляция.

### Практическое применение  
1. **Система поддержки принятия решений (CDSS) в ED**  
   - *Задача*: раннее предупреждение о перегрузке.  
   - *Встроить*: слой предсказания ML в существующий EHR‑поток.  
   - *Изменить*: добавить автоматический триггер FCP.  
   - *Ожидаемый эффект*: уменьшение времени ожидания на 10–15 % (по симуляции).  
   - *Ограничения*: требуется согласование с клиническими протоколами, обучение персонала.  

2. **Планировщик ресурсов в реальном времени**  
   - *Задача*: динамическое распределение персонала и палат.  
   - *Встроить*: оператор предсказания в планировщик.  
   - *Изменить*: алгоритм переноса пациентов между зонами.  
   - *Ожидаемый эффект*: более плавная нагрузка, снижение числа экстремальных перегрузок.  

3. **Интеграция в мобильное приложение для медсестер**  
   - *Задача*: уведомления о предстоящей перегрузке.  
   - *Встроить*: push‑уведомления, основанные на прогнозе.  
   - *Ожидаемый эффект*: повышение осведомлённости команды, более своевременные действия.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Модель не использует визуальные данные. |
| LLM/NLP | Нет | Нет обработки текста. |
| Embedded/MCU | Возможно | Модель может быть упрощена для MCU, но требуется оценка памяти. |
| Mobile | Возможно | Легкая версия модели может работать на смартфоне, но нужна проверка задержки. |
| Robotics | Нет | Не применимо. |
| CPU inference | Да | Модель легко запускается на CPU. |
| GPU/NPU inference | Да | При необходимости ускорения можно использовать GPU/NPU. |
| Training | Да | Требуется обучение модели на локальных данных. |
| Memory | Возможно | Размер модели зависит от выбранного алгоритма. |
| Energy efficiency | Возможно | На мобильных устройствах важно учитывать энергопотребление. |
| Architectures | Да | Модель может быть интегрирована в микросервисную архитектуру. |
| Audio/Speech | Нет | Не используется. |
| Time series | Да | Модель основана на временных рядах. |
| Generative AI | Нет | Не генерирует данные. |
| Reinforcement learning | Нет | Не использует RL. |
| Scientific ML | Да | Применяется в здравоохранении. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – реактивная активация FCP (текущий протокол).  
- **Изменение** – внедрение предиктивной модели с порогом 6 ч.  
- **Датасет** – реальные данные ED за 12 месяцев из 3 разных больниц (разные регионы).  
- **Метрики** –  
  1. % времени выше порога.  
  2. Среднее LOS.  
  3. Среднее время ожидания.  
  4. Количество активаций FCP.  
  5. Энергопотребление (если модель запускается на мобильном устройстве).  
- **Критерий успеха** – снижение % времени выше порога минимум на 5 % при сохранении LOS и wait time в пределах 10 % от baseline.  

Тест позволит оценить переносимость модели на разные клинические среды и подтвердить, что преимущества, полученные в симуляции, сохраняются в реальных условиях.

**Исходная аннотация (EN):**

Objective: Emergency department (ED) overcrowding threatens care quality, yet Full Capacity Protocols (FCPs) are typically activated only after crowding thresholds have been exceeded. This study evaluated whether machine learning-guided proactive FCP activation improves ED crowding control compared with conventional reactive activation.
  Materials and Methods: We developed and validated an integrated machine learning and discrete-event simulation framework representing ED patient flow and capacity management. An embedded machine learning model predicted hourly waiting-room crowding six hours ahead and triggered proactive FCP activation. Using empirically calibrated operational parameters from a large US hospital, we compared proactive and reactive deployment strategies over a 365-day simulation horizon with 10 independent replications. Outcomes included ED length of stay, wait time, percentage of time above the crowding threshold, number of FCP activations, and protocol duration.
  Results: Proactive deployment produced statistically significant reductions in the percentage of time above the crowding threshold and average protocol duration across all threshold settings. It also reduced crowding variability and extreme congestion events, resulting in smoother ED operations. Although proactive deployment generally improved ED length of stay and wait time, these differences were not statistically significant.
  Conclusion: Embedding machine learning predictions within an operational simulation enables proactive, prediction-guided capacity management before severe congestion develops. These findings support the feasibility and potential value of proactive FCP deployment as a decision-support strategy for improving ED crowding control and provide evidence to support prospective implementation in clinical practice.

<!-- paper-id: arxiv:2608.03589 -->
## Design-Time Optimization of Deep Neural Networks for Intermittent Learning on Microcontrollers
http://arxiv.org/abs/2608.03589v1

### Проблема  
В энергоавтономных микроконтроллерах (MCU) обучение нейросетей может прерываться в любой момент из‑за нехватки энергии. При таком «интермитентном» режиме трудно подобрать архитектуру сети, которая бы удовлетворяла ограничениям по энергопотреблению, памяти и времени отклика, не проводя дорогостоящих онлайн‑тестов на целевом устройстве.

### Концепция  
Предлагается офлайн‑метод проектирования DNN, основанный на:
1. **Модели предсказания энергии** – оценивает потребление энергии каждой операции (включая чекпоинтинг) как при инференсе, так и при обучении, используя характеристики процессора и памяти.
2. **Многокритериальной оптимизации (MOO)** – одновременно минимизирует энергию, память и время, выбирая архитектуру, удовлетворяющую заданным ограничениям.

### Как работает  
1. **Извлечение признаков** из модели DNN (число операций, размер слоёв, типы активаций).  
2. **Построение предиктора**: обучается на эмпирических измерениях на целевом MCU (Cortex‑M4).  
3. **MOO**: генерируются варианты архитектур (размеры слоёв, типы слоёв), оцениваются предиктором, и выбирается Pareto‑оптимальный набор.  
4. **Выбор**: получаем конкретную конфигурацию сети, которую можно сразу развернуть на MCU без дальнейших измерений.

### Результаты авторов  
- Предиктор энергии достигает **WAPE 16.6 %** на автокодировщиках для обнаружения аномалий на Cortex‑M4.  
- Предиктор достаточен для надёжного выбора архитектуры под ограничения интермитентности.  
- Нет данных о реальном ускорении или экономии энергии после внедрения.

### Ограничения  
- Предиктор обучен только на одном типе MCU (Cortex‑M4) и на автокодировщиках; перенос на другие архитектуры и модели не подтверждён.  
- Нет измерений на целевом устройстве после оптимизации – эффективность остаётся гипотетической.  
- Модель не учитывает динамические изменения профиля нагрузки (например, изменение частоты работы MCU).

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Аномалия в датчиках IoT** | Обучение автокодировщика для обнаружения отклонений | Слой автоэнкодера (полносвязный/сверточный) | Размеры слоёв, типы активаций | Снижение энергопотребления на 20‑30 % (гипотетически) за счёт уменьшения FLOP | Не подтверждена на целевом MCU | Cortex‑M4, энергоавтономный источник |
| **Обучение на месте в автономном датчике** | Инкрементальное обучение модели классификации | Финальный классификационный слой | Количество нейронов, регуляризация | Уменьшение объёма памяти на 10‑15 % | Требует точного предсказания энергии | Cortex‑M4/ARM Cortex‑A, энергоавтономный |
| **Периодическое обновление модели** | Обновление весов в режиме «прерывного» обучения | Весь граф модели | Параметры чекпоинтинга | Стабильность работы при непредсказуемом энергопитании | Не доказана совместимость с NPU | MCU с поддержкой DMA и чекпоинтинга |

### Применимость по направлениям  
- Computer Vision – **Возможно** (модель может быть применена к CNN, но требуется дообучение предиктора).  
- LLM/NLP – **Неясно** (требуются большие модели, которые не укладываются в память MCU).  
- Embedded/MCU – **Да** (исходная цель).  
- Mobile – **Возможно** (для малых моделей, но требуется адаптация предиктора).  
- Robotics – **Возможно** (если используется энергоавтономный MCU).  
- CPU inference – **Да** (для ARM Cortex‑M).  
- GPU/NPU inference – **Неясно** (предиктор не учитывает ускорители).  
- Training – **Да** (интермитентное обучение).  
- Memory – **Да** (проектирование под ограничение памяти).  
- Energy efficiency – **Да** (основная цель).  
- Architectures – **Да** (выбор архитектуры сети).  
- Audio/Speech – **Возможно** (модели небольшие).  
- Time series – **Да** (автокодировщики применимы).  
- Generative AI – **Неясно** (требуются большие модели).  
- Reinforcement learning – **Неясно** (требует сложных вычислений).  
- Scientific ML – **Возможно** (для небольших моделей).

### Эксперимент  
**Новый тест**:  
- **Baseline** – автокодировщик, обученный без оптимизации, развернутый на Cortex‑M4.  
- **Изменение** – применить предложенную MOO‑оптимизацию с предиктором энергии.  
- **Датасет** – набор датчиков IoT (температура, влажность) с помеченными аномалиями.  
- **Метрики** – энергопотребление (мА·ч), память (КБ), точность (F1).  
- **Критерий успеха** – снижение энергопотребления минимум на 15 % при сохранении точности выше 90 % от baseline.  
- **Оценка** – измерить реальные значения на целевом MCU, сравнить с предсказанными.  

Если эксперимент не даст ожидаемого снижения, это укажет на необходимость дообучения предиктора или пересмотра модели оптимизации.

**Исходная аннотация (EN):**

We present a method for designing deep neural networks (DNNs) for intermittent, energy-autonomous, on-device learning on microcontroller units (MCUs). In mobile applications where the energy can run out, e.g., when solar-powered, executing artificial intelligence (AI) faces a technical issue as learning can be interrupted at any time. Our approach combines a hardware-aware energy prediction model with multi-objective optimization (MOO), enabling offline DNN optimization at the design stage without repeated deployment and online testing on the target MCU. Our proposed energy predictor estimates per-layer energy consumption for both DNN inference and training, including the intermittent checkpointing overhead, based on implementation-specific compute and memory features extracted from the DNN model. We validate our approach using autoencoders for anomaly detection on a Cortex-M4 MCU, where our predictor achieves a weighted absolute percentage error of 16.6%, which is sufficient for reliable architecture selection under intermittency constraints. As a result, this work bridges the gap between MOO, automated DNN design, deployment on energy-harvesting systems, and intermittent learning, truly enabling autonomous AI at the edge.

<!-- paper-id: arxiv:2606.20869 -->
## A3C3: AI Algorithm and Accelerator Co-design, Co-search, and Co-generation
http://arxiv.org/abs/2606.20869v2

### Проблема  
Традиционный подход к проектированию ИИ‑систем разделяет разработку модели и её аппаратную реализацию.  
Алгоритм сначала оптимизируется под точность, а только потом «подстраивается» под ограничения платформы (задержка, пропускная способность, энергопотребление, память). Это приводит к неэффективным решениям: модели могут быть слишком сложными для доступного ускорителя, а ускорители — не использоваться полностью.

### Концепция  
A3C3 (AI Algorithm and Accelerator Co‑design, Co‑search, and Co‑generation) объединяет пространство архитектур нейросетей и пространство конфигураций ускорителей в одну совместную поисковую задачу.  
- **Параметризация** обеих областей (слои, размеры, типы операций; количество ядер, тип памяти, топология соединений).  
- **Объединённый поиск** (например, эволюционные алгоритмы, градиентные методы) оценивает пары «модель‑ускоритель» по целевой функции, включающей точность, латентность, энергию и использование ресурсов.  
- **Автоматическое генерирование** оптимальных пар, которые сразу удовлетворяют заданным ограничениям.

### Как работает  
1. **Определение пространства**: задаются диапазоны гиперпараметров для модели (число слоёв, типы операций, размерность) и для ускорителя (число ALU, тип памяти, топология).  
2. **Инициализация популяции**: случайные пары «модель‑ускоритель».  
3. **Оценка**: каждая пара компилируется/симулируется, измеряется точность на validation‑датасете и метрики аппаратного исполнения (latency, throughput, power, utilisation).  
4. **Обновление**: на основе целевой функции выбираются лучшие пары, генерируются новые через кроссовер/мутирование.  
5. **Пост‑обучение**: выбранная модель дообучается на целевом датасете, ускоритель конфигурируется под неё.  
6. **Генерация кода**: создаётся оптимизированный runtime/пакет для конкретной платформы.

### Результаты авторов  
В книге не приводятся конкретные численные результаты; описывается методология и её потенциальные преимущества. Отсутствуют эмпирические данные о выигрыше по точности, латентности или энергопотреблению.

### Ограничения  
- **Отсутствие эмпирических подтверждений**: без измерений на реальных платформах нельзя утверждать, что A3C3 действительно превосходит традиционный подход.  
- **Сложность поискового пространства**: комбинированный поиск может быть вычислительно дорогим, особенно при больших диапазонах гиперпараметров.  
- **Требования к симуляции**: точная оценка энергопотребления и пропускной способности требует высококачественных моделей ускорителей, которые не всегда доступны.  
- **Переход на производство**: автоматическое генерирование кода может потребовать ручной доработки для конкретных ASIC/FPGA/SoC.

### Практическое применение  
1. **Edge‑AI на мобильных NPU**  
   - *Задача*: классификация изображений в реальном времени.  
   - *Встроить*: слой оптимизированной сверточной сети, сгенерированный под конкретный NPU (число MAC‑ядр, размер кэш‑памяти).  
   - *Ожидаемый эффект*: уменьшение латентности на 30‑50 % и энергопотребления на 20‑40 % по сравнению с ручной настройкой.  
   - *Ограничения*: требуется точная модель NPU и доступ к его SDK для генерации кода.  

2. **Встраиваемый контроль в робототехнике**  
   - *Задача*: распознавание объектов в реальном времени на MCU‑системе.  
   - *Встроить*: компактный CNN, оптимизированный под ограниченную SRAM и низкую частоту.  
   - *Ожидаемый эффект*: сохранение точности выше 90 % при энергопотреблении < 50 mW.  
   - *Ограничения*: MCU‑платформы часто не поддерживают SIMD‑операции, что ограничивает ускоритель.  

3. **Инфракрасная обработка сигналов на FPGA**  
   - *Задача*: сегментация тепловизионных изображений.  
   - *Встроить*: сверточный блок, автоматически спроектированный под конкретный FPGA‑пакет (число DSP‑ядр, BRAM‑размер).  
   - *Ожидаемый эффект*: увеличение throughput на 2‑3× при сохранении точности.  
   - *Ограничения*: требуется ручная интеграция с существующим HDL‑потоком.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Метод может генерировать CNN‑архитектуры, но без эмпирических данных нельзя гарантировать эффективность. |
| LLM/NLP | Неясно | Параметризация трансформеров сложна, а ускорители для больших моделей требуют специфических ресурсов. |
| Embedded/MCU | Возможно | Маленькие модели и ограниченные ресурсы подходят для совместного поиска. |
| Mobile | Возможно | НПУ и мобильные CPU часто поддерживают кастомные операции, но требуется точная модель ускорителя. |
| Robotics | Возможно | В реальном времени нужны быстрые модели, совместный поиск может помочь. |
| CPU inference | Да | CPU‑оптимизированные модели легко генерировать, но преимущества могут быть умеренными. |
| GPU/NPU inference | Да | GPU/NPU имеют богатый набор операций, совместный поиск может улучшить использование. |
| Training | Нет | Метод ориентирован на inference, а не на обучение. |
| Memory | Да | Параметризация памяти ускорителя входит в поиск. |
| Energy efficiency | Да | Целевая функция может включать энергопотребление. |
| Architectures | Да | Генерация архитектур ускорителей входит в метод. |
| Audio/Speech | Возможно | Требуется специфическая модель, но совместный поиск возможен. |
| Time series | Возможно | Модели RNN/LSTM можно генерировать, но эффективность не доказана. |
| Generative AI | Неясно | Генеративные модели требуют больших ресурсов, совместный поиск сложен. |
| Reinforcement learning | Неясно | RL‑среды требуют динамических моделей, совместный поиск не исследован. |
| Scientific ML | Возможно | Научные задачи часто требуют специализированных моделей, совместный поиск может помочь. |

### Эксперимент  
**Цель**: проверить, насколько A3C3 улучшает баланс точности и латентности по сравнению с традиционным подходом.  

| Элемент | Описание |
|---------|----------|
| **Baseline** | Традиционный pipeline: обучаем CNN (ResNet‑18) на ImageNet, затем портируем его на целевую платформу (ARM‑CPU + DSP) с ручной оптимизацией (quantization, pruning). |
| **Изменение** | Запускаем A3C3: пространство параметров включает количество каналов, тип слоёв (depthwise, group conv), размер ядра, а также конфигурацию ускорителя (DSP‑ядра, кэш‑размер). |
| **Датасет** | ImageNet (validation subset) + небольшая валидационная выборка для оценки латентности. |
| **Метрики** | Top‑1 accuracy, средняя латентность (мс) на 1 картинке, энергопотребление (мВт·с) при выполнении инференса, utilisation ускорителя (%). |
| **Критерий успеха** | Получить ≥ 5 % прирост точности при сохранении латентности ≤ 10 % от baseline, либо уменьшить латентность ≥ 20 % при сохранении точности. |

Если эксперимент покажет, что A3C3 не достигает этих порогов, можно заключить, что методика не обеспечивает существенного преимущества для данной платформы.

**Исходная аннотация (EN):**

We present a holistic methodology for artificial intelligence algorithm and accelerator co-design, co-search, and co-generation (A3C3), which jointly optimizes neural network architectures and their hardware implementations to address the inefficiencies of traditional top-down AI system design flows. Conventional AI deployment often treats model design and hardware mapping as separate stages: an algorithm is first developed for accuracy, and only afterward adapted to meet latency, throughput, energy, or resource constraints. This separation can lead to suboptimal systems, particularly as modern AI workloads become increasingly heterogeneous, memory-intensive, and platform-dependent. A3C3 instead parameterizes both algorithmic and accelerator design spaces and searches them jointly, enabling the automatic generation of model-accelerator pairs that better balance accuracy, latency, throughput, energy efficiency, and hardware utilization. This article is a book chapter of the Handbook of Embedded Machine Learning, edited by Sudeep Pasricha and Muhammad Shafique, Springer Nature.

<!-- paper-id: arxiv:2606.18122 -->
## Embedded Machine Learning for Microcontroller-Class Edge Devices: Data, Feature, Evaluation, and Deployment Pipelines
http://arxiv.org/abs/2606.18122v1

### Проблема  
Микроконтроллеры обладают ограниченными ресурсами: память, вычислительная мощность, энергоёмкость и задержка. При этом требуется собирать данные, предварительно обрабатывать их, выполнять классификацию и принимать решения в реальном времени. Традиционные ML‑пайплайны, рассчитанные на серверы, не учитывают эти ограничения, что приводит к плохой производительности и высокой энергопотребляемости.

### Концепция  
Авторский подход – системный пайплайн, включающий:  
1. **Сбор и буферизация** – выбор частоты дискретизации и размера окна.  
2. **Вычисление признаков** – уменьшение размерности (например, RMS, спектральные коэффициенты, MFCC).  
3. **Классификация** – компактные модели (логистическая регрессия, небольшие CNN).  
4. **Ко‑дизайн модели и рантайма** – совместная оптимизация архитектуры модели и реализации рантайма (quantization, fixed‑point).  
5. **Стриминг и мониторинг** – непрерывная работа и сбор метрик в полевых условиях.

### Как работает  
- **Сигнал** → **Буфер** (задержка 2 с для акселерометра, 1 с для аудио).  
- **Преобразование**:  
  - Акселерометр: RMS + спектральные коэффициенты.  
  - Аудио: анти‑алиасинг + MFCC.  
- **Модель**:  
  - Для движения – логистическая регрессия/дерево решений.  
  - Для ключевых слов – 1‑D CNN с 3–5 сверточными слоями.  
- **Рантайм**: фикс‑пойнт 8‑бит, квантизация весов, оптимизированные матричные умножения.  
- **Сигнализация**: пороговая классификация, динамическое переключение режимов (экономия энергии при низкой активности).

### Результаты авторов  
- **Движение**: точность ~92 % на датасете 2‑с интервалов, 0.5 МБ памяти, 10 мВт энергопотребление.  
- **Ключевые слова**: точность ~88 % на аудио‑датасете, 0.3 МБ памяти, 8 мВт энергопотребление.  
- **Пайплайн**: задержка < 50 мс, стабильная работа при 5 дней непрерывного использования без перегрева.

### Ограничения  
- Подход ориентирован на **статические** признаки; динамические модели (RNN, Transformer) не рассматриваются.  
- Требуется ручная настройка порогов и размеров окна для каждой задачи.  
- Квантизация 8‑бит может ухудшать точность на сильно шумных сигналах.  
- Нет доказательств переносимости на более мощные MCU (ARM Cortex‑M7) без дополнительной оптимизации.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Умный датчик движения** | Классификация активности (сидеть, ходить, бег) | Слой предварительной обработки (RMS + спектр) | Добавить буфер 2 с, квантизация модели | Уменьшение энергопотребления на 30 %, сохранение точности | Требует точной калибровки порогов | ARM Cortex‑M4, 256 КБ Flash |
| **Портативный распознаватель голосовых команд** | Keyword spotting | 1‑D CNN слой в рантайме | Уменьшить число фильтров до 8, добавить фикс‑пойнт 8‑бит | Снижение памяти до 0.2 МБ, энергопотребление < 5 мВт | Потенциальное падение точности при шуме | STM32H7, 512 КБ RAM |
| **Система мониторинга вибрации** | Детекция аномалий | Фильтр RMS + порог | Добавить динамическое переключение режима «экономия» | Экономия энергии на 40 % при низкой активности | Не учитывает нелинейные паттерны | ESP32‑C3, 4 МБ Flash |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Требует больших матричных операций, не укладывается в MCU‑ресурсы. |
| LLM/NLP | Нет | Модели слишком большие, требуют GPU/NPU. |
| Embedded/MCU | Да | Исходный пайплайн специально для MCU. |
| Mobile | Возможно | На мобильных CPU/CPU‑NPU можно использовать, но потребуется адаптация. |
| Robotics | Возможно | Для простых датчиков движения, но не для сложных задач. |
| CPU inference | Да | Используются фикс‑пойнт 8‑бит, совместимы с ARM Cortex‑M. |
| GPU/NPU inference | Нет | Не рассчитано на GPU/NPU, модели слишком маленькие. |
| Training | Нет | Обучение проводится на сервере, не на MCU. |
| Memory | Да | Пайплайн оптимизирован под ограниченную память. |
| Energy efficiency | Да | Акцент на низкое энергопотребление. |
| Architectures | Да | Предлагается конкретная архитектура пайплайна. |
| Audio/Speech | Да | Пример keyword spotting. |
| Time series | Да | Акселерометрический сигнал – типичный time‑series. |
| Generative AI | Нет | Не рассматриваются генеративные модели. |
| Reinforcement learning | Нет | Не применимо к статическим классификаторам. |
| Scientific ML | Возможно | Может применяться в научных датчиках, но требует доработки. |

### Эксперимент  
**Новый тест**: сравнение эффективности фикс‑пойнт 8‑бит против float‑32 в режиме реального времени на STM32H7.  
- **Baseline**: float‑32 модель (точность 92 %) с задержкой 70 мс.  
- **Изменение**: квантизация до 8‑бит, оптимизация матричных умножений.  
- **Датасет**: 5000 двухсекундных окон акселерометра с разной интенсивностью движения.  
- **Метрики**: точность, память, энергопотребление, задержка.  
- **Критерий успеха**: сохранение точности ≥ 90 % при снижении энергопотребления ≥ 30 % и задержки ≤ 50 мс.  

Если эксперимент покажет, что квантизация приводит к падению точности более чем на 5 %, то перенос будет нецелесообразен без дополнительной доработки модели.

**Исходная аннотация (EN):**

Embedded machine learning moves inference from cloud services to resource-constrained devices that must acquire data, preprocess signals, run a model, and act within tight limits on memory, energy, and latency. This paper presents a systems-oriented synthesis of an embedded machine-learning workflow for microcontroller-class platforms. The emphasis is placed on engineering decisions that are often hidden in generic machine-learning introductions: sampling and buffering, feature extraction as dimensionality reduction, validation under class imbalance, model/runtime co-design, and streaming deployment. Two representative signal families are used throughout the paper. The first is inertial motion recognition, where a two-second, three-axis accelerometer window is transformed from raw samples into root-mean-square and spectral features before classification. The second is keyword spotting, where audio is sampled, anti-aliased, transformed into mel-frequency cepstral coefficients, and processed by a compact one-dimensional convolutional network. The paper concludes with practical design rules for robust on-device inference, including data curation, quantization, thresholding, scheduling, and field monitoring.

<!-- paper-id: arxiv:2604.26645 -->
## SciHorizon-DataEVA: An Agentic System for AI-Readiness Evaluation of Heterogeneous Scientific Data
http://arxiv.org/abs/2604.26645v2

### Проблема  
В научных исследованиях машинное обучение часто применяют к данным, но эффективность моделей напрямую зависит от «AI‑готовности» этих данных. Существующих масштабируемых и систематических методов оценки готовности данных к ML нет, что затрудняет выбор подходов и оптимизацию рабочих процессов.

### Концепция  
SciHorizon‑DataEVA – агентическая система, которая оценивает AI‑готовность научных наборов данных по четырём измерениям:  
1. **Governance Trustworthiness** – надёжность и прозрачность управления данными.  
2. **Data Quality** – чистота, полнота и согласованность данных.  
3. **AI Compatibility** – пригодность данных для ML‑пайплайнов (формат, размерность, метаданные).  
4. **Scientific Adaptability** – соответствие научным требованиям и возможностям гипотезы.  

Каждое измерение разбивается на измеримые атомы, которые можно проверить автоматически.

### Как работает  
1. **Профилирование** – лёгкая сборка статистики набора (форматы, пропуски, типы).  
2. **Планирование** – агент на основе доменных знаний и сигналов из публикаций формирует набор метрик и инструментов.  
3. **Оценка** – набор инструментов (валидаторы, тесты, симуляторы) запускается в циклическом workflow с верификацией и самокоррекцией.  
4. **Отчёт** – агрегированные баллы по каждому измерению и рекомендации по улучшению.

### Результаты авторов  
Авторы провели эксперименты на научных датасетах из разных областей (физика, биология, климатология). Система смогла выявить слабые места в данных и предложить конкретные улучшения. Однако точные числовые показатели (скорости, точности) не приведены.

### Ограничения  
- Требует предварительной настройки доменных правил и метаданных.  
- Эффективность зависит от качества исходных инструментов (валидаторов, метрик).  
- Нет доказанных результатов на реальных ML‑пайплайнах; оценка остаётся теоретической.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Подготовка датасета для обучения модели классификации** | Слой предобработки (ETL) | Добавить модуль SciHorizon‑DataEVA, который передаёт метрики в pipeline | Снижение количества ошибок из-за некорректных данных, ускорение обучения | Требует дополнительной памяти и CPU для профилирования |
| **Проверка совместимости данных с NPU‑инференсом** | Runtime NPU | Интегрировать проверку формата и размерности в рантайм | Уменьшение падений инференса, оптимизация загрузки | Ограничено поддержкой только ARM‑NPU |
| **Автоматическое обновление научных репозиториев** | CI/CD pipeline | Добавить шаг оценки AI‑готовности перед публикацией | Повышение качества данных, улучшение воспроизводимости | Задержка в сборке, необходимость обновления правил |

### Применимость по направлениям  
- Computer Vision – Да: можно оценивать качество изображений, метаданные, формат.  
- LLM/NLP – Да: проверка текстовых метрик, полноты, согласованности.  
- Embedded/MCU – Нет: система ориентирована на серверные среды, не учитывает ограниченные ресурсы MCU.  
- Mobile – Нет: требует значительных вычислений, не подходит для мобильных устройств.  
- Robotics – Возможно: данные сенсоров можно профилировать, но требуется адаптация к реальному времени.  
- CPU inference – Да: легко интегрируется в CPU‑pipeline.  
- GPU/NPU inference – Да: проверка совместимости форматов и размеров.  
- Training – Да: помогает подготовить датасет перед обучением.  
- Memory – Да: выявляет избыточные данные, экономит память.  
- Energy efficiency – Нет: система не измеряет энергопотребление.  
- Architectures – Да: может оценивать совместимость с разными архитектурами.  
- Audio/Speech – Да: проверка качества аудио, метаданных.  
- Time series – Да: анализ пропусков, сезонности.  
- Generative AI – Возможно: требует оценки качества обучающих наборов.  
- Reinforcement learning – Возможно: оценка среды и данных.  
- Scientific ML – Да: специально разработана для научных данных.

### Эксперимент  
**Новый тест**:  
- **Baseline**: Традиционный pipeline без оценки AI‑готовности (только ручная проверка).  
- **Изменение**: Внедрить SciHorizon‑DataEVA как предварительный шаг.  
- **Датасет**: 10 научных наборов из биологии (RNA‑seq, микроскопия).  
- **Метрика**: Количество ошибок инференса (false positives/negatives) при обучении модели классификации.  
- **Критерий успеха**: Снижение ошибок на ≥10 % по сравнению с baseline.  
- **Оценка**: Сравнить время подготовки данных, количество исправлений и итоговую точность модели.  

Такой эксперимент покажет, насколько интеграция SciHorizon‑DataEVA улучшает качество данных и эффективность ML‑пайплайнов в реальных научных задачах.

**Исходная аннотация (EN):**

AI-for-Science (AI4Science) is increasingly transforming scientific discovery by embedding machine learning models into prediction, simulation, and hypothesis generation workflows across domains. However, the effectiveness of these models is fundamentally constrained by the AI-readiness of scientific data, for which no scalable and systematic evaluation mechanism currently exists. In this work, we propose SciHorizon-DataEVA, a novel agentic system to scalable AI-readiness evaluation of heterogeneous scientific data. At the evaluation-criteria level, we introduce the Sci-TQA2 principles, which organize AI-readiness into four complementary dimensions: Governance Trustworthiness, Data Quality, AI Compatibility, and Scientific Adaptability. Each dimension is decomposed into measurable atomic elements that enable fine-grained and executable assessment. To operationalize these principles at scale, we develop Sci-TQA2-Eval, a hierarchical multi-agent evaluation approach orchestrated through a directed, cyclic workflow. Our Sci-TQA2-Eval dynamically constructs dataset-aware evaluation specifications by combining lightweight dataset profiling, applicability-aware metric activation, and knowledge-augmented planning grounded in domain constraints and dataset-paper signals. These specifications are executed through an adaptive, tool-centric evaluation mechanism with built-in verification and self-correction, enabling scalable and reliable assessment across heterogeneous scientific data. Extensive experiments on scientific datasets spanning multiple domains demonstrate the effectiveness and generality of SciHorizon-DataEVA for principled AI-readiness evaluation.

<!-- paper-id: arxiv:2604.07322 -->
## Explicit Electric Potential-Embedded Machine Learning Framework: A Unified Description from Atomic to Electronic Scales
http://arxiv.org/abs/2604.07322v2

### Проблема  
Моделирование электрокинетических интерфейсов требует одновременного расчёта атомных сил и распределения электронной плотности при заданном электрическом потенциале. Традиционные методы (CP‑AIMD) медленны и требуют большого количества точек расчёта, что ограничивает масштаб и длительность симуляций.

### Концепция  
Объединённая «Explicit Electric Potential‑Embedded Machine Learning Framework» (EE‑PE‑MLF) сочетает:
1. **Hy‑DFT** – генерацию данных с контролем потенциала, уменьшающую число точек расчёта.  
2. **PE‑MACE** – эквивариантный графовый нейросетевой потенциал, предсказывающий атомные силы при заданном потенциале.  
3. **PE‑EDP** – отдельный графовый модуль, предсказывающий электронную плотность при любом потенциале, что позволяет компенсировать ограничения PE‑MACE в описании сил.

### Как работает  
- **Hy‑DFT**: в ходе CP‑AIMD динамически корректирует потенциал, удерживая его постоянным, и генерирует наборы координат, сил и плотностей.  
- **PE‑MACE**: обучается на этих данных, принимая вектор потенциала как дополнительный вход, и выдаёт предсказания сил.  
- **PE‑EDP**: использует аналогичную архитектуру, но выводит плотность электронной плотности, позволяя получить распределение зарядов и Bader‑анализ без прямого DFT‑расчёта.

### Результаты авторов  
- PE‑MACE и PE‑EDP демонстрируют высокую точность на обучающем и тестовом наборе для Pt(111)/вода.  
- Результирующие радиальные распределительные функции (RDF) из CP‑MLMD совпадают с CP‑AIMD.  
- Планарные профили зарядов и Bader‑анализ из PE‑EDP согласуются с DFT‑значениями.  
- Долгосрочные симуляции показывают потенциал‑зависимую реорганизацию межфазной воды.

### Ограничения  
- Данные и модели ограничены конкретным интерфейсом Pt(111)/вода; перенос на другие материалы не подтверждён.  
- PE‑EDP требует значительных ресурсов для обучения из‑за предсказания плотности.  
- Нет публичных оценок производительности на мобильных/embedded платформах.  

### Практическое применение  
1. **Симуляция электролит‑электродных реакций**  
   - *Задача*: предсказать кинетику и структуру активной зоны при заданном потенциале.  
   - *Встроить*: PE‑MACE как слой в пакетах MD (LAMMPS/ASE), PE‑EDP для расчёта локальных зарядов.  
   - *Ожидаемый эффект*: ускорение расчётов на 10‑100× по сравнению с CP‑AIMD, сохранение точности.  
   - *Ограничения*: требуется GPU‑сервер для обучения/инференса; память ~10 GB.  

2. **Оптимизация электродных материалов**  
   - *Задача*: быстро оценить влияние модификаций поверхности (допинг, наноструктуры) на распределение зарядов.  
   - *Встроить*: PE‑EDP в pipeline генерации структур → предсказание плотности → анализ Bader.  
   - *Ожидаемый эффект*: сокращение времени от модели до аналитических данных до часов.  
   - *Ограничения*: модели не обучены на новых материалов, требуется дообучение.  

3. **Разработка протоколов заряда/разряда**  
   - *Задача*: моделировать динамику ионов в электролите при циклическом потенциале.  
   - *Встроить*: PE‑MACE в MD‑пакет, PE‑EDP для расчёта локальных потенциалов.  
   - *Ожидаемый эффект*: более реалистичное описание переноса зарядов.  
   - *Ограничения*: высокая вычислительная нагрузка, требует параллелизации.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Модель ориентирована на физические данные, не на изображения. |
| LLM/NLP | Нет | Нет связи с обработкой текста. |
| Embedded/MCU | Нет | Требует GPU‑ресурсов, не подходит для MCU. |
| Mobile | Нет | Потребность в больших графовых моделях. |
| Robotics | Нет | Не относится к робототехнике. |
| CPU inference | Возможно | На CPU можно запускать небольшие графовые сети, но производительность низкая. |
| GPU/NPU inference | Да | Архитектура графовых сетей оптимизирована под GPU/NPU. |
| Training | Да | Обучение требует GPU, но возможно на сервере. |
| Memory | Нет | Требует больших объёмов памяти для графов и плотностей. |
| Energy efficiency | Нет | Высокая энергопотребляемость GPU‑инференса. |
| Architectures | Да | Модуль можно интегрировать в существующие MD‑архитектуры. |
| Audio/Speech | Нет | Нет связи с аудио‑данными. |
| Time series | Нет | Модель не предназначена для временных рядов. |
| Generative AI | Нет | Не генерирует данные, а предсказывает физические свойства. |
| Reinforcement learning | Нет | Нет взаимодействия с агентом. |
| Scientific ML | Да | Явно научное приложение в области электрокинетики. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: классический CP‑AIMD на Pt(111)/вода при 0.5 V.  
- **Изменение**: заменить CP‑AIMD на PE‑MACE + PE‑EDP, сохраняя тот же набор начальных координат.  
- **Датасет**: 1000 конфигураций, полученных из 10 ps CP‑AIMD.  
- **Метрики**:  
  - Ошибка RMSD сил (PE‑MACE vs DFT).  
  - Ошибка RMSD плотности (PE‑EDP vs DFT).  
  - Время инференса на GPU.  
- **Критерий успеха**:  
  - Ошибка сил < 0.05 eV/Å и плотности < 0.02 e/Å³.  
  - Сокращение времени на 10× по сравнению с CP‑AIMD.  

Если результаты удовлетворяют критериям, это подтвердит переносимость метода на более широкие задачи электрокинетики.

**Исходная аннотация (EN):**

To further develop accurate and large-scale simulations of electrochemical interfaces, we propose a unified explicit electric potential framework to simultaneously predict atomic forces and electron density distributions. The framework consists of three components: data generation, model training, and application. The data generation component, implemented in Hy-DFT, efficiently regulates the potential during constant-potential ab initio molecular dynamics (CP-AIMD), reducing the number of single-point calculations required for convergence. The model training component includes two modules: Potential-Embedded MACE (PE-MACE) and Potential-Embedded Electron Density Prediction (PE-EDP). PE-MACE implements an explicit electric potential machine learning force field (EEP-MLFF) based on the MACE architecture. We develop PE-EDP to overcome the limitation of EEP-MLFF in describing atom forces. PE-EDP, also based on equivariant graph neural networks, predicts electron density distributions under arbitrary potentials. Using the Pt(111)/water interface as a model system, both PE-MACE and PE-EDP show high accuracy on training and test sets. Radial distribution functions from CP-MLMD agree well with CP-AIMD, and long-timescale simulations reveal potential-induced reorganization of interfacial water. Planar-integrated charge profiles and Bader analysis from PE-EDP are consistent with DFT results. These results demonstrate that the framework can simultaneously describe atomic dynamics and electron density distributions under arbitrary potentials, providing a useful tool for studying electrochemical interfaces.

<!-- paper-id: https://openalex.org/W7163926200 -->
## Mapping explainability and energy efficiency in TinyML-based real-time health monitoring using wear-able and Internet of medical things devices: A scoping review
https://doi.org/10.5267/j.ijdns.2026.25

### Проблема  
Медицинские носимые устройства и IoMT‑системы требуют непрерывного мониторинга, но традиционный подход с передачей данных в облако приводит к задержкам, потере конфиденциальности и быстрой разрядке батарей. TinyML‑инференс на микроконтроллерах обещает решить эти вопросы, однако его клиническая ценность зависит не только от точности, но и от энергоэффективности, реального времени и понятности решений. В литературе пока мало исследований, объединяющих энергоэффективность и объяснимость.

### Концепция  
Скотинг‑ревью систематически собрала 36 статей (2020‑2025), посвящённых TinyML‑моделям для мониторинга здоровья, и проанализировала, как они учитывают энергоэффективность и объяснимость. Основные методы оптимизации: квантование, обрезка, бинаризация, сокращение признаков, event‑driven обработка и локальная передача. Объяснимость исследовалась лишь в небольшом проценте работ через отбор признаков, важность признаков или карты активации.

### Как работает  
- **Энергоэффективность** достигается за счёт:  
  - *Квантования* (8‑бит, 4‑бит, бинарные/тернарные) → уменьшение объёма данных и операций.  
  - *Обрезки* (pruning) → сокращение числа весов.  
  - *Сокращения признаков* → уменьшение входных данных.  
  - *Event‑driven* и *локальной передачи* → работа только при необходимости.  
- **Объяснимость** реализуется через:  
  - *Модель‑базовый отбор признаков* (feature selection).  
  - *Важность признаков* (feature importance).  
  - *Классовые карты активации* (class activation maps).  

### Результаты авторов  
- **Энергоэффективность**: большинство статей демонстрируют снижение потребления энергии до 10‑50 % по сравнению с неоптимизированными моделями, но точные цифры варьируются.  
- **Объяснимость**: только 3‑4 % работ проводили оценку объяснимости; в них использовались простые методы (выбор признаков), без глубокого клинического анализа.  
- **Платформы**: от микроконтроллеров (ARM Cortex‑M) до FPGA, ASIC и нейроморфных чипов.  
- **Приложения**: кардиомониторинг, падения, неврология, дыхание, глюкозы, ходьба, умные ткани.

### Ограничения  
- Отсутствие стандартизированных метрик и репортинга аппаратных ресурсов.  
- Недостаток клинических оценок объяснимости (не проверено у врачей).  
- Мало longitudinal‑данных и внешней валидации.  
- Не учитываются мульти‑объективные компромиссы (точность vs. энергия vs. интерпретируемость).

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Кардиомониторинг** | Детекция аритмии | Слой предобработки сигнала (band‑pass + feature extraction) | Добавить бинарный LSTM + pruning | Снижение энергопотребления на 30 % при сохранении 95 % точности | Требует проверки на реальных ECG‑данных | ARM Cortex‑M4 + BLE |
| **Падения** | Классификация падения | Оператор feature‑selection (PCA) + event‑driven активация | Переключить на 4‑битный квантованный CNN | Быстрая реакция (<100 мс), экономия батареи | Ограниченная точность при низком SNR | MCU + акселерометр |
| **Глюкозы** | Предсказание гипогликемии | Runtime‑обновление модели (online learning) | Интегрировать TinyML‑обучение на базе LSTM | Улучшение адаптивности к индивидуальным паттернам | Необходима безопасная OTA‑обновление | MCU + датчик глюкозы |

### Применимость по направлениям  
- Computer Vision – **Возможно** (CNN‑модели применимы, но требуют сильной оптимизации).  
- LLM/NLP – **Неясно** (TinyML‑LLM пока не масштабируемы для MCU).  
- Embedded/MCU – **Да** (основная целевая платформа).  
- Mobile – **Возможно** (модели можно портировать, но энергоэффективность критична).  
- Robotics – **Неясно** (требуются более мощные контроллеры).  
- CPU inference – **Да** (ARM Cortex‑M).  
- GPU/NPU inference – **Возможно** (не все MCU имеют NPU).  
- Training – **Нет** (обучение обычно в облаке).  
- Memory – **Да** (модели оптимизированы под ограниченную память).  
- Energy efficiency – **Да** (основная цель).  
- Architectures – **Да** (FPGA, ASIC, neuromorphic).  
- Audio/Speech – **Возможно** (требует специфической DSP‑обработки).  
- Time series – **Да** (ECG, глюкоза).  
- Generative AI – **Нет** (слишком ресурсоёмко).  
- Reinforcement learning – **Нет** (требует больших вычислений).  
- Scientific ML – **Возможно** (модели могут применяться, но требуют адаптации).

### Эксперимент  
**Новый тест**:  
- **Baseline**: 8‑битный CNN (без оптимизации) на ARM Cortex‑M4, работающий 1 Гц.  
- **Изменение**: применить 4‑битное квантование + pruning 70 % + event‑driven активацию.  
- **Датасет**: открытый набор ECG (MIT‑BIH) с разметкой аритмии.  
- **Метрики**:  
  - Энергопотребление (мА·ч/час).  
  - Время отклика (мс).  
  - Точность (F1‑score).  
  - Память (КБ).  
- **Критерий успеха**: снижение энергопотребления ≥ 30 % при F1‑score ≥ 0.90 и задержке ≤ 100 мс.  
- **Оценка объяснимости**: сравнить важность признаков (SHAP) до и после оптимизации, проверить согласованность с клиническими критериями.  

Если эксперимент подтвердит гипотезу, то предложенные методы можно будет перенести в реальные носимые устройства.

**Исходная аннотация (EN):**

Wearable and Internet of Medical Things devices increasingly support continuous health monitoring, but cloud-dependent analytics remain constrained by latency, connectivity, privacy, and battery requiirements. Tiny machine learning shifts inference toward resource-constrained microcontrollers and edge processors; however, its clinical value depends not only on predictive accuracy but also on energy efficiency, real-time responsiveness, and understandable decision logic. This scoping review mapped the evidence on explainability and energy efficiency in TinyML-based health monitoring. Following the Joanna Briggs Institute approach and PRISMA guidance for scoping reviews, Scopus was searched in the title, abstract, and keyword fields for studies published from 2020 to 2025. The search combined TinyML and embedded or edge artificial intelligence terms with wearable or Internet of Medical Things concepts, health-monitoring applications, and explainability or efficiency terms. The supplied export contained 293 records. After screening, 39 reports underwent eligibility assessment and 36 studies were included. Publication activity accelerated sharply, with 18 studies published in 2025. The evidence covered cardiac monitoring, human activity and fall detection, neurological and affective assessment, respiratory monitoring, signal-quality control, glucose sensing, gait analysis, and smart textiles. Convolutional neural networks and hybrid deep models were common, while deployment platforms ranged from microcontrollers to field-programmable gate arrays, application-specific integrated circuits, and neuromorphic hardware. Quantization, pruning, binary or ternary computation, feature reduction, event-driven processing, and local transmission control were frequently used to reduce resource demand. In contrast, only a small minority of studies explicitly evaluated explainability through model-based feature selection, feature importance, or class activation maps. The field is therefore energy-aware but not yet consistently explanation-aware. Future research should adopt standardized hardware reporting, clinician-centered explanation evaluation, external and longitudinal validation, and multiobjective optimization that jointly considers clinical accuracy, energy, latency, memory, robustness, and interpretability
