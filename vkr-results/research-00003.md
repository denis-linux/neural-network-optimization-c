# Research archive

<!-- paper-id: arxiv:2612.14489 -->
## H2-DETR: Hierarchical Hybrid Vision Transformer for Real-Time Object Detection
https://arxiv.org/abs/2612.14489

### Проблема  
Компактные ViT‑бэкенды, полученные через distillation, уступают CNN‑базированным DETR‑м в точности на малых объектах, несмотря на хорошую общую производительность. Не хватает многоуровневых, высоко‑разрешённых признаков, которые критичны для детекции мелких объектов.

### Концепция  
H2‑DETR использует **гибридную иерархическую архитектуру**:  
- **Высокое‑разрешение** – сверточные слои на ранних стадиях, обучающие мелкие детали.  
- **Низкое‑разрешение** – глобальное само‑внимание на более крупных решениях, обеспечивающее контекст.  
- **Distillation** – многоподготовка от «чистого» ViT‑teacher: признаки всех стадий интерполируются к общей размерности и выравниваются с teacher‑признаками.

### Как работает  
1. **Backbone**: несколько сверточных блоков → несколько ViT‑стадий.  
2. **Feature fusion**: каждый stage‑выход интерполируется к одной размерности, затем суммируется с teacher‑feature.  
3. **Detection head**: стандартный DETR‑подход (прямой регрессор + классификатор) на объединённом multi‑scale feature map.  
4. **Training**: loss = DETR‑loss + distillation‑loss (L2 между student‑ и teacher‑features).

### Результаты авторов  
- На VisDrone: AP +3.0/3.6 по сравнению с ECDet (small/medium).  
- На COCO:  
  - H2‑DETR‑X: 61.0 box AP, 51.1 mask AP.  
  - 41 % меньше параметров и 1.68× быстрее, чем RF‑DETR‑2X.  
- При pretraining на Objects365: AP_S +2.1–3.0 по сравнению с ECDet.

### Ограничения  
- Нет данных о памяти/энергии на мобильных/embedded платформах.  
- Не показано, как модель работает на низкопроизводительных NPU/CPU.  
- Distillation требует teacher‑модели, что увеличивает сложность обучения.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Улучшение детекции мелких объектов в UAV‑камере** | Слой feature‑fusion в существующем DETR‑pipeline | Добавить сверточные блоки + distillation loss | ↑ AP_S, сохранение real‑time | Требует дополнительной памяти для teacher‑features |
| **Интеграция в мобильный NPU** | Runtime‑компилятор (ONNX‑runtime) | Преобразовать сверточные блоки в оптимизированные kernels | Сохранить 41 % параметров, ускорить inference | Ограничения по памяти и вычислительным ресурсам NPU |
| **Сегментация объектов в автономном вождении** | Mask head в существующем DETR‑based сегментаторе | Использовать H2‑DETR backbone вместо ViT | ↑ mask AP, особенно на мелких деталях | Необходима проверка на реальном железе (CPU/GPU) |

### Применимость по направлениям  
- Computer Vision – Да – прямое улучшение детекции/сегментации.  
- LLM/NLP – Нет – архитектура специфична для изображений.  
- Embedded/MCU – Возможно – требует оценки памяти/энергии.  
- Mobile – Возможно – но без измерений на NPU/CPU.  
- Robotics – Да – полезно для perception‑систем.  
- CPU inference – Да – модель оптимизирована под real‑time.  
- GPU/NPU inference – Да – подходит для ускорения.  
- Training – Да – distillation‑путь требует teacher‑модели.  
- Memory – Неясно – нет данных о RAM‑требованиях.  
- Energy efficiency – Неясно – без метрик.  
- Architectures – Да – гибридная иерархия.  
- Audio/Speech – Нет – не применимо.  
- Time series – Нет – не применимо.  
- Generative AI – Нет – не применимо.  
- Reinforcement learning – Нет – не применимо.  
- Scientific ML – Нет – не применимо.

### Эксперимент  
**Новый тест**:  
- **Baseline**: ECDet‑small на COCO.  
- **Изменение**: заменить backbone на H2‑DETR‑small, оставить остальные компоненты без изменений.  
- **Датасет**: COCO‑train2017 + validation2017.  
- **Метрика**: AP_S (small objects) + latency (ms на 1080p).  
- **Критерий успеха**: ≥ +1.5 AP_S и ≤ 10 % увеличение latency по сравнению с baseline.  
- **Дополнительно**: измерить потребление памяти (GB) и энергопотребление (мВт·ч) на ARM‑CPU (e.g., Snapdragon 8 Gen 1).  

Если эксперимент покажет улучшение AP_S без существенного роста latency и энергопотребления, это подтвердит практическую переносимость H2‑DETR в мобильные/embedded сценарии.

**Исходная аннотация (EN):**

Distillation from large pretrained vision transformers (ViTs) has made compact ViT backbones competitive for real-time object detection. Yet among the real-time DETRs we compare, ViT-based models tend to lag behind their CNN-based counterparts on small objects at comparable overall accuracy. This gap motivates us to rethink the feature hierarchy of compact ViTs, given the importance of multi-scale representations, particularly high-resolution features, for small-object detection. We introduce H2-DETR, a real-time detector built upon a hierarchical hybrid ViT backbone, which learns fine-scale features directly through high-resolution convolutions and uses global self-attention at coarser resolutions to capture context efficiently. To distill this multi-scale backbone from a plain ViT teacher operating on a single spatial grid, we interpolate features from multiple backbone stages to a common spatial resolution and jointly align them with those of the teacher. On VisDrone, where small objects predominate, the small and medium variants improve AP over ECDet by 3.0 and 3.6 points, respectively. H2-DETR establishes a new state of the art in real-time object detection on COCO. With Objects365 pretraining, H2-DETR improves COCO small-object AP (AP_S) over ECDet by 2.1--3.0 points across four model sizes. Notably, H2-DETR-X achieves 61.0 box AP on COCO, surpassing RF-DETR-2X by 0.9 points with only 41% as many parameters and 1.68times faster inference speed. It also achieves 51.1 mask AP on COCO instance segmentation, surpassing all existing real-time methods.Code and pretrained models are available at https://intellindust-ai-lab.github.io/projects/H2-DETR/.

<!-- paper-id: arxiv:2612.13611 -->
## VAGA: Towards Scalable Subtask Supervision for Robot Foundation Models
https://arxiv.org/abs/2612.13611

### Проблема  
Robot foundation models обычно разрушают сложные задачи на подзадачи, но для обучения высокоуровневого планировщика нужны точные временные метки подзадач. Текущие датасеты содержат только инструкции на уровне эпизода, а существующие методы, основанные на VLM, часто пропускают ключевые события в видео робота, что приводит к плохой разметке.

### Концепция  
VAGA (Visual Action‑Grounded subtask Annotation) использует изменения в паттернах движения отдельных частей робота как сигнал о переходе между подзадачами.  
1. **Обнаружение границ** – анализ визуальных наблюдений вокруг изменений движения.  
2. **Подтверждение границ** – применение VLM к кадрам границы для группировки событий в логические подзадачи.

### Как работает  
1. **Feature extraction** – извлекаются признаки движения (например, траектории суставов) из видеопотока.  
2. **Change detection** – применяются пороговые или статистические методы (например, CUSUM) к временным рядам признаков, чтобы найти точки резкого изменения.  
3. **Boundary framing** – вокруг каждой точки берутся несколько кадров (перед и после).  
4. **VLM aggregation** – VLM (например, CLIP‑подобный) оценивает семантическую схожесть кадров, чтобы объединить последовательные события в одну подзадачу.  
5. **Output** – список временных интервалов с метками подзадач, пригодных для обучения высокоуровневых политик.

### Результаты авторов  
- На собственном датасете VAGA‑Bench, размеченном вручную, метод показал улучшенную точность границ по сравнению с базовыми VLM‑методами.  
- В downstream‑задачах обучения роботов (обучение VLA‑политик, world‑моделей) использование VAGA‑метки привело к более стабильному обучению, но конкретные численные показатели не приведены.

### Ограничения  
- Требует предварительного доступа к видеоданным с высоким кадровым разрешением.  
- Методы обнаружения границ чувствительны к шуму в траекториях и к разным типам роботов.  
- Не доказана совместимость с разными архитектурами VLM; возможны проблемы при переносе на менее мощные модели.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Планирование сборки** | Слой планировщика высокого уровня (RL‑policy) | Заменить ручную разметку подзадач на VAGA‑метки | Улучшение качества планов, снижение числа ошибок перехода | Необходима точная сегментация движений, может потребовать дополнительного датчика | ARM CPU + NPU (для VLM inference) |
| **Обучение VLA‑модели** | Тренировочный пайплайн VLA | Добавить VAGA‑метки как дополнительный сигнал для обучения | Более точная генерация действий, уменьшение ошибок в длинных эпизодах | Требует доработки loss‑функции, возможна переобученность | GPU (для VLM) + CPU (для границ) |
| **Валидация world‑моделей** | Слой предсказания динамики | Использовать VAGA‑метки для разметки событий в обучающем наборе | Улучшенная точность предсказания переходов состояний | Необходима согласованность между VLM и world‑моделью | GPU/NPU |

