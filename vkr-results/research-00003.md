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