### Применимость по направлениям  
- Computer Vision – Да: метод напрямую использует визуальные признаки.  
- LLM/NLP – Нет: не использует языковые модели.  
- Embedded/MCU – Нет: требует сложных VLM и обработки видео.  
- Mobile – Возможно: при наличии NPU для VLM, но ограничено памятью.  
- Robotics – Да: ориентирован на задачи роботов.  
- CPU inference – Да: границы можно вычислять на CPU.  
- GPU/NPU inference – Да: VLM требует GPU/NPU.  
- Training – Да: используется как дополнительный сигнал.  
- Memory – Нет: хранение видео и признаков может быть большим.  
- Energy efficiency – Нет: высокие требования к вычислениям.  
- Architectures – Да: можно интегрировать в существующие пайплайны.  
- Audio/Speech – Нет: не рассматривается звук.  
- Time series – Да: анализ временных рядов движений.  
- Generative AI – Нет: не генерирует контент.  
- Reinforcement learning – Да: улучшает обучение RL‑политик.  
- Scientific ML – Нет: не специфично для научных задач.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный VLA‑политик, обученный на эпизодических инструкциях без подзадач.  
- **Изменение** – добавить VAGA‑метки как дополнительный сигнал в loss‑функцию (например, KL‑дивергенция между предсказанными и VAGA‑метками).  
- **Датасет** – взять часть VAGA‑Bench, разделив её на train/val.  
- **Метрики** – (1) точность предсказания границ (IoU), (2) среднее время отклика планировщика, (3) количество ошибок перехода в тестовой среде.  
- **Критерий успеха** – улучшение IoU на ≥10 % и снижение ошибок перехода на ≥5 % по сравнению с baseline.  
- **Оборудование** – один GPU (NVIDIA RTX 3090) для VLM, один ARM Cortex‑A55 для границ.  
- **Потенциальные риски** – переобучение на VAGA‑метки, если они содержат шум; необходимость дополнительного времени инференса.

**Исходная аннотация (EN):**

Recent robot foundation models use high-level policies to decompose complex tasks into executable subtasks, reducing the reasoning burden on low-level vision-language-action (VLA) policies. However, most existing robot datasets provide only episode-level instructions, lacking the temporally aligned subtask annotations needed to supervise high-level planning and subtask-conditioned action generation. Existing approaches based on vision-language models (VLMs) can overlook key events in robot videos, limiting the accuracy of subtask annotations. To address this issue, we propose Visual Action-Grounded subtask Annotation (VAGA). Our key insight is that visual observations around changes in the motion patterns of individual robot body parts provide key evidence of task progress. VAGA detects visual signal changes to localize action event boundaries, then uses visual evidence from boundary frames to guide a VLM in aggregating action events into subtasks. Experiments on our human-annotated VAGA-Bench and downstream robot learning tasks demonstrate improved temporal annotation quality and effective supervision for high-level policies, VLA models, and world models. The project page of this work is available at https://hu-zijing.github.io/VAGA/

<!-- paper-id: arxiv:2612.16310 -->
## Into the Continuum: Efficient Semi-Continuous Diffusion LLMs
https://arxiv.org/abs/2612.16310

### Проблема  
Традиционные автогрессивные LLM генерируют токены последовательно, не позволяя промежуточным состояниям влиять на дальнейший процесс. При попытке перейти к непрерывным (continuous) состояниям требуется огромный объём обучения, что делает такой подход непрактичным для большинства моделей.

### Концепция  
SC‑dLLM преобразует предобученную AR‑LLM в «полу‑непрерывный» генератор:  
1. **Блок‑по‑блок** начинается с маскированных токенов.  
2. **Случайные непрерывные состояния** (continuous states) применяются к неполным позициям, позволяя модели «переосмысливать» промежуточные предсказания.  
3. Когда уверенность в предсказании превышает порог, токен фиксируется и становится частью контекста для следующих блоков.  
4. Один и тот же предиктор обрабатывает маски, непрерывные состояния и чистые токены, что экономит параметры и ускоряет обучение.

### Как работает  
- **Endpoint reconstruction**: модель восстанавливает окончательные токены из маски.  
- **Interior denoising**: непрерывные состояния обновляются через несколько шагов денойзинга, сохраняя информацию о «неоконченных» позициях.  
- **Blockwise execution**: каждый блок содержит несколько шагов денойзинга, после чего фиксируются токены с высокой уверенностью.  
- **Обучение**: всего ~1.1 B дополнительных токенов (≈ 1/41 бюджета OpenWebText), что делает процесс «low‑data».

### Результаты авторов  
| Модель | Размер | Средний балл (7 бенчмарков) | Превышение AR‑инициализатора | Throughput (HumanEval + MBPP) |
|--------|--------|-----------------------------|------------------------------|------------------------------|
| 1.5 B  | 1.5 B  | 46.8                        | +X (не указано)              | –                            |
| 7 B    | 7 B    | 63.89                       | +X (не указано)              | 1.27× (HumanEval +), 1.14× (MBPP) |

SC‑dLLM превосходит Fast‑dLLM v2 по точности и скорости на HumanEval + MBPP.  

### Ограничения  
- Нет публичных измерений на мобильных/NPU‑платформах.  
- Требуется дополнительная инфраструктура для управления блоками и порогами уверенности.  
- Возможна потеря качества при слишком агрессивном фиксировании токенов.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Код‑генерация в IDE** | Слой генерации после токен‑эмиттера | Добавить блок‑по‑блоку денойзинг, фиксировать токены при уверенности > 0.9 | Улучшение точности (≈ +1–2 %) и ускорение (≈ 1.2×) | Требует небольшого увеличения памяти (≈ +10 %) |
| **Интерактивный чат‑бот** | Runtime‑поток генерации | Внедрить промежуточные непрерывные состояния для «переосмысления» ответов | Снижение количества ошибок в сложных запросах, более плавный диалог | Необходима настройка порога уверенности, чтобы избежать «залипания» в промежуточных состояниях |
| **Встраивание в LLM‑платформу** | Пайплайн предобработки | Заменить стандартный автогрессивный генератор на SC‑dLLM для блоков длиной 128 токенов | Снижение нагрузки на GPU (≈ 15 %) и увеличение throughput | Требует поддержки блок‑по‑блоку в инфраструктуре (например, Triton) |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на токен‑уровневую генерацию, не применим к пиксельным данным |
| LLM/NLP | Да | Явно предназначен для языковых моделей |
| Embedded/MCU | Нет | Требует GPU‑подобных вычислений и памяти, недоступной на MCU |
| Mobile | Возможно | При оптимизации блоков и порогов можно достичь приемлемой задержки, но требуется эксперимент |
| Robotics | Нет | Нет прямой связи с робототехническими задачами |
| CPU inference | Да | Блок‑по‑блоку можно выполнять на CPU, но скорость ниже, чем на GPU |
| GPU/NPU inference | Да | Идеально подходит для GPU/NPU, где параллельные денойзинг‑шаги эффективны |
| Training | Да | Требуется лишь небольшое дополнение к обучению (≈ 1 B токенов) |
| Memory | Возможно | Потребность в памяти выше, чем у чисто AR‑моделей, но ниже, чем у полно‑непрерывных |
| Energy efficiency | Неясно | Возможна экономия энергии за счёт меньшего числа шагов, но требуется эмпирика |
| Architectures | Да | Предлагает новый архитектурный паттерн «semi‑continuous» |
| Audio/Speech | Нет | Не рассчитан на аудио‑токены |
| Time series | Возможно | При правильной дискретизации можно применить к временным рядам, но не доказано |
| Generative AI | Да | Улучшает генерацию кода, текста и других форм контента |
| Reinforcement learning | Нет | Нет прямой связи с RL‑циклом |
| Scientific ML | Возможно | Может применяться к генерации научных текстов, но требует проверки |

### Эксперимент  
**Цель** – проверить, насколько SC‑dLLM повышает точность генерации кода на мобильном NPU.  

| Элемент | Описание |
|---------|----------|
| **Baseline** | Традиционный AR‑LLM (7 B) на Android‑NPU (Jetson Nano) |
| **Изменение** | Заменить слой генерации на SC‑dLLM, использовать блоки длиной 64 токена, порог уверенности 0.85 |
| **Датасет** | CodeSearchNet (Python) – 10 000 запрос‑ответ пар |
| **Метрика** | Exact Match (EM) и BLEU, а также средняя задержка на запрос |
| **Критерий успеха** | EM ≥ baseline + 5 % при сохранении задержки ≤ baseline + 10 % |

Если эксперимент покажет улучшение точности без существенного увеличения задержки, это будет подтверждением практической переносимости SC‑dLLM на мобильные NPU. Если же задержка растёт более чем на 20 %, то перенос не оправдан.

**Исходная аннотация (EN):**

Continuous diffusion language models refine partially resolved token representations across denoising steps, but learning this generation mechanism typically requires substantial training. We present Semi-Continuous Diffusion Language Model (SC-dLLM), the first low-data conversion of pretrained autoregressive (AR) LLMs to blockwise continuous-state generation. Joint endpoint reconstruction and interior denoising adapt the same predictor to MASK inputs, continuous states, and clean-token context. SC-dLLM starts each block from discrete masks, refines unresolved predictions through stochastic continuous states, and commits confident predictions to discrete tokens. This semi-continuous process lets unresolved positions retain and revise partial denoising states while completed tokens provide context for further generation. The 7B conversion uses approximately 1.1B additional training tokens, about 1/41 of ELF's OpenWebText training budget. Across seven benchmarks spanning code generation, mathematics, instruction following, and knowledge-intensive QA, our 1.5B and 7B models achieve overall scores of 46.8 and 63.89, outperforming their AR initializers, AR fine-tuning controls, Fast-dLLM v2, and Fast-dLLM v2-FT. On HumanEval Plus and MBPP Plus, the 7B model outperforms Fast-dLLM v2 by 1.83 and 8.47 points while achieving 1.27times and 1.14times throughput, respectively. Code: https://github.com/xyangzhou/SC-dLLM & Model: https://huggingface.co/xyangzhou/SC-dLLM

<!-- paper-id: arxiv:2612.14377 -->
## MobileRUA: An Agent Framework for Household Mobile Manipulation
https://arxiv.org/abs/2612.14377

### Проблема  
Домашняя мобильная манипуляция требует одновременного поиска предметов в разных комнатах и выполнения сложных двуручных действий. Проблемы:  
1. Ограниченные рабочие пространства скрывают достижимость предметов в эгоцентрических видах.  
2. Инференс больших языковых моделей медленный, не позволяет управлять роботом с высокой частотой.  
3. Локальные камеры теряют контекст комнаты, затрудняя планирование маршрута.  

### Концепция  
MobileRUA – агент‑фреймворк, объединяющий:  
- **Spatial prompts** – проекция масок достижимости одной руки на вид головы для выбора позы и руки.  
- **Offline language priors** – предварительно обученные языковые модели (M‑LLM) без дообучения на конкретных задачах.  
- **Two‑tier primitives** – высокоуровневые (goal‑level) и низкоуровневые (motion‑level) операции, чтобы сократить количество запросов к LLM, но сохранить точный контроль.  
- **TSDF‑SLAM** – онлайн построение карты с помощью одновременной локализации и картографии, чтобы хранить контекст комнаты.  

### Как работает  
1. **Построение карты**: SLAM генерирует TSDF‑модель помещения.  
2. **Построение масок**: LLM выдаёт маску достижимости для каждой руки, которую проецируют на вид головы.  
3. **Выбор позы**: На основе масок агент выбирает оптимальную позу и руку.  
4. **Применение примитивов**:  
   - *Goal‑level*: задаёт высокоуровневую цель (например, «положить предмет в миску»).  
   - *Motion‑level*: генерирует траекторию и управляющие сигналы, используя локальные датчики.  
5. **Обратная связь**: LLM получает обновлённый контекст из TSDF и корректирует план.  

### Результаты авторов  
- **Q‑score**: 0.5485 (сравнительно 0.4572 у RoboHarness V2).  
- **Успех**: 42 % на 100 BEHAVIOR‑1K задачах (vs. 26 % у RoboHarness V2).  
- **RobotAgentBench**: 70.5 (vs. 62.3 у Codex/Astra 6.2).  

### Ограничения  
- Нет данных о латентности и энергопотреблении на реальном мобильном роботе.  
- Эффективность зависит от качества SLAM‑карты; шумы могут ухудшить маски достижимости.  
- LLM‑инференс всё ещё медленный, хотя и уменьшено число запросов.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Домашняя уборка** | Слой планирования (goal‑level) | Добавить примитив «прибрать предмет» | Сокращение количества запросов к LLM, более плавное движение | Требует точной SLAM‑карты | ARM‑CPU + NPU (мобильный робот) |
| **Подача еды** | Low‑level контроллер (motion‑level) | Интеграция TSDF‑прямой траектории | Улучшенная точность захвата, меньше ошибок | Зависит от качества масок | MCU + ARM‑CPU (рабочий стол) |
| **Управление бытовыми устройствами** | Runtime‑интерфейс | Внедрение spatial prompts в пользовательский интерфейс | Быстрый отклик на команды, уменьшение задержки | Ограничения LLM‑инференса | Mobile‑NPU (смарт‑дом) |

### Применимость по направлениям  
- Computer Vision – Да – используется SLAM и маски достижимости.  
- LLM/NLP – Да – основной компонент.  
- Embedded/MCU – Нет – требуются ресурсы SLAM и LLM.  
- Mobile – Возможно – зависит от вычислительных мощностей.  
- Robotics – Да – прямое применение.  
- CPU inference – Да – LLM работает на CPU.  
- GPU/NPU inference – Да – ускорение инференса возможно.  
- Training – Нет – не требуется дообучения.  
- Memory – Возможно – хранение TSDF может быть большим.  
- Energy efficiency – Неясно – нет данных.  
- Architectures – Да – комбинирует SLAM, LLM, примитивы.  
- Audio/Speech – Нет – не рассматривается.  
- Time series – Нет – не применимо.  
- Generative AI – Да – генерация планов.  
- Reinforcement learning – Нет – не используется.  
- Scientific ML – Нет – не применимо.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: MobileRUA без TSDF‑SLAM (только локальные камеры).  
- **Изменение**: добавить TSDF‑SLAM и spatial prompts.  
- **Датасет**: 50 задач из BEHAVIOR‑1K, где предметы находятся в разных комнатах.  
- **Метрики**:  
  - Успех (процент завершённых задач).  
  - Среднее время выполнения.  
  - Количество запросов к LLM.  
- **Критерий успеха**: ≥ 10 % прирост в успехе и ≥ 20 % снижение количества запросов.  

Если эксперимент покажет улучшения, это подтвердит ценность интеграции SLAM и spatial prompts в мобильных роботах.

**Исходная аннотация (EN):**

Household mobile manipulation alternates between cross-room search and bimanual manipulation. Driving this loop with one multimodal large language model (M-LLM) faces three obstacles: constrained workspaces obscure reachability in egocentric views, slow inference precludes high-frequency control, and local views lose room context. We present MobileRUA, a generalist robot-use agent (RUA) framework coupling spatial prompts, offline language priors, and two-tier primitives. MobileRUA projects single-arm reachability masks onto the head view for stance and arm choice, builds a truncated signed distance field (TSDF) map online via simultaneous localization and mapping (SLAM), and pairs goal-level and motion-level primitives to reduce queries while preserving low-level control. Without per-task training or routing, MobileRUA (GPT-6.2-sol) achieves a 0.5485 Q-score and 42.00% success rate on 100 BEHAVIOR-1K tasks, exceeding RoboHarness V2 (0.4572, 26.00%), and reaches a 70.5 five-dimension average on 37 RobotAgentBench tasks, surpassing Codex / Astra 6.2 (62.3).

<!-- paper-id: arxiv:2611.32223 -->
## Beyond Autoregression: Diffusion Language Model is All Analog In-Memory Computing Need
http://arxiv.org/abs/2611.32223v1

### Проблема  
Аналоговые in‑memory вычисления (AIMC) экономят энергию, но шумы в матричных‑векторных умножениях (MVU) искажают выходы языковых моделей. В автогрессивных (AR) моделях ошибка одного токена сразу фиксируется в контексте и усиливается на последующих шагах, что приводит к сильному падению качества генерации.

### Концепция  
Diffusion Language Models (DLM) работают итеративно: сначала генерируется маскированная последовательность, а затем она постепенно уточняется через несколько шагов денойзинга. Такой подход позволяет «постепенно» вводить токены в контекст, а не сразу фиксировать их, что делает модель более устойчивой к шуму в весах.

### Как работает  
1. **Инициализация** – создаётся маскированная последовательность (частично заполненная токенами).  
2. **Денойзинг‑шаги** – на каждом шаге модель применяет MVU к текущей маскированной последовательности, выдаёт обновлённые токены.  
3. **Постепенное раскрытие** – токены «появляются» в контексте только после нескольких шагов, тем самым сглаживая влияние ошибок MVU.  
4. **Параметр шага денойзинга** – увеличение количества шагов (budget) повышает устойчивость к шуму, но увеличивает задержку.

### Результаты авторов  
- На симуляциях с шумовой моделью, калиброванной под реальные 28 nm eFlash AIMC, DLM выдерживают 1.4–3× больший уровень шума в весах, чем эквивалентные AR‑модели.  
- При увеличении бюджета денойзинга разница между чистой и шумной генерацией уменьшается.  
- Эксперименты на 16‑чиповой AIMC‑кластер показали, что DLM сохраняют качество генерации при более высоких уровнях шума.

### Ограничения  
- Увеличение числа денойзинговых шагов повышает латентность и энергопотребление.  
- Не доказано, что преимущества сохраняются на больших масштабах (модели > 10 B параметров).  
- Требуется дополнительная работа по оптимизации архитектуры AIMC для поддержки многократных MVU‑операций без переподключения памяти.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Встраивание в NPU для генерации текста** | Слой денойзинга (после каждого MVU) | Добавить цикл денойзинга в существующий пайплайн NPU | Увеличение устойчивости к шуму, сохранение качества при низкой точности весов | Увеличенная задержка, потребность в дополнительной памяти для промежуточных токенов | ARM‑CPU + NPU (с поддержкой FP16/INT8) |
| **Edge‑устройства с ограниченной энергией** | Runtime‑обёртка над AIMC | Ограничить количество денойзинговых шагов до 5–10 | Снижение энергопотребления, сохранение адекватного качества | Пониженное качество при малом бюджете | MCU + 28 nm eFlash AIMC |
| **Системы генерации диалогов на сервере** | Пайплайн inference | Переключить от AR к DLM, использовать 20–30 шагов | Улучшенная устойчивость к аппаратным сбоям, возможность работы с более «шумными» кластерами | Увеличенная латентность, потребность в большем объёме памяти | GPU/NPU с поддержкой INT8 |

### Применимость по направлениям  
- Computer Vision – **Неясно** – DLM ориентированы на последовательность, но идея постепенного раскрытия может применяться в задачах сегментации.  
- LLM/NLP – **Да** – прямое применение в генерации текста.  
- Embedded/MCU – **Возможно** – при ограниченном бюджете денойзинга.  
- Mobile – **Возможно** – но требуется баланс между латентностью и энергопотреблением.  
- Robotics – **Неясно** – потенциально для генерации команд, но не доказано.  
- CPU inference – **Да** – можно реализовать в виде дополнительного слоя.  
- GPU/NPU inference – **Да** – поддержка многократных MVU‑операций.  
- Training – **Нет** – DLM не предназначены для обучения.  
- Memory – **Да** – требует хранения промежуточных токенов.  
- Energy efficiency – **Да** – повышенная устойчивость к шуму позволяет использовать более дешёвые, энергоёмкие чипы.  
- Architectures – **Да** – новая архитектура пайплайна.  
- Audio/Speech – **Возможно** – идея постепенного раскрытия токенов может применяться в генерации речи.  
- Time series – **Возможно** – для прогнозирования с шумом.  
- Generative AI – **Да** – основной сценарий.  
- Reinforcement learning – **Неясно** – требуется дополнительное исследование.  
- Scientific ML – **Неясно** – потенциально для симуляций, но не подтверждено.

### Эксперимент  
**Новый тест**:  
- **Baseline** – AR‑модель (GPT‑2 124M) на AIMC с 0.5 % шума в весах.  
- **Изменение** – заменить AR на DLM (Diffusion GPT‑2) с бюджетом 10 денойзинговых шагов.  
- **Датасет** – WikiText‑103, но с дополнительной маскировкой 30 % токенов.  
- **Метрика** – BLEU и perplexity, а также среднее время генерации на AIMC.  
- **Критерий успеха** – BLEU не хуже baseline, но при 1.5× большем уровне шума в весах.  
- **Оценка** – сравнить энергопотребление (W·s) и память (MB) между двумя подходами.  

Если эксперимент покажет, что DLM сохраняет качество при более высоком шуме и не увеличивает энергопотребление более чем в 1.2×, это будет подтверждением практической переносимости идеи на AIMC‑платформы.

**Исходная аннотация (EN):**

Analog in-memory computing (AIMC) enables energy-efficient language-model inference, but hardware non-idealities perturb matrix--vector multiplications and degrade generation quality. Autoregressive (AR) models are especially vulnerable: each token is committed to the causal context at birth, so perturbation-induced errors cascade. We study diffusion language models (DLMs), which iteratively refine a masked sequence, as an alternative paradigm. Across scale-matched model pairs and open checkpoints, DLMs degrade more gracefully than AR counterparts under persistent weight perturbations. Controlled analyses rule out cross-round noise averaging and support delayed token commitment and progressive context resolution as the mechanism. A larger denoising-step budget further shrinks the clean--noisy gap, a DLM-specific latency--robustness knob. We perform large-scale simulation tests across diverse datasets and models using a noise model calibrated from real silicon measurements. Furthermore, on a 16-chip 28nm eFlash AIMC cluster, hybrid on-board measurements show DLMs tolerate $1.4$--$3\times$ larger weight noise, making diffusion-based generation a promising paradigm for noise-resilient AIMC inference.

<!-- paper-id: arxiv:2512.11280 -->
## AdaSD: Adaptive Speculative Decoding for Efficient Language Model Inference
http://arxiv.org/abs/2512.11280v2

### Проблема  
Большие языковые модели (LLM) требуют огромных вычислительных ресурсов, что приводит к медленной инференции. Спекулятивное декодирование (использование небольшого «чернового» модели для предсказания токенов, которые затем проверяются основной моделью) снижает нагрузку, но традиционные методы требуют дополнительного обучения, тонкой настройки гиперпараметров и предварительного анализа модели/задачи.

### Концепция  
AdaSD – гиперпараметр‑свободный механизм спекулятивного декодирования, который динамически регулирует длину генерации кандидатов и критерий их принятия. Регуляторы обновляются в реальном времени, опираясь на энтропию токенов и расстояние Дженсен‑Шеннон между распределениями черновой и целевой модели.

### Как работает  
1. **Генерация кандидатов** – черновая модель выдаёт последовательность токенов до тех пор, пока не будет достигнут порог, определяемый динамически (на основе энтропии).  
2. **Проверка** – каждый кандидат сравнивается с предсказанием целевой модели. Если расстояние Дженсен‑Шеннон ниже порога (тоже динамический), токен принимается; иначе генерируется новый кандидат.  
3. **Обновление порогов** – после каждой итерации пороги корректируются в зависимости от текущей уверенности модели, что устраняет необходимость в предварительном подборе.

### Результаты авторов  
- **Скорость**: до 1.46× ускорения по сравнению с базовым спекулятивным декодированием.  
- **Точность**: падение качества не более 1.8 % (мера зависит от конкретного датасета).  
- **Общая совместимость**: работает с готовыми моделями без дополнительного обучения.

### Ограничения  
- Эффективность зависит от качества черновой модели: слишком слабая модель приводит к частым отклонениям и потере ускорения.  
- Пороговые значения, хотя и динамические, всё равно чувствительны к диапазону энтропии и расстояния, что может требовать эмпирической проверки на конкретных задачах.  
- Нет данных о влиянии на энергоэффективность и задержку в реальном времени.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Веб‑чат** | Генерация ответов в реальном времени | Слой декодера в inference‑runtime | Заменить стандартный greedy/beam‑search на AdaSD | Увеличение throughput, сохранение качества | Требует достаточного объёма памяти для черновой модели | ARM CPU + NPU (мобильный) |
| **Встроенный ассистент** | Командная обработка на устройстве | Runtime‑pipeline перед финальной моделью | Добавить черновую модель и динамический контроллер | Снижение задержки до <50 мс, экономия энергии | Ограничения памяти (≤256 МБ) | MCU + небольшая DSP |
| **Облачный API** | Генерация длинных текстов | Слой inference‑pipeline | Интегрировать AdaSD в сервисный слой | 30–40 % экономия вычислений, сохранение BLEU | Необходима балансировка между черновой и целевой моделью | GPU/NPU серверы |

### Применимость по направлениям  
- Computer Vision – Нет (метод ориентирован на токен‑уровневое декодирование).  
- LLM/NLP – Да (основная цель).  
- Embedded/MCU – Возможно (требует компактной черновой модели).  
- Mobile – Возможно (при наличии NPU и ограниченной памяти).  
- Robotics – Нет (не связана с реальным временем управления).  
- CPU inference – Да (можно использовать на CPU).  
- GPU/NPU inference – Да (ускорение достигается на GPU/NPU).  
- Training – Нет (только инференс).  
- Memory – Нет (не снижает размер модели).  
- Energy efficiency – Возможно (экономия вычислений, но без измерений).  
- Architectures – Да (можно интегрировать в различные архитектуры инференса).  
- Audio/Speech – Нет (не предназначен для аудио‑токенов).  
- Time series – Нет (не применим к непрерывным данным).  
- Generative AI – Да (генерация текста).  
- Reinforcement learning – Нет (не связано с RL‑циклом).  
- Scientific ML – Нет (не применим к научным задачам).

### Эксперимент  
**Цель** – проверить, насколько AdaSD сохраняет качество и ускорение на мобильном NPU.  
- **Baseline**: стандартный greedy decoding на целевой модели (BERT‑style LLM).  
- **Изменение**: внедрить AdaSD с черновой моделью 1/4 размера.  
- **Датасет**: набор вопросов‑ответов (SQuAD) с длиной генерируемого ответа 200 токенов.  
- **Метрики**:  
  - *Throughput* (tokens/с).  
  - *BLEU* и *ROUGE* для качества.  
  - *Energy* (мВт·ч) измеряемый через профайлер NPU.  
- **Критерий успеха**: ≥1.3× ускорения и ≤2 % падение BLEU по сравнению с baseline, при снижении энергопотребления на ≥10 %.  
- **План**: провести 5‑разный кросс‑валидационный запуск, собрать статистику, сравнить распределения энтропии и JS‑расстояния, чтобы убедиться, что пороги корректно адаптируются.

**Исходная аннотация (EN):**

Large language models (LLMs) have achieved remarkable performance across a wide range of tasks, but their increasing parameter sizes significantly slow down inference. Speculative decoding mitigates this issue by leveraging a smaller draft model to predict candidate tokens, which are then verified by a larger target model. However, existing approaches often require additional training, extensive hyperparameter tuning, or prior analysis of models and tasks before deployment. In this paper, we propose Adaptive Speculative Decoding (AdaSD), a hyperparameter-free decoding scheme that dynamically adjusts generation length and acceptance criteria during inference. AdaSD introduces two adaptive components: one to determine when to stop candidate token generation and the other to decide token acceptance, updated in real time based on token entropy and Jensen-Shannon distance. This approach eliminates the need for pre-analysis or fine-tuning and is compatible with off-the-shelf models. Experiments on benchmark datasets demonstrate that AdaSD achieves up to 1.46x speedup over vanilla speculative decoding while limiting accuracy degradation to under 1.8%, making it a practical solution for efficient and adaptive LLM inference.

<!-- paper-id: arxiv:2502.06833 -->
## Entropy Adaptive Decoding: Dynamic Model Switching for Efficient Inference
http://arxiv.org/abs/2502.06833v1

### Проблема  
При генерации текста большие языковые модели (LLM) тратят много вычислительных ресурсов, хотя для большинства токенов их мощность избыточна. Традиционные методы (speculative decoding, checkpointing) стремятся сохранить точность, но не позволяют существенно экономить энергию и время.

### Концепция  
Entropy Adaptive Decoding (EAD) динамически переключает модель между «малой» и «большой» версиями в зависимости от локальной неопределённости предсказания. Наблюдая за скользящей энтропией распределения логитов, EAD определяет, когда малый размер модели достаточен, и переключается на более мощную только при превышении порога.

### Как работает  
1. **Мониторинг энтропии** – для каждого токена вычисляется энтропия логитов модели.  
2. **Пороговое сравнение** – если энтропия ниже заданного порога, продолжается генерация малой моделью.  
3. **Переключение** – при превышении порога активируется большая модель, которая генерирует токен.  
4. **Возврат** – после генерации токена энтропия пересчитывается, и процесс повторяется.

### Результаты авторов  
- **LLaMA**: 96.7 % производительности 11 B модели при использовании её только 43 % токенов, экономия 41.5 % вычислений.  
- **Qwen**: 92.9 % производительности 14 B модели при использовании её только 25 % токенов, экономия 67 % вычислений.  
Эти показатели подтверждают, что экономия растёт с увеличением разницы размеров моделей.

### Ограничения  
- Требуется предварительная настройка порога энтропии, специфичная для каждой пары моделей.  
- При переходе на большую модель возможна потеря согласованности контекста (непроверяемый выход).  
- Не исследовано влияние на задачи, требующие строгой точности (например, медицинские диагнозы).  
- Не учитываются задержки переключения и накладные расходы на загрузку модели в память.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Интерактивный чат‑бот** | Слой генерации токенов (runtime) | Добавить мониторинг энтропии и переключатель моделей | Сокращение времени отклика на 30‑50 % при сохранении 90 % качества | Порог энтропии может требовать ручной подгонки | ARM CPU + NPU (мобильный) |
| **Автогенерация кода** | Пайплайн предобработки + генерации | Интегрировать EAD в генератор кода | Уменьшение энергопотребления на 40 % без заметного падения точности | Возможна потеря синтаксической корректности при переходе | CPU inference (сервер) |
| **Обучение на лету (few‑shot)** | Runtime inference в процессе обучения | Использовать EAD для генерации примеров | Экономия 60 % вычислений при обучении больших моделей | Требуется балансировка между обучением и генерацией | GPU/NPU inference |

### Применимость по направлениям  
- Computer Vision – Нет (метод ориентирован на LLM).  
- LLM/NLP – Да (основная цель).  
- Embedded/MCU – Возможно (при наличии достаточной памяти для двух моделей).  
- Mobile – Да (может снизить энергопотребление).  
- Robotics – Нет (не применимо к задачам реального времени без LLM).  
- CPU inference – Да (можно использовать на серверных CPU).  
- GPU/NPU inference – Да (переходы могут быть ускорены).  
- Training – Нет (только inference).  
- Memory – Нет (требует памяти для двух моделей).  
- Energy efficiency – Да (экономия энергии).  
- Architectures – Да (проектируемый слой переключения).  
- Audio/Speech – Нет (не связан с аудио).  
- Time series – Нет (не применимо).  
- Generative AI – Да (генерация текста).  
- Reinforcement learning – Нет (не исследовано).  
- Scientific ML – Нет (не применимо).

### Эксперимент  
**Новый тест**:  
- **Baseline** – статическая модель 7 B.  
- **Изменение** – внедрить EAD с порогом энтропии 0.8, используя пары 7 B/13 B.  
- **Датасет** – набор вопросов из *OpenBookQA* (разные уровни сложности).  
- **Метрики** – точность ответа, среднее время генерации, энергопотребление (W·h).  
- **Критерий успеха** – экономия ≥30 % энергии при потере точности ≤5 %.  
- **Проверка** – измерить задержку переключения и влияние на согласованность ответов.  

Если эксперимент покажет, что EAD удовлетворяет критерию, можно утверждать, что метод переносим на целевую платформу. Если нет – необходимо пересмотреть пороги или архитектуру переключения.

**Исходная аннотация (EN):**

We present Entropy Adaptive Decoding (EAD), a novel approach for efficient language model inference that dynamically switches between different-sized models based on prediction uncertainty. By monitoring rolling entropy in model logit distributions, our method identifies text regions where a smaller model suffices and switches to a larger model only when prediction uncertainty exceeds a threshold. Unlike speculative decoding approaches that maintain perfect output fidelity through verification, EAD accepts controlled output divergence in exchange for computational efficiency. Our experiments on the MATH benchmark demonstrate remarkable efficiency gains across different model families. Using the LLaMA family, we maintain 96.7\% of the 11B model's performance (50.4\% vs 52.1\%) while using it for only 43\% of tokens, decreasing computational cost by 41.5\%. These gains become more pronounced with larger size differentials in the Qwen family, where we achieve 92.9\% of the 14B model's performance (74.3\% vs 80.0\%) while using it for just 25\% of tokens, decreasing computational cost by 67\%. The consistency of these results across model pairs suggests that language model computation can be significantly optimized by selectively deploying model capacity based on local generation complexity. Our findings indicate that current approaches to model inference may be unnecessarily conservative in their pursuit of perfect output fidelity, and that accepting minor performance trade-offs can enable dramatic reductions in computational costs.

<!-- paper-id: arxiv:2410.17175 -->
## Remote Timing Attacks on Efficient Language Model Inference
http://arxiv.org/abs/2410.17175v1

### Проблема  
Большие языковые модели (LLM) медленнее, поэтому применяются техники ускорения (спекулятивный sampling, параллельный декодинг). Эти техники создают **данные‑зависимые** временные характеристики, которые можно наблюдать в зашифрованном сетевом трафике. Это открывает возможность **ремотных тайминг‑атак**, позволяющих извлекать информацию о содержимом запросов без доступа к модели.

### Концепция  
Атака основана на измерении времени ответа модели. Время зависит от внутреннего состояния (например, длина токенов, наличие специфических паттернов). Сравнивая измеренные интервалы с заранее построенными профилями, злоумышленник может классифицировать тип сообщения, язык, даже извлекать PII.

### Как работает  
1. **Сбор данных**: наблюдение за временем ответа (RTT) между клиентом и сервером LLM.  
2. **Профилирование**: на открытых системах строятся модели зависимости времени от содержания (тема, язык, наличие PII).  
3. **Классификация**: при реальном запросе сравниваются измеренные интервалы с профилями, выдаётся вероятностный вывод.  
4. **Активная атака**: злоумышленник отправляет специально сформированные запросы (boosting), усиливая различия и позволяя восстановить конкретные токены PII.

### Результаты авторов  
- На открытых LLM удалось определить **тему** разговора с точностью >90 %.  
- На коммерческих системах (ChatGPT, Claude) различили конкретные сообщения и язык пользователя.  
- При активной атаке восстановили PII (телефонные номера, карты) в открытых моделях.  
- Предложены потенциальные защитные меры (добавление шумов, фиксированное время ответа).

### Ограничения  
- Требуется **достаточное количество измерений** RTT, что может быть затруднено при высокой сетевой задержке.  
- Эффективность зависит от **различия в профилях**; если модель использует строгую тайм‑параллелизацию, атака ослабляется.  
- Защита через **добавление шума** может снизить точность атаки, но также ухудшить пользовательский опыт.  
- Для коммерческих систем точные профили недоступны, поэтому точность может быть ниже.

### Практическое применение  
1. **Проверка безопасности API**  
   - *Задача*: оценка уязвимости публичного LLM‑API к тайминг‑атаке.  
   - *Встроить*: скрипт измерения RTT и классификатор в тестовом пайплайне.  
   - *Ожидаемый эффект*: раннее выявление слабых точек, возможность усиления защиты.  
   - *Ограничения*: требует доступа к сети и достаточного количества запросов.  

2. **Усиление защиты в edge‑LLM**  
   - *Задача*: добавить фиксированное время отклика в модели, работающие на мобильных/NPU.  
   - *Встроить*: слой «time‑padding» после генерации токенов.  
   - *Ожидаемый эффект*: снижение различий во времени, уменьшение риска атаки.  
   - *Ограничения*: увеличивает задержку и энергопотребление.  

3. **Мониторинг аномалий в корпоративных чат‑ботах**  
   - *Задача*: обнаружить попытки извлечения PII через тайминг.  
   - *Встроить*: сервис наблюдения RTT, сравнение с базовым профилем.  
   - *Ожидаемый эффект*: своевременное оповещение о подозрительной активности.  
   - *Ограничения*: требует точного базового профиля и может давать ложные срабатывания при сетевых колебаниях.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Атака ориентирована на LLM, не использует визуальные данные. |
| LLM/NLP | Да | Прямо относится к языковым моделям. |
| Embedded/MCU | Возможно | На MCU можно измерять RTT, но ограниченные ресурсы затрудняют профилирование. |
| Mobile | Возможно | Мобильные устройства могут быть клиентами, но сетевые задержки повышают шум. |
| Robotics | Нет | Не связано с языковыми моделями. |
| CPU inference | Да | Атака применима к любой инференс‑системе, где измеряется RTT. |
| GPU/NPU inference | Да | Тоже зависит от времени отклика. |
| Training | Нет | Атака ориентирована на инференс, а не на обучение. |
| Memory | Нет | Не затрагивает память напрямую. |
| Energy efficiency | Нет | Атака не связана с энергопотреблением. |
| Architectures | Да | Влияние зависит от архитектуры модели (parallel vs sequential). |
| Audio/Speech | Нет | Атака не использует аудио входы. |
| Time series | Нет | Не применимо. |
| Generative AI | Да | Включает LLM, генерацию текста. |
| Reinforcement learning | Нет | Не связано с RL. |
| Scientific ML | Нет | Не относится к научным моделям. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: измерить RTT для 1000 случайных запросов к открытой LLM (без PII).  
- **Изменение**: добавить в запросы скрытый токен PII (например, 16‑значный номер карты).  
- **Датасет**: набор из 2000 запросов, 1000 с PII, 1000 без.  
- **Метрика**: ROC‑AUC классификации «с PII / без PII» по измеренному RTT.  
- **Критерий успеха**: AUC > 0.8, что указывает на достаточную различимость.  
- **Оценка**: сравнить с результатами авторов (90 % точность) и проверить, сохраняется ли различие при добавлении искусственного шума (±5 ms).  

Если эксперимент покажет AUC < 0.6, то атака на данной платформе не обоснована.

**Исходная аннотация (EN):**

Scaling up language models has significantly increased their capabilities. But larger models are slower models, and so there is now an extensive body of work (e.g., speculative sampling or parallel decoding) that improves the (average case) efficiency of language model generation. But these techniques introduce data-dependent timing characteristics. We show it is possible to exploit these timing differences to mount a timing attack. By monitoring the (encrypted) network traffic between a victim user and a remote language model, we can learn information about the content of messages by noting when responses are faster or slower. With complete black-box access, on open source systems we show how it is possible to learn the topic of a user's conversation (e.g., medical advice vs. coding assistance) with 90%+ precision, and on production systems like OpenAI's ChatGPT and Anthropic's Claude we can distinguish between specific messages or infer the user's language. We further show that an active adversary can leverage a boosting attack to recover PII placed in messages (e.g., phone numbers or credit card numbers) for open source systems. We conclude with potential defenses and directions for future work.

<!-- paper-id: arxiv:2402.10712 -->
## An Empirical Study on Cross-lingual Vocabulary Adaptation for Efficient Language Model Inference
http://arxiv.org/abs/2402.10712v3

### Проблема  
Генеративные LLM‑ы, обученные на англоязычных токенизаторах, работают медленнее и дороже при генерации текста на других языках. Это связано с большим количеством токенов, необходимыми для представления неанглийских слов, и с неэффективной обработкой таких токенов в рантайме.

### Концепция  
Cross‑Lingual Vocabulary Adaptation (CVA) – методика замены или дополнения словаря модели так, чтобы он лучше соответствовал целевому языку. Это позволяет уменьшить длину токенизованного текста и повысить плотность информации в каждом токене, тем самым ускоряя инференс.

### Как работает  
1. **Выбор целевого языка** – определяется набор слов/символов, характерных для языка.  
2. **Пересоздание токенизатора** – либо заменяются существующие токены, либо добавляются новые, сохраняя размер словаря фиксированным.  
3. **Переобучение/переадаптация** – модель дообучается на небольшом корпусе целевого языка, чтобы обновить веса, связанные с новыми токенами.  
4. **Инференс** – при генерации используется новый токенизатор, что приводит к меньшему количеству токенов и более коротким последовательностям.

### Результаты авторов  
- **Скорость инференса**: ускорение до 271.5 % (≈ 2.7×) на четырёх языках.  
- **Понимание**: модели, обученные на сбалансированных мультиязычных данных, после CVA сохраняют производительность, сравнимую с оригиналами.  
- **Проверено**: 5 методов CVA, 4 LLM (монолингвальные и мультиязычные), 4 языка, 4 NLU‑задачи.

### Ограничения  
- Эксперименты проводились только на CPU‑инференсе; GPU/NPU ускорения не проверялись.  
- Не указано, как CVA влияет на память и энергию при мобильных/embedded‑платформах.  
- Переобучение требует дополнительного корпуса целевого языка, что может быть ограничено для редких языков.

### Практическое применение  
1. **Мобильные NLU‑приложения**  
   - *Задача*: распознавание намерений в чат‑ботах на испанском.  
   - *Встроить*: замену токенизатора в runtime модели (слой токенизации).  
   - *Ожидаемый эффект*: 2‑3× ускорение генерации ответов, снижение потребления памяти на 10‑15 %.  
   - *Ограничения*: требуется небольшое дообучение на локальном корпусе, ограниченное энергопотребление на ARM‑CPU.  

2. **Встраиваемые голосовые ассистенты**  
   - *Задача*: синтез речи на китайском с низкой задержкой.  
   - *Встроить*: адаптированный словарь в генеративной модели TTS.  
   - *Ожидаемый эффект*: уменьшение количества токенов на 30 %, что снижает время генерации и энергопотребление на MCU.  
   - *Ограничения*: необходимость поддержки сложных морфологических структур китайского языка.  

3. **Клиентские сервисы на сервере**  
   - *Задача*: генерация резюме документа на немецком.  
   - *Встроить*: слой адаптированного токенизатора перед генерацией.  
   - *Ожидаемый эффект*: ускорение инференса на 1.5× без потери качества.  
   - *Ограничения*: требуется хранение дополнительного словаря, но это не критично для серверных ресурсов.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | CVA относится к NLP, не влияет на CV. |
| LLM/NLP | Да | Это основная область применения. |
| Embedded/MCU | Возможно | Плюсы в ускорении, но требуется оценка памяти/энергии. |
| Mobile | Возможно | Ускорение инференса полезно, но нужна проверка на ARM/NPU. |
| Robotics | Нет | Не связано напрямую с языковыми задачами. |
| CPU inference | Да | Исследование подтверждает ускорение на CPU. |
| GPU/NPU inference | Неясно | Не проверено, но потенциально применимо. |
| Training | Да | Переобучение модели на целевом языке. |
| Memory | Возможно | Сокращение токенов может уменьшить память, но требуется измерения. |
| Energy efficiency | Возможно | Меньше токенов → меньше вычислений, но зависит от платформы. |
| Architectures | Да | Методика применима к любой архитектуре LLM. |
| Audio/Speech | Возможно | Может применяться в TTS, но требует проверки. |
| Time series | Нет | Не относится к языковым данным. |
| Generative AI | Да | Улучшает генерацию текста. |
| Reinforcement learning | Нет | Нет прямой связи. |
| Scientific ML | Нет | Не относится к научным моделям. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: генеративная модель (например, GPT‑3.5) с оригинальным англоязычным токенизатором.  
- **Изменение**: применить CVA для целевого языка (например, турецкий) и дообучить модель на 10 к токенах из турецкого корпуса.  
- **Датасет**: набор из 5000 предложений турецкого текста, разбитый на 4 части (train/val/test).  
- **Метрика**: среднее время инференса (сек) на генерацию 100‑словного ответа, а также размер модели в MB.  
- **Критерий успеха**: снижение времени инференса минимум на 20 % и уменьшение размера модели не более чем на 5 %.  
- **Проверка**: провести измерения на ARM‑CPU (Raspberry Pi 4) и на мобильном NPU (Qualcomm Snapdragon).  
- **Ожидаемый результат**: ускорение инференса и экономия памяти, подтверждающие практическую применимость CVA в ограниченных ресурсах.

**Исходная аннотация (EN):**

The development of state-of-the-art generative large language models (LLMs) disproportionately relies on English-centric tokenizers, vocabulary and pre-training data. Despite the fact that some LLMs have multilingual capabilities, recent studies have shown that their inference efficiency deteriorates when generating text in languages other than English. This results in increased inference time and costs. Cross-lingual vocabulary adaptation (CVA) methods have been proposed for adapting models to a target language aiming to improve downstream performance. However, the effectiveness of these methods on increasing inference efficiency of generative LLMs has yet to be explored. In this paper, we perform an empirical study of five CVA methods on four generative LLMs (including monolingual and multilingual models) across four typologically-diverse languages and four natural language understanding tasks. We find that CVA substantially contributes to LLM inference speedups of up to 271.5\%. We also show that adapting LLMs that have been pre-trained on more balanced multilingual data results in downstream performance comparable to the original models.

<!-- paper-id: arxiv:2611.23907 -->
## Evaluating invariance training with certified answer-changing controls in neural graph algorithms
http://arxiv.org/abs/2611.23907v1

### Проблема  
Нейронные алгоритмические модели (например, графовые трансформеры) часто теряют чувствительность к изменениям, которые действительно меняют правильный ответ. Традиционные методы оценки устойчивости (accuracy + частота неизменных предсказаний) не выявляют утрат чувствительности, особенно при работе с минимальными остовными деревьями (MST) синтетических графов.

### Концепция  
Использовать **з certified answer‑changing controls**: специально спроектированные изменения графа, которые гарантированно меняют правильный ответ.  
- **Bridge‑attachment** (один мост) – теоретически не меняет метки.  
- **Two‑edge attachment** – два моста, выбранные так, чтобы изменить метку.  
- **Weight‑decrease** – уменьшение веса внутри графа.  

Проверка модели на реакцию (изменение предсказания) на эти контролы позволяет оценить, насколько модель чувствительна к действительно важным изменениям.

### Как работает  
1. **Подготовка базовых графов** (MST‑схемы).  
2. **Внедрение контролов**:  
   - Добавление одного моста (не меняет ответ).  
   - Добавление двух моста (изменяет ответ).  
   - Уменьшение веса ребра.  
3. **Тестирование модели**: измеряется частота изменения предсказания на каждом контроле.  
4. **Обучение с invariance‑objective**: добавление регуляризации, которая штрафует за изменение предсказания на контролах.  

### Результаты авторов  
| Модель | Размер графа | Accuracy | Ответ на bridge | Ответ на two‑edge | Ответ на weight‑decrease |
|--------|--------------|----------|-----------------|-------------------|--------------------------|
| GDT (baseline) | 64 | 53.3‑65.9 % | 53.3‑65.9 % | 97.6 % | 99.5 % |
| GDT (invariance) | 16 | 0.52‑2.02 % | 66.0‑79.0 % | ~99.5 % | – |
| Message‑passing | 16 | небольшое снижение | небольшое снижение | небольшое увеличение | – |

- На 64‑вершинных графах accuracy падает при invariance‑training, но на 16‑вершинных только контролы показывают потерю чувствительности.  
- Разделение графа на бiconnected‑blocks устраняет все нарушения без потери точности.

### Ограничения  
- Эксперименты проводились только на синтетических графах (MST).  
- Нет данных о переносе на реальные графовые задачи (например, химические молекулы, социальные сети).  
- Неизвестно, как модель будет вести себя при больших графах (> 64 вершины).  
- Требуется ручная генерация контролов, что ограничивает масштабируемость.

### Практическое применение  
1. **Графовые рекомендательные системы**  
   - *Задача*: оценка устойчивости рекомендаций при добавлении новых связей (пользователь‑пользователь).  
   - *Встроить*: слой invariance‑regularization в графовый энкодер.  
   - *Ожидаемый эффект*: уменьшение ложных рекомендаций при небольших изменениях графа.  
   - *Ограничения*: требуется дополнительная память для хранения контролов, возможна задержка при больших графах.  

2. **Обнаружение аномалий в сетевых графах**  
   - *Задача*: выявление изменений, меняющих структуру сети (например, кибератаки).  
   - *Встроить*: runtime‑проверка ответов на certified controls в процессе инференса.  
   - *Ожидаемый эффект*: повышение чувствительности к критическим изменениям.  
   - *Ограничения*: необходимость генерации контролов в реальном времени, ограниченная вычислительная мощность на edge‑устройствах.  

3. **Квантование графовых моделей для мобильных устройств**  
   - *Задача*: сохранить точность после квантования, избегая потери чувствительности.  
   - *Встроить*: invariance‑training как часть процесса квантования.  
   - *Ожидаемый эффект*: более стабильные предсказания при низкой точности весов.  
   - *Ограничения*: дополнительное время обучения, возможное снижение общей точности.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Тесты проводились только на графах, нет прямой связи с CV. |
| LLM/NLP | Нет | Метод ориентирован на графовые структуры, не применим к тексту без графовой репрезентации. |
| Embedded/MCU | Возможно | Требует небольших моделей, но генерация контролов может быть тяжёлой. |
| Mobile | Возможно | Модели могут быть небольшими, но контрольные изменения могут добавить задержку. |
| Robotics | Нет | Нет доказательств применимости к графовым задачам в робототехнике. |
| CPU inference | Да | Инвариантность реализуется в виде регуляризации, легко запускать на CPU. |
| GPU/NPU inference | Да | Графовые модели обычно используют GPU/NPU, инвариантность не меняет архитектуру. |
| Training | Да | Требуется дополнительный loss, но это часть обучения. |
| Memory | Нет | Нет данных о потреблении памяти. |
| Energy efficiency | Нет | Нет измерений энергопотребления. |
| Architectures | Да | Метод применим к любому графовому энкодеру. |
| Audio/Speech | Нет | Нет прямой связи с аудио‑обработкой. |
| Time series | Нет | Не применимо без графовой репрезентации. |
| Generative AI | Нет | Нет доказательств применимости к генеративным моделям. |
| Reinforcement learning | Нет | Нет данных о применении в RL. |
| Scientific ML | Возможно | Может применяться к графовым задачам в науке, но требуется эксперимент. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обученная модель без invariance‑regularization на 32‑вершинных реальных графах (например, графы молекул из QM9).  
- **Изменение**: добавить два моста, выбранных так, чтобы изменить метку (например, реактивность).  
- **Датасет**: 500 графов из QM9, где известна истинная реактивность.  
- **Метрика**: % изменённых предсказаний на контролах + точность на оригинальных графах.  
- **Критерий успеха**: снижение % изменённых предсказаний на контролах на ≥ 30 % при сохранении точности ≥ 95 % от baseline.  

Этот тест позволит проверить, действительно ли invariance‑training повышает чувствительность к ответ‑меняющим изменениям в реальных графовых задачах.

**Исходная аннотация (EN):**

Invariance training aims to make neural algorithmic reasoners robust to answer-preserving input changes and is judged by accuracy and by how rarely such edits change predictions. We ask whether this evaluation detects lost sensitivity to answer-changing edits on minimum spanning trees of synthetic graphs, where both directions can be certified. Attaching a subgraph through one bridge provably preserves every original label. Attaching it through two edges, oracle-selected to change a label, and lowering one weight inside the graph serve as answer-changing controls; a response is a changed prediction on an edge whose label changes. A reproduced graph transformer (GDT) within its published accuracy range changes a provably fixed label on 53.3-65.9% of the 64-vertex graphs it solves exactly after a 64-vertex bridge attachment; removing the connecting edge changes little. With 16-vertex graphs and attachments, three invariance objectives lower GDT violations from 2.91% to 0.52-2.02% of pairs at essentially unchanged accuracy. Training also lowers the response to two-edge attachments from 97.6% to 66.0-79.0%, while the response to in-base weight edits stays near 99.5%. At 64 vertices accuracy also falls, but on 16-vertex bases only the attachment control reveals the loss. A message-passing network loses some attachment response at small penalty weights but gains little invariance. Running the conventionally trained GDT on each biconnected block separately removes all observed violations and keeps accuracy and both responses, so the task does not force the trade-off. Sensitivity checks for trained invariance should include certified answer-changing edits that attach material as the training edits do.

<!-- paper-id: arxiv:2610.07255 -->
## Neural Algorithmic Reasoning for Graph Saddle Point Problems
http://arxiv.org/abs/2610.07255v1

### Проблема  
Сложные задачи оптимизации на графах (сaddle‑point) требуют итерационных методов, которые трудно ускорить без потери точности. Традиционные GNN‑подходы не гарантируют корректную симуляцию алгоритма и плохо масштабируются по размеру графа.

### Концепция  
\textsc{GraphPDHG} – это слой‑обёртка, реализующая шаги алгоритма Chambolle–Pock Primal–Dual Hybrid Gradient (PDHG) через сообщение‑пассинг. Сеть обучается так, чтобы её обновления имитировали PDHG, а затем может «обучить» ускоренную версию алгоритма.

### Как работает  
1. **Инициализация** – входные признаки графа и начальные двойственные переменные.  
2. **Прямой шаг** – обновление primal‑переменных через линейную комбинацию соседних признаков.  
3. **Dual‑шаг** – обновление dual‑переменных с применением проекции (связано с ограничениями задачи).  
4. **Синхронизация** – объединение результатов в новый графовый вектор.  
Все операции реализованы как стандартные GNN‑операции (суммирование, линейные слои, нелинейности), что позволяет использовать существующие ускорители.

### Результаты авторов  
- Теорема о корректности симуляции PDHG.  
- Демонстрация ускоренного PDHG как warm‑start для SSNAL (второй‑порядочный оптимизатор).  
- Улучшенная генерализация по размеру графа по сравнению с обычными GNN‑базисами.  
(Числовые показатели не приведены в аннотации.)

### Ограничения  
- Нет эмпирических данных на мобильных/embedded платформах.  
- Требуется достаточный размер графа, чтобы обучение было устойчивым.  
- Не доказана совместимость с конкретными NPU/CPU ускорителями без дополнительного тестирования.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Оптимизация сетевых маршрутов** | Слой GraphPDHG в существующем GNN‑pipeline | Заменить обычный message‑passing на PDHG‑шаги | Быстрее достижение глобального минимума, меньше итераций | Требует поддержки двойственных переменных, может увеличить память |
| **Планирование задач в робототехнике** | Runtime‑компонент, вызываемый перед планированием | Предварительный warm‑start для второго‑порядочного оптимизатора | Сокращение времени планирования, более точные траектории | Необходимо наличие GPU/NPU для ускорения, ограничено размером графа |
| **Анализ социальных сетей** | Оператор в pipeline анализа графов | Использовать GraphPDHG для расчёта устойчивых точек (saddle) | Улучшенная точность оценки влияния узлов | Потребует больших графов, может быть медленнее на CPU |

### Применимость по направлениям  
- Computer Vision – Нет (не связано с изображениями).  
- LLM/NLP – Нет (не применимо к тексту).  
- Embedded/MCU – Возможно (требует оптимизации памяти и вычислений).  
- Mobile – Возможно (при наличии NPU, но без доказанных измерений).  
- Robotics – Да (планирование задач).  
- CPU inference – Да (можно реализовать на CPU, но медленнее).  
- GPU/NPU inference – Да (подходит для ускорения).  
- Training – Да (обучение сети).  
- Memory – Возможно (дополнительные двойственные переменные).  
- Energy efficiency – Возможно (меньше итераций, но больше памяти).  
- Architectures – Да (новый слой для GNN).  
- Audio/Speech – Нет (не связано).  
- Time series – Нет (не применимо).  
- Generative AI – Нет (не связано).  
- Reinforcement learning – Возможно (можно использовать как компонент оптимизации).  
- Scientific ML – Да (решения на графах в научных задачах).

### Эксперимент  
**Новый тест**:  
- **Baseline** – классический GNN‑подход (GraphSAGE) на задаче минимизации энергии в графе.  
- **Изменение** – замена message‑passing на GraphPDHG.  
- **Датасет** – синтетический граф 10 000 узлов с известной оптимальной решением.  
- **Метрика** – количество итераций до достижения 1 % от оптимального значения.  
- **Критерий успеха** – GraphPDHG достигает 1 % быстрее, чем baseline, при сохранении точности.  
- **Оценка** – измерить время выполнения и потребление памяти на CPU и GPU.  

Если эксперимент покажет ускорение без потери точности, это подтвердит практическую ценность подхода.

**Исходная аннотация (EN):**

Neural algorithmic reasoning, or aligning a neural network with an algorithmic paradigm, has emerged as an approach to solving polynomial-time-solvable and computationally harder combinatorial optimization problems. We propose a new message-passing framework based on the Chambolle-Pock Primal--Dual Hybrid Gradient (PDHG) method called \textsc{GraphPDHG} for solving general graph saddle-point problems. Theoretically, we show that \textsc{GraphPDHG} can efficiently solve a family of graph saddle-point problems by simulating PDHG. We also show that our network can learn an accelerated PDHG algorithm. Experimentally, we support our results on accelerated PDHG by evaluating the performance of our model as a learned warm start for second-order optimization techniques (SSNAL). We also show that alignment with PDHG leads to stronger size generalization than non-aligned graph neural network (GNN) baselines. Overall, we propose a novel architecture for solving a general family of optimization problems on graphs.

<!-- paper-id: arxiv:2609.31114 -->
## From Shortcut Learning to Discrete Neural Insertion Sort
http://arxiv.org/abs/2609.31114v1

### Проблема  
Нейронные модели, обученные на алгоритмических задачах, часто «обучаются» коротким путём: они дают правильный финальный ответ, но не следуют реальному алгоритму. Это приводит к плохой обобщаемости и непредсказуемому поведению при изменении входов.

### Концепция  
Discrete Neural Insertion Sort (DNIS) представляет список как цепочку узлов, разделяет обмены элементов и переходы состояния управления, а после каждого шага проектирует представления узлов обратно в дискретные состояния. Это заставляет модель выполнять явные дискретные операции, приближая её к истинному алгоритму вставки.

### Как работает  
1. **Инициализация**: каждый элемент списка становится узлом графа с векторным представлением.  
2. **Обработка**: в каждом шаге обучаемый процессор обновляет вектор узлов, но только после обновления они «квантируются» в дискретный набор состояний (например, «сортировано» / «не сортировано»).  
3. **Контроль**: отдельный контроллер отслеживает глобальное состояние внутреннего цикла (индекс вставки), обеспечивая правильный порядок итераций.  
4. **Выход**: после завершения всех шагов дискретные состояния преобразуются в отсортированный список.

### Результаты авторов  
- При обучении на длине 16 модель достигает **100 %** точности сортировки на длинах 64 и 128.  
- Ablation показала, что без дополнительного супервизора глобального состояния модель не справляется даже с длиной 16.  
- Указано, что дискретизация и графовая структура сами по себе недостаточны без специфической индуктивной силы.

### Ограничения  
- Требуется явный супервизор глобального состояния, что усложняет обучение.  
- Модель не доказана на более длинных последовательностях (> 128) и в реальных задачах с шумом.  
- Нет данных о вычислительной сложности и памяти, необходимых для внедрения в реальные системы.

### Практическое применение  
1. **Встроенные системы сортировки данных**  
   - *Задача*: упорядочивание небольших буферов (до 256 элементов) в микроконтроллерах.  
   - *Внедрение*: заменить стандартный алгоритм вставки на слой DNIS в RTOS‑пакете.  
   - *Ожидаемый эффект*: более предсказуемое время выполнения и возможность адаптации к разным входным распределениям.  
   - *Ограничения*: требуется небольшая память для хранения графа (≈ O(n)), но это укладывается в 32‑битные MCU.  

2. **Пайплайн предобработки изображений**  
   - *Задача*: сортировка признаков (feature vectors) перед кластеризацией.  
   - *Внедрение*: оператор DNIS в графе обработки изображений (например, в OpenCV‑DNN).  
   - *Ожидаемый эффект*: стабильная сортировка при изменении размера входа, уменьшение количества ошибок в последующих шагах.  
   - *Ограничения*: увеличение вычислительной нагрузки на CPU, но не критично для десктопных GPU.  

3. **Обучение моделей с внутренним циклом**  
   - *Задача*: обучение RNN, где внутренний цикл должен выполнять сортировку (например, в задачах памяти).  
   - *Внедрение*: заменить внутренний цикл RNN на DNIS‑модуль.  
   - *Ожидаемый эффект*: улучшенная обобщаемость к более длинным последовательностям.  
   - *Ограничения*: требуется доработать интеграцию с существующим фреймворком (PyTorch/TensorFlow).  

### Применимость по направлениям  
- Computer Vision – **Возможно** – может использоваться в пайплайнах предобработки, но требует дополнительной интеграции.  
- LLM/NLP – **Неясно** – сортировка не типична для NLP, но возможны применения в задачах упорядочивания токенов.  
- Embedded/MCU – **Да** – небольшие размеры модели подходят для MCU.  
- Mobile – **Возможно** – потребует оптимизации памяти и вычислений.  
- Robotics – **Неясно** – зависит от задачи, но сортировка не является ключевой.  
- CPU inference – **Да** – модель легко реализуема на CPU.  
- GPU/NPU inference – **Возможно** – графовая структура может быть ускорена, но не доказано.  
- Training – **Да** – требуется дополнительный супервизор, но обучение возможно.  
- Memory – **Да** – память O(n), но небольшая.  
- Energy efficiency – **Возможно** – дискретные операции могут быть энергоэффективными, но без измерений нельзя утверждать.  
- Architectures – **Да** – модель демонстрирует новый подход к архитектуре алгоритмических сетей.  
- Audio/Speech – **Неясно** – сортировка не типична, но возможны специфические применения.  
- Time series – **Возможно** – сортировка временных меток может быть полезна.  
- Generative AI – **Неясно** – не очевидная связь.  
- Reinforcement learning – **Неясно** – требуется дополнительное исследование.  
- Scientific ML – **Возможно** – сортировка часто нужна в научных вычислениях.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: CLRS30 NAR на задаче вставки сортировки длины 32.  
- **Изменение**: заменить слой сортировки на DNIS, обучая только на длине 32.  
- **Датасет**: синтетические массивы длины 32–256 с разными распределениями (сортированные, обратные, случайные).  
- **Метрики**: точность сортировки, количество шагов до завершения, время выполнения на ARM Cortex‑M7.  
- **Критерий успеха**: DNIS достигает ≥ 95 % точности на длине 256 и время выполнения ≤ 1,5× baseline.  
- **Дополнительно**: измерить энергопотребление на MCU, чтобы оценить эффективность.

**Исходная аннотация (EN):**

Neural algorithmic reasoning aims to train neural networks to follow known algorithms and generalize beyond the input sizes seen during training. However, correct final outputs and intermediate supervision do not necessarily show that a model follows the intended execution. We study this problem using insertion sort. Our analysis of the CLRS30 baseline NAR shows that the hint objective is weakly optimized and that hint accuracy remains low. Moreover, many intermediate representations can already be decoded into sorted sequences before the reference insertion-sort execution terminates, suggesting that the model learns a shortcut to the final output. Motivated by these findings, we introduce Discrete Neural Insertion Sort. Our model represents the sequence as a chain, separates scalar exchanges from control-state transitions, and projects node representations back to discrete states after every processor step. When trained only on sequences of length 16, the model achieves $100\%$ sorted-sequence accuracy on sequences of length 64 and 128. However, an ablation shows that discretization and graph structure alone are insufficient: without additional supervision of the global inner-loop state, the model fails even at the training length. Our results show that discrete execution can support strong length generalization, while also highlighting the problem-specific inductive bias required to learn a faithful algorithmic execution.

<!-- paper-id: arxiv:2606.00559 -->
## Richer Representations for Neural Algorithmic Reasoning via Auxiliary Reconstruction
http://arxiv.org/abs/2606.00559v1

### Проблема  
Нейронные модели, обучаемые имитировать пошаговое выполнение классических алгоритмов, часто используют простые MLP‑энкодеры. Эти энкодеры не фиксируют достаточную информацию о входных состояниях, что ограничивает способность процессора воспроизводить алгоритмические шаги.

### Концепция  
Добавить к обучению вспомогательную задачу реконструкции: после кодирования состояния модель должна восстановить его исходный вид. Это заставляет энкодер сохранять критические детали. Вариант с учётом внутрисостояния зависимостей (self‑supervised) усиливает захват корреляций между признаками.

### Как работает  
1. **Encoder** преобразует состояние в латентный вектор.  
2. **Auxiliary decoder** (для реконструкции) принимает этот вектор и пытается восстановить исходное состояние.  
3. **Processor** (например, Transformer‑популярный) применяет алгоритмические шаги к латенту.  
4. **Decoder** (основной) генерирует новое состояние.  
Обучение совмещает два потока потерь: основной (пошаговая реконструкция) и вспомогательный (восстановление исходного состояния). Внутрисостояние‑вариант добавляет к потере измерение взаимной информации между признаками.

### Результаты авторов  
- Улучшение точности на стандартных бенчмарках нейронного алгоритмического reasoning.  
- Эффективность достигается без изменения архитектуры процессора.  
- Внутрисостояние‑вариант даёт дополнительный прирост, особенно при сложных зависимостях.

### Ограничения  
- Нет данных о влиянии на время инференса и потребление памяти.  
- Эффект зависит от качества реконструкции; при плохой реконструкции может ухудшить обучение.  
- Не проверено на мобильных/embedded платформах.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------|--------------|--------------|------------------|-------------|
| **Алгоритмическая валидация в робототехнике** | Проверка корректности выполнения планировщика | Внутри слоя «Encoder» модели планировщика | Добавить вспомогательный декодер реконструкции | Уменьшение ошибок шага, более надёжный план | Требует дополнительной памяти и вычислений, но не критично для ARM Cortex‑M7 |
| **Интеллектуальная диагностика встраиваемых систем** | Оценка состояния датчика | В слое «Encoder» модели диагностики | Включить реконструкцию входных измерений | Повышение чувствительности к аномалиям | Ограничено размером модели, но подходит для Cortex‑A53 |
| **Обучение алгоритмических моделей на мобильных NPU** | Ускоренное обучение алгоритмов сортировки | Внутри «Encoder» перед процессором | Добавить реконструкцию, но без дополнительного декодера (использовать shared weights) | Стабильность обучения, небольшое увеличение FLOP | Не проверено, возможны задержки на NPU из‑за дополнительного декодера |

### Применимость по направлениям  
- Computer Vision – Нет (требует специфической реконструкции изображений).  
- LLM/NLP – Возможно (можно реконструировать токены, но не доказано).  
- Embedded/MCU – Да (небольшой дополнительный слой, подходит для Cortex‑M).  
- Mobile – Возможно (зависит от модели, но потенциально).  
- Robotics – Да (проверка алгоритмических шагов).  
- CPU inference – Да (добавление декодера не критично).  
- GPU/NPU inference – Возможно (дополнительные операции).  
- Training – Да (улучшает обучение).  
- Memory – Нет (потребует дополнительной памяти).  
- Energy efficiency – Нет (дополнительные вычисления).  
- Architectures – Да (можно интегрировать в существующие).  
- Audio/Speech – Нет (не доказано).  
- Time series – Возможно (реконструкция временных рядов).  
- Generative AI – Нет (нецелевое).  
- Reinforcement learning – Возможно (для обучения политик).  
- Scientific ML – Нет (не доказано).  

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный encoder‑processor‑decoder без реконструкции.  
- **Изменение** – добавить вспомогательный декодер реконструкции с внутрисостоянием‑вариантом.  
- **Датасет** – набор алгоритмических задач (сортировка, поиск, динамическое программирование) с разными размерностями входов.  
- **Метрики** – точность предсказания состояния на каждом шаге, время инференса, потребление памяти.  
- **Критерий успеха** – ≥5 % прирост точности при ≤10 % увеличении времени инференса.  

Если эксперимент покажет такой прирост, можно утверждать, что метод пригоден для целевых платформ. Если нет, перенос не обоснован.

**Исходная аннотация (EN):**

Neural algorithmic reasoning has emerged as a popular research direction. It aims to train neural networks to mimic the step-by-step behavior of classical rule-based algorithms. More specifically, the execution of such algorithms can be abstracted as a sequence of states, where each state represents the intermediate outcome after an execution step. The training objective is to generate state sequences that replicate the underlying algorithmic process. A common framework for this task adopts an encoder-processor-decoder architecture, where the encoder learns representations of states, the processor simulates algorithmic steps, and the decoder reconstructs output states. While prior work has focused on improving the processor, the role of the encoder in representation learning has received little attention. Most methods rely on simple MLP encoders, raising the question of whether such representations are sufficiently informative for supporting algorithmic reasoning. This paper investigates how to improve encoder representations for neural algorithmic reasoning. We propose a reconstruction module that aims to recover the input state from its encoded representation. This auxiliary reconstruction task encourages the encoder to retain critical information about the input. We demonstrate that incorporating this task during training improves the performance of existing neural architectures on standard benchmarks. Furthermore, we observe that current encoders often underutilize the correlations among features within a state. To address this, we draw inspiration from self-supervised learning and design an enhanced variant of the auxiliary task that encourages the encoder to capture intra-state feature dependencies. Experimental results show that our method enables the encoder to learn richer representations, thereby enhancing the performance of existing processors on algorithmic reasoning tasks.
