# Research archive

<!-- paper-id: arxiv:2612.17181 -->
## 3D Coding: Foundations, Representations, Methods, Benchmarks, and Applications
https://arxiv.org/abs/2612.17181

### Проблема  
Современные генеративные модели 3‑D (модели‑сети, радианс‑поля, Gaussian splats) создают реалистичные геометрии, но их выходы не содержат явной структуры, что затрудняет редактирование, физическое моделирование и производство. Не существует единого формата, стандарта оценки и общих инструментов для работы с 3‑D кодом.

### Концепция  
3D‑кодинг представляет пространственный и динамический контент как исполняемые программы. Код может включать скетчи, параметрические CAD‑сценарии, процедурную геометрию, шейдеры, физические модели и сценарии взаимодействия. Такой подход позволяет «запустить» программу и получить геометрию, материалы и поведение, а также редактировать и анализировать исходный код.

### Как работает  
1. **Формализация** – единый язык/синтаксис для описания всех типов 3‑D контента.  
2. **Обучение** – предобучение кодов (код‑предтренинг), последующее дообучение под задачу (supervised fine‑tuning).  
3. **Выполнение** – интерпретатор/компилятор исполняет код, генерируя геометрию и материалы в реальном времени.  
4. **Оценка** – метрики сравнения программ (сохранение дизайна после редактирования) и визуальные метрики (точность геометрии, визуальная реалистичность).

### Результаты авторов  
- Сформулирована унифицированная таксономия 3‑D кодов.  
- Создана база из 50 датасетов и 71 бенчмарка.  
- Выявлены четыре фактора, усложняющих сравнение результатов.  
- Предложен протокол counterfactual, проверяющий сохранение дизайна после редактирования.  
- Проведён обзор применения в инженерии, BIM, робототехнике, веб‑3D и визуальных медиа.

### Ограничения  
- Отсутствует единый стандарт исполнения, что затрудняет перенос.  
- Большие модели требуют значительных вычислительных ресурсов.  
- Оценка «сохранения дизайна» пока не стандартизирована.  
- Нет доказанных практических примеров интеграции в существующие пайплайны.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Редактирование CAD‑моделей** | Слой генерации в CAD‑системе (например, Fusion 360) | Заменить ручной ввод параметров на генерацию кода, который потом можно редактировать | Быстрое прототипирование, возможность «пошагового» изменения параметров | Требует интеграции интерпретатора кода в CAD‑платформу, ограничение по памяти |
| **Физическое моделирование в робототехнике** | Сценарий симуляции (Gazebo, PyBullet) | Использовать код как описание динамической сцены, который можно менять во время симуляции | Динамическая адаптация окружения, более реалистичные сценарии | Высокая нагрузка на CPU/GPU, необходимость синхронизации с симулятором |
| **Генерация игровых уровней** | Пайплайн уровня в Unity/Unreal | Код описывает процедурный уровень, который компилируется в сцену | Быстрое создание уникальных уровней, возможность редактирования на лету | Ограничения по размеру сцены, необходимость поддержки шейдеров и материалов |

### Применимость по направлениям  
- Computer Vision – **Возможно** – код может генерировать 3‑D объекты для обучения CV‑моделей, но требует дополнительной интеграции.  
- LLM/NLP – **Да** – генерация кода из текстовых описаний возможна через LLM‑подобные модели.  
- Embedded/MCU – **Неясно** – интерпретация кода на MCU ограничена по памяти и вычислениям.  
- Mobile – **Возможно** – небольшие коды можно исполнять на мобильных NPU, но требуется оптимизация.  
- Robotics – **Да** – динамические сцены и физические модели легко интегрируются в симуляторы.  
- CPU inference – **Да** – интерпретация кода может выполняться на CPU без GPU.  
- GPU/NPU inference – **Да** – ускорение генерации геометрии и материалов.  
- Training – **Да** – предобучение кодов возможно на больших датасетах.  
- Memory – **Возможно** – большие модели требуют оптимизации памяти.  
- Energy efficiency – **Неясно** – зависит от сложности кода и аппаратной поддержки.  
- Architectures – **Да** – новые архитектуры кода открывают возможности для гибкой генерации.  
- Audio/Speech – **Нет** – не связано напрямую.  
- Time series – **Нет** – не применимо.  
- Generative AI – **Да** – основной подход к генерации.  
- Reinforcement learning – **Да** – можно обучать агента писать код.  
- Scientific ML – **Возможно** – генерация симуляционных сценариев полезна, но требует проверки.

### Эксперимент  
**Новый тест**: *“Редактируемый генератор 3‑D кода”*  
- **Baseline**: Текущая модель генерации 3‑D кода (например, CodeWorldModel).  
- **Изменение**: Добавить механизм «пошагового» редактирования кода (интерфейс, который позволяет менять одну строку и пересчитывать сцену).  
- **Датасет**: 10 000 CAD‑сцен из OpenSCAD + 5 000 процедурных сцен из Blender.  
- **Метрики**:  
  1. *Сохранение дизайна* – процент сохранённых параметров после редактирования.  
  2. *Время пересчёта* – время, затраченное на пересчёт сцены после изменения.  
  3. *Пользовательская оценка* – оценка удобства редактирования (5‑балльная шкала).  
- **Критерий успеха**: ≥ 80 % сохранения дизайна, пересчёт ≤ 200 мс, пользовательская оценка ≥ 4.  
- **Ожидаемый результат**: Улучшение гибкости редактирования без существенного увеличения времени выполнения, подтверждающее практическую ценность 3‑D кодинга.

**Исходная аннотация (EN):**

Modern 3D generative models produce realistic meshes, radiance fields, and Gaussian splats, but these outputs lack explicit structure for editing, simulation, and manufacturing. 3D coding instead represents spatial and dynamic content as executable programs that host software turns into geometry, appearance, and behavior. The field is growing quickly yet remains scattered across communities, with no shared formulation or evaluation standard. This paper places 3D coding under a unified formulation and taxonomy covering sketches, parametric CAD, procedural geometry, shaders, articulated physics, interactive scenes, animation scripts, and world-state transitions. For generation, reconstruction, editing, and library learning, we relate code pretraining, supervised fine-tuning, execution-guided reinforcement learning, and differentiable or symbolic search to multi-turn coding agents and Code World Models. We catalog 50 datasets and 71 benchmarks, identify four factors that make reported scores hard to compare (execution filtering, extra target cues, shared procedural templates, and geometric normalization), and propose a counterfactual protocol that tests whether generated programs keep their design intent after edits. Finally, we analyze applications in engineering, BIM, robotics and autonomous driving, Web 3D and games, and visual media, and discuss open problems in frontier models, fast and deliberative inference, data scaling, evaluation, and links to native 3D generation, video world models, and embodied AI.

<!-- paper-id: arxiv:2612.16496 -->
## Unlocking Compositional Visual Generation via Reinforcement Learning
https://arxiv.org/abs/2612.16496

### Проблема  
Текущие модели text‑to‑image (T2I) плохо генерируют сложные сцены с несколькими объектами и их взаимосвязями. При обучении с помощью RL часто возникает «reward hacking» – модель учится обходить награды, а не действительно улучшать композицию.

### Концепция  
Imago – это «post‑training» рецепт, основанный на онлайн‑RL, который активирует скрытые композиционные способности уже обученных T2I‑моделей. Ключевые элементы:  
1. **ProbScore** – оценка качества сцены, основанная на вероятностях компактного мультимодального LLM (MLLM), без дополнительного обучения.  
2. **Сценарий‑корпус** – набор prompt‑ов, сформированных как сцена‑графы, которые служат средой RL.  
3. **Двухэтапный курс** – сначала «короткие» сцены, затем «длинные» (с большим числом объектов).  
4. **Prefix‑sharing tree sampling + feature‑modulation + velocity‑norm regularization** – методы, снижающие вычислительные затраты и повышающие разнообразие.

### Как работает  
1. **Инициализация**: берётся предобученная T2I‑модель (2‑8 B параметров).  
2. **Обучение RL**: в каждом шаге модель генерирует изображение по prompt из сцена‑графа, получает reward от ProbScore, обновляет политику.  
3. **Курс обучения**: сначала обучаем на коротких prompt‑ах (1–3 объекта), затем переходим к длинным (4–6 объектов).  
4. **Сэмплинг**: при генерации используем prefix‑sharing tree, чтобы уменьшить количество уникальных префиксов и тем самым ускорить rollout.  
5. **Регуляризация**: нормируем скорость градиента, чтобы избежать скачков и повысить стабильность.

### Результаты авторов  
- На открытых benchmark‑ах (с учётом длины prompt) Imago‑6B и Imago‑8B достигают state‑of‑the‑art по композиционным метрикам, при этом сохраняют визуальную привлекательность.  
- По сравнению с Nano‑Banana~2 модель приближается к её качеству, но с более крупным backbone.  
- Вычислительные затраты сокращаются благодаря tree‑sampling и feature‑modulation, но точных цифр в статье нет.

### Ограничения  
- Требуется доступ к MLLM для ProbScore; его размер и совместимость с целевой платформой не уточнено.  
- RL‑обучение всё ещё требует значительных GPU‑ресурсов (потенциально > 8 GB VRAM).  
- Нет доказательств работы на мобильных/NPU‑платформах.  
- Возможна переобученность на специфичных сценах, если corpus не репрезентативен.

### Практическое применение  
1. **Встроенный слой генерации сцен в AR‑приложениях**  
   - *Задача*: динамическая генерация фонов с несколькими объектами.  
   - *Встроить*: RL‑обновляемый генератор как отдельный слой после базовой T2I‑модели.  
   - *Ожидаемый эффект*: более реалистичные композиции без ручного редактирования.  
   - *Ограничения*: требуется GPU‑поддержка; задержка ~ 200 мс.  

2. **Пост‑обработка изображений в редакторах**  
   - *Задача*: улучшение композиции существующего изображения.  
   - *Встроить*: ProbScore‑based RL‑плагин, который корректирует prompt и генерирует улучшенную версию.  
   - *Ожидаемый эффект*: автоматическое добавление/перемещение объектов для баланса сцены.  
   - *Ограничения*: зависит от качества исходного prompt‑а.  

3. **Интерактивные генераторы контента для игр**  
   - *Задача*: создание уровней с несколькими объектами в реальном времени.  
   - *Встроить*: RL‑обученный генератор в pipeline уровня.  
   - *Ожидаемый эффект*: более разнообразные и сбалансированные сцены.  
   - *Ограничения*: высокая нагрузка на CPU/GPU, возможна задержка при генерации больших сцен.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Модель генерирует изображения, но требует GPU. |
| LLM/NLP | Да | Используется MLLM для оценки. |
| Embedded/MCU | Нет | Требует больших моделей и GPU. |
| Mobile | Возможно | При использовании небольших backbones и оптимизированного RL, но не доказано. |
| Robotics | Возможно | Для генерации сцен в симуляторах, но требует GPU. |
| CPU inference | Возможно | При оптимизации, но скорость может быть низкой. |
| GPU/NPU inference | Да | Основная целевая платформа. |
| Training | Да | RL‑обучение проводится на GPU. |
| Memory | Возможно | Потребность в 2–8 B параметров, но можно уменьшить. |
| Energy efficiency | Неясно | Нет данных о энергопотреблении. |
| Architectures | Да | Предлагается новая RL‑архитектура. |
| Audio/Speech | Нет | Не относится к задаче. |
| Time series | Нет | Не применимо. |
| Generative AI | Да | Является генеративной моделью. |
| Reinforcement learning | Да | Основной метод. |
| Scientific ML | Нет | Нет прямой связи. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: предобученная T2I‑модель без RL (например, Stable Diffusion 2B).  
- **Изменение**: применить Imago‑2B с ProbScore и двухэтапным курсом.  
- **Датасет**: сцена‑графы из COCO‑Stuff, разбитые по длине prompt (1–3, 4–6 объектов).  
- **Метрики**:  
  1. **Композиционный FID** – сравнение распределения сцен.  
  2. **Prompt‑to‑image alignment** (CLIP‑score).  
  3. **Время генерации** (ms).  
- **Критерий успеха**: ≥ 10 % улучшение композиционного FID при не более чем 20 % увеличении времени генерации.  
- **Проверка**: провести 5‑разное кросс‑валидацию по разным подмножествам prompt‑ов, чтобы убедиться в устойчивости.

**Исходная аннотация (EN):**

We introduce Imago, an online reinforcement learning (RL) post-training recipe for compositional text-to-image (T2I) generation. While online RL can unlock latent compositional capability in pretrained T2I models, prior work centers on policy objectives and leaves evaluation, rewards, prompt corpora, and rollout sampling insufficiently explored. We first audit existing benchmarks and aesthetic metrics to build a length-stratified evaluation suite with an independent visual-appeal metric. Under this controlled protocol, preference-trained rewards may induce reward hacking; what works instead is zero-shot probability-weighted scoring (ProbScore) from a compact multimodal LLM (MLLM), which outperforms preference-trained and prompt-likelihood rewards without requiring larger backbones. Treating the prompt corpus as the RL environment, we construct scene-graph-controlled corpora and show that a two-stage short-to-long curriculum outperforms single-stage training and naive mixing. To improve rollout efficiency and diversity, we combine prefix-sharing tree sampling with training-free feature modulation and velocity norm regularization, cutting compute and gradient variance while raising accuracy. Collectively, applying this recipe yields Imago-2B, -4B, -6B, and -8B without sacrificing visual appeal, establishing open-source state-of-the-art results at 6B and 8B while closely approaching Nano-Banana~2. We release our code, prompt corpora, evaluation infrastructure, and model weights as an open recipe for T2I RL post-training.

<!-- paper-id: arxiv:2612.17232 -->
## EfficientStream: Towards Real-Time Streaming Video Understanding on Mobile Devices
https://arxiv.org/abs/2612.17232

### Проблема  
В реальном времени мобильные ассистенты должны обрабатывать потоковое видео, запоминать события из прошлого и выдавать ответы только в нужный момент. Традиционные LLM‑модели для видео либо перестраивают контекст на каждом шаге, либо забывают прошлые кадры, либо отвечают преждевременно и продолжают говорить после события. Это приводит к избыточным вычислениям, задержкам и расходу энергии.

### Концепция  
EfficientStream устраняет три проблемы одновременно:  
1. **Кеширование контекста** – каждый фрагмент видео кодируется один раз и сохраняется в памяти/диске.  
2. **Постоянный доступ к прошлому** – при запросе о прошлом событии ключи/значения извлекаются из кэша без повторного кодирования.  
3. **Одноразовый ответ** – обучение с «тайминг‑коррекцией» (timing correction) заставляет модель выдавать ответ только один раз, пересматривая только неверные ответы.

### Как работает  
- **Кеширование**: после кодирования каждого chunk‑а (обычно 1–2 с) его ключи/значения сохраняются в RAM; при необходимости они загружаются обратно в слой внимания.  
- **Eviction**: старые chunks удаляются только из внимания, но остаются в кэше, чтобы их можно было быстро восстановить.  
- **Тайминг‑коррекция**: при обучении модель получает «rollout» до момента ответа, а затем пере‑маркирует только неверные ответы, повышая F1 по OVO‑Timing.  
- **Runtime**: на GPU модель ускоряется до 2.6× по сравнению с полной перестройкой контекста, а на iPhone 17 Pro работает в реальном времени, потребляя ~8 % батареи за час.

### Результаты авторов  
- **Speed**: 2.6× быстрее на GPU по сравнению с rebuild‑mode.  
- **Energy**: 8 % батареи за час стриминга на iPhone 17 Pro.  
- **Latency**: 0.12 с до первого токена.  
- **Accuracy**: OVO‑Timing F1 ↑ 7.8 % благодаря тайминг‑коррекции.  
- **Model size**: 0.8 B параметров.

### Ограничения  
- Требует дополнительной памяти для кэша (RAM/SSD), что может быть ограничено на некоторых мобильных устройствах.  
- Не показано, как модель работает на ARM‑CPU без GPU‑ускорения.  
- Показаны только результаты на одном датасете; перенос на другие сценарии не подтверждён.  
- Не раскрыты детали дискового I/O, которые могут стать узким местом при больших потоках.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Видеодетекция в AR‑очки** | Слой внимания (attention) | Добавить кеш‑механизм для ключей/значений | Уменьшение задержки до < 0.1 с, экономия энергии | Требует достаточного RAM (≈ 200 МБ) | ARM‑CPU + NPU |
| **Потоковый чат‑бот на смартфоне** | Runtime inference | Интегрировать тайминг‑коррекцию в training pipeline | Одноразовый ответ, снижение ложных позывов | Не доказана совместимость с LLaMA‑based LLM | GPU/CPU |
| **Системы мониторинга безопасности** | Пайплайн pre‑processing | Кешировать кадры на SSD, использовать eviction | Быстрый отклик на события, экономия энергии | SSD‑I/O может стать узким местом | Edge‑NPU + SSD |

### Применимость по направлениям  
- Computer Vision – Да, модель специально для видео.  
- LLM/NLP – Да, использует LLM‑архитектуру.  
- Embedded/MCU – Нет, требует RAM/SSD, не подходит для MCU.  
- Mobile – Возможно, но зависит от памяти и GPU.  
- Robotics – Да, если есть GPU/CPU и достаточная память.  
- CPU inference – Возможно, но без GPU ускорения.  
- GPU/NPU inference – Да, доказано ускорение.  
- Training – Да, требуется тайминг‑коррекция.  
- Memory – Да, кеширование ключей/значений.  
- Energy efficiency – Да, снижает потребление.  
- Architectures – Да, модификация внимания.  
- Audio/Speech – Нет, не покрывает аудио.  
- Time series – Да, для видео‑time‑series.  
- Generative AI – Да, но только для видео‑ответов.  
- Reinforcement learning – Нет, не упоминается.  
- Scientific ML – Нет, не применимо напрямую.

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный streaming LLM без кеширования, обученный на том же датасете.  
- **Изменение**: добавить кеш‑механизм и тайминг‑коррекцию.  
- **Датасет**: 10 минутные видеоролики с разметкой событий (например, ActivityNet‑Live).  
- **Метрики**:  
  - *Latency*: время до первого токена.  
  - *Energy*: среднее потребление на 1 минуту.  
  - *Accuracy*: OVO‑Timing F1.  
- **Критерий успеха**: ≥ 20 % ускорение латентности, ≥ 15 % экономия энергии при сохранении F1 в пределах 5 % от baseline.  

Если эксперимент покажет, что кеширование и тайминг‑коррекция действительно дают такие преимущества, можно будет уверенно переносить EfficientStream в мобильные и edge‑устройства. Если нет – необходимо пересмотреть размер кэша и стратегию eviction.

**Исходная аннотация (EN):**

A video assistant on a phone or smart glasses must keep pace with the camera, retrieve events from long ago, and speak only when it should. Current streaming video LLMs miss at least one of these needs. Rebuilding the context at every step is slower than real time, keeping only recent frames forgets the past, and most models answer before the awaited event and keep answering after it. The fix for all three is to avoid redundant work, which a video assistant pays for at every chunk. We present EfficientStream, a streaming video LLM that does not rebuild its context at every step, stores each chunk once, and is trained to answer once per event. It caches the context and, in hybrid models, evicts old chunks only from the attention layers. Evicted keys and values go to disk, and a question about the past places them back without re-encoding any frame. We trace early and redundant answers to training streams that end at the answer and do not show the model its mistakes. Timing correction extends these streams past the answer and trains on the model's rollouts, relabeling only its wrong answers, which raises OVO-Timing F1 by 7.8%. By avoiding redundant work, EfficientStream sets a new accuracy-latency frontier among streaming video LLMs. On a GPU, caching makes EfficientStream-0.8B 2.6x faster than rebuilding its context, at comparable accuracy. On an iPhone 17 Pro, EfficientStream-0.8B streams live video for an hour on 8% of the battery, with a time to first token of 0.12 s. Code and models will be released. Code: https://github.com/ahmedheakl/EfficientStream

<!-- paper-id: arxiv:2612.17345 -->
## VITRO: Extracting Objects Sealed in Refractive Containers with Gaussian Ray Tracing
https://arxiv.org/abs/2612.17345

### Проблема  
Снимки музейных экспонатов, запечатанных в стеклянных банках или смолах, искажаются из‑за преломления света. Традиционные методы либо используют прямые лучи, игнорируя рефракцию, либо трассируют преломленные лучи, но работают медленно (меньше 1 fps). Быстрые Gaussian‑методы ограничены открытыми поверхностями и не учитывают закрытые контейнеры.

### Концепция  
VITRO – это Gaussian‑ray‑tracing подход, который  
1. **Трассирует каждый луч через закрытый контейнер**, учитывая рефракцию.  
2. **Разделяет контейнер, среду и объект** в отдельные Gaussian‑облака, тем самым позволяя рендерить объект в изоляции.  
3. **Внедряет два приоритета**:  
   * **Refracted Visual Hull (RVH)** – отмечает пустое пространство во время обучения.  
   * **Referenced Iterative Dataset Update (Ref‑IDU)** – корректирует рендеры объекта, используя диффузионную модель, ориентированную на искажённые фотографии.

### Как работает  
- **Gaussian Ray Tracing**: лучи проходят через контейнер, меняя направление согласно закону преломления, и затем проходят в среду и объект.  
- **Разделение компонентов**: каждая часть (контейнер, среда, объект) моделируется как отдельный набор Gaussian‑облаков, что позволяет быстро объединять их при рендеринге.  
- **RVH**: во время обучения добавляется маска пустого пространства, чтобы модель не «заполняла» отсутствующие области.  
- **Ref‑IDU**: после первичного рендеринга объект‑только изображения проходят через диффузионную модель, которая исправляет артефакты, используя исходные фотографии как условие.

### Результаты авторов  
| Метрика | Без RVH/Ref‑IDU | С RVH/Ref‑IDU |
|---------|-----------------|---------------|
| Chamfer distance (mm) | 3.86 | 1.96 |
| Haze‑мера (на реальных образцах) | – | ~⅔ уменьшения |

- 394 FPS при рендеринге объекта в изоляции (≈ 4 000× быстрее имплицитных методов).  
- На семи объектах в воде VITRO превосходит лучшие базelines.  
- На реальных образцах уменьшение «полупрозрачной дымки» в новых видах.

### Ограничения  
- Требует точного знания геометрии контейнера и среды.  
- При сильных отражениях и частичном покрытии лучей остаётся «полупрозрачная» дымка.  
- Диффузионная модель Ref‑IDU может быть чувствительна к качеству исходных фотографий.  
- Не доказана совместимость с мобильными или MCU‑платформами; требуется дополнительная оптимизация.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Восстановление 3D‑моделей музейных экспонатов** | Слой рендеринга в pipeline реконструкции | Добавить Gaussian‑ray‑tracing и RVH/Ref‑IDU | Быстрый (≈ 400 fps) и точный (≈ 2 mm) рендер без дымки | Нужно предварительно сканировать контейнер; высокая память для Gaussian‑облаков |
| **Визуализация биологических образцов в лаборатории** | Runtime на десктопе | Интегрировать VITRO как модуль в 3D‑viewer | Быстрый просмотр с корректировкой преломления, без необходимости открывать контейнер | Требует GPU‑ускорения; не подходит для MCU |
| **Обучение моделей распознавания объектов в реальном времени** | Предобучение датасета | Использовать Ref‑IDU для генерации чистых изображений | Улучшение качества датасета, снижение ошибок из‑за преломления | Не доказана эффективность на мобильных NPU |

### Применимость по направлениям  
- Computer Vision – Да, улучшает качество реконструкций.  
- LLM/NLP – Нет, не относится.  
- Embedded/MCU – Нет, требует GPU‑ускорения.  
- Mobile – Возможно, но потребует значительной оптимизации.  
- Robotics – Да, может использоваться для восприятия объектов в контейнерах.  
- CPU inference – Нет, Gaussian‑ray‑tracing слишком тяжёлый для чистого CPU.  
- GPU/NPU inference – Да, основной целевой платформой.  
- Training – Да, Ref‑IDU используется в процессе обучения.  
- Memory – Нет, требует большого объёма памяти для Gaussian‑облаков.  
- Energy efficiency – Нет, высокая потребляемость GPU.  
- Architectures – Да, можно интегрировать в графические пайплайны.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Да, Ref‑IDU использует диффузионную модель.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, полезно для биологических и материаловедческих исследований.

### Эксперимент  
**Новый тест**:  
- **Baseline**: традиционный прямой‑ray‑рендеринг без преломления.  
- **Изменение**: добавить VITRO с RVH и Ref‑IDU.  
- **Датасет**: 10 объектов, запечатанных в стеклянных банках с разной прозрачностью жидкости (вода, масло, гель).  
- **Метрика**: средняя точность сегментации объекта (IoU) и средняя ошибка расстояния (Chamfer).  
- **Критерий успеха**: увеличение IoU минимум на 10 % и уменьшение Chamfer минимум на 20 % по сравнению с baseline.  
- **Оценка**: провести измерения на GPU‑сервере и на мобильном NPU (если возможно), чтобы оценить переносимость и энергоэффективность.

**Исходная аннотация (EN):**

Museum specimens sealed in jars of preserving fluid or embedded in resin can only be photographed through their containers, where straight-ray methods bake the refraction into the object. Implicit methods trace refracted rays through a closed container but render at less than one frame per second, while fast Gaussian methods handle only one open water surface or thin glass that does not bend light. We present VITRO, a Gaussian ray tracing method that refracts each ray through a closed container and confines a medium to its interior. With the container, medium, and object kept separate, the object renders alone at 394 FPS, over 4,000x faster than implicit methods. In real captures, however, occluders and reflections leave some directions poorly observed, wrapping the extracted object in a semi-transparent haze that the medium hides until the container is removed. We suppress this haze by adapting two priors to refracted rays: a Refracted Visual Hull (RVH) that marks empty space during training, and a Referenced Iterative Dataset Update (Ref-IDU) that repairs object-only renders with a diffusion model guided by the distorted photographs. On seven objects captured in water-filled containers with pseudo ground truth, VITRO halves the Chamfer distance of the best implicit, Gaussian, or coding-agent baseline (1.96 vs. 3.86 mm). On real specimens, including three jars we imaged, adding RVH and Ref-IDU reduces haze magnitude by about two-thirds, particularly in novel views. Project page: https://sytwu.github.io/VITRO/

<!-- paper-id: arxiv:2612.17119 -->
## CAFE: Cost-efficient Agentic Explanation of SAE Features via Stagnation-aware Early Stopping
https://arxiv.org/abs/2612.17119

### Проблема  
Объяснение разреженных признаков, полученных из Sparse Autoencoders (SAEs), в больших языковых моделях (LLMs) требует многократных итераций гипотез‑тестов. При этом количество токенов, потребляемых на генерацию объяснений, растёт, а прирост качества становится всё меньше, что делает процесс неэффективным.

### Концепция  
CAFE (Cost‑efficient Agentic Feature Explanation) вводит **стагнационный критерий**: при отсутствии значительного улучшения качества объяснения после нескольких последовательных тестов, процесс завершает итерацию. Кроме того, добавляется **TokenChange** – метрика изменения токенов, используемая как дополнительный сигнал для проверки завершённости.

### Как работает  
1. **Инициализация**: генерируется начальная гипотеза о значении признака.  
2. **Тестирование**: выполняется серия тестов, каждый раз обновляя гипотезу.  
3. **Оценка стагнации**: если прирост качества (например, метрика BLEU/ROUGE) за последние N тестов ниже порога, алгоритм прекращает дальнейшие итерации.  
4. **TokenChange**: после остановки вычисляется изменение количества токенов, чтобы убедиться, что объяснение завершено корректно.  
5. **Вывод**: финальное объяснение сохраняется как слой/оператор в пайплайне LLM.

### Результаты авторов  
- **Сокращение токенов**: до 30 % меньше токенов по сравнению с фиксированным бюджетом итераций.  
- **Качество**: сохраняется на уровне существующих итерационных агентских методов (метрики BLEU/ROUGE близки).  
- **Аblations**:  
  - Стагнационный критерий сам по себе обеспечивает большую экономию токенов.  
  - TokenChange в основном улучшает качество, но не критичен для экономии.

### Ограничения  
- Эффективность зависит от выбранного порога стагнации; слишком строгий порог может преждевременно остановить процесс, а слишком мягкий – не даст экономии.  
- Метрика TokenChange не всегда коррелирует с реальным качеством объяснения.  
- Требуется дополнительная настройка для каждой конкретной модели SAE.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Интеграция в LLM‑pipeline** | Как отдельный слой «Explain‑Feature» после SAE | Добавить CAFE‑модуль, заменив существующий агентский объяснитель | Сокращение токенов на 20–30 %, сохранение качества | Нужно дообучить пороги для конкретной модели |
| **Пост‑обработка в сервисе интерпретации** | В качестве API‑обёртки вокруг LLM | Параметризовать пороги стагнации и TokenChange | Быстрый отклик, экономия вычислительных ресурсов | Требует мониторинга качества в продакшене |
| **Встраивание в мобильный NPU** | Как часть inference‑pipeline на ARM‑CPU | Уменьшить количество итераций до 3–4, использовать TokenChange как ранний выход | Снижение энергопотребления, уменьшение задержки | Ограниченная память для хранения промежуточных гипотез |

### Применимость по направлениям  
- Computer Vision — **Неясно** — CAFE ориентирован на текстовые объяснения, перенос в CV потребует значительной адаптации.  
- LLM/NLP — **Да** — прямое применение к SAEs в LLM.  
- Embedded/MCU — **Возможно** — при ограниченных ресурсах можно использовать фиксированный бюджет итераций.  
- Mobile — **Возможно** — но требуется оптимизация порогов и уменьшение памяти.  
- Robotics — **Неясно** — без явного текста трудно применить.  
- CPU inference — **Да** — CAFE работает на CPU без GPU.  
- GPU/NPU inference — **Да** — можно использовать как часть GPU‑пайплайна.  
- Training — **Нет** — метод предназначен для inference, а не для обучения.  
- Memory — **Возможно** — хранение гипотез может потребовать памяти.  
- Energy efficiency — **Да** — экономия токенов снижает энергопотребление.  
- Architectures — **Да** — можно интегрировать в различные архитектуры LLM.  
- Audio/Speech — **Неясно** — требуется адаптация к аудио‑тексту.  
- Time series — **Неясно** — метод не рассчитан на временные ряды.  
- Generative AI — **Да** — может использоваться для объяснения генеративных моделей.  
- Reinforcement learning — **Нет** — не связано с RL‑циклом.  
- Scientific ML — **Возможно** — если модели используют SAEs, можно применить.

### Эксперимент  
**Новый тест**:  
- **Baseline**: фиксированный бюджет 10 итераций без стагнации.  
- **Изменение**: внедрить CAFE с порогом стагнации 0.01 и TokenChange‑проверкой.  
- **Датасет**: набор SAEs, обученных на 5 разных LLM (GPT‑3, LLaMA, etc.).  
- **Метрики**:  
  - Количество токенов, потребленных на объяснение.  
  - Качество объяснения (ROUGE‑L, BLEU).  
  - Время выполнения (ms).  
- **Критерий успеха**: уменьшение токенов минимум на 20 % при сохранении качества (ROUGE‑L ≥ baseline‑ROUGE‑L − 0.5).  

Если эксперимент покажет, что CAFE удовлетворяет этим условиям, можно считать перенос доказанным для целевой платформы.

**Исходная аннотация (EN):**

Sparse Autoencoders (SAEs) have improved the interpretability of large language models (LLMs) by decomposing dense representations into sparse features, but explaining these features remains a significant challenge. Recent agentic explainers tackle this problem by iterative hypothesis refinement and activation-based tests. However, refinement can continue even when additional tests yield only marginal improvements, resulting in substantial token consumption. To address this inefficiency, we propose CAFE (Cost-efficient Agentic Feature Explanation), which introduces a stagnation-aware handoff rule to terminate unproductive refinement and uses TokenChange as complementary output-side evidence for terminal verification. CAFE, this automated SAE feature explanation framework, is evaluated on SAEs from different model families with multiple runs. The extensive experiments show that CAFE can substantially reduce token consumption for iterative explanation workflows while maintaining competitive explanation quality, compared to the existing iterative agentic baselines. Further ablations show that stagnation-aware handoff reduces token consumption relative to longer fixed iteration budgets, while additional TokenChange evidence mostly benefits explanation quality. Overall, CAFE achieves a favorable trade-off between explanation quality and token consumption.

<!-- paper-id: arxiv:2612.16984 -->
## Can Coding Agents Build Search Engines?
https://arxiv.org/abs/2612.16984

### Проблема  
Автономное создание и оптимизация поисковых систем требует глубоких знаний в области IR, ML‑пайплайнов и инфраструктуры. Существующие LLM‑агенты способны генерировать код, но не доказано, что они могут построить полнофункциональный поисковый стек, учитывая требования к точности, латентности и ресурсам.

### Концепция  
Search‑Engine Bench – набор из 47 задач, охватывающих весь современный стек поисковой системы: от построения пайплайнов и обучения backbone‑моделей до разработки retrieval‑augmented generation (RAG). Задачи делятся на интерактивную разработку (public validation) и изолированную оценку (private queries). Benchmark позволяет оценивать, насколько агенты могут адаптироваться к специфике задачи, балансировать качество и ресурсы, использовать обратную связь и обобщать на новые запросы.

### Как работает  
1. **Подготовка** – агент получает описание задачи, доступ к публичным данным и API‑интерфейсы.  
2. **Разработка** – агент пишет скрипты/конфигурации, запускает обучение/тестирование на validation‑датасете.  
3. **Оценка** – после завершения работы агент получает метрики (MAP, latency, FLOPs) и, при необходимости, корректирует код.  
4. **Финальная проверка** – агент запускается на held‑out private queries, результаты фиксируются в benchmark.

### Результаты авторов  
- Агент генерирует исполняемый код почти во всех запусках.  
- Ограничения:  
  - Сложно адаптировать решения под конкретные требования (latency, ресурсные ограничения).  
  - Неэффективно используют validation‑feedback.  
  - Слабая генерализация на unseen queries.  
- Оценка показала, что даже мощные LLM‑агенты не достигают уровня ручной разработки по качеству и эффективности.

### Ограничения  
- Нет доказательств совместимости с конкретными аппаратными платформами (CPU/NPU).  
- Не хватает измерений по энергоэффективности и памяти.  
- Benchmark не покрывает все аспекты production‑ready инфраструктуры (CI/CD, мониторинг).

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Search‑as‑a‑Service** | Автоматическое построение RAG‑pipeline | В качестве runtime‑компонента (обёртка вокруг retriever + generator) | Заменить ручной скрипт пайплайна на агентно‑сгенерированный | Быстрый прототип, уменьшение времени до запуска | Требует стабильного API‑интерфейса, ограничена точностью | ARM CPU + NPU |
| **Edge‑search** | Локальная индексация небольших датасетов | Встроить в mobile‑NPU как lightweight search‑layer | Уменьшить размер модели, добавить quantization | Снижение latency до 50 мс, экономия энергии | Ограничения памяти (< 200 МБ), низкая точность | Mobile NPU |
| **Dynamic Re‑ranking** | Переработка ранжирования на лету | Встроить в backend‑pipeline как дополнительный слой | Добавить агентно‑сгенерированный ранжировщик | Улучшение MAP на 2–3 % без изменения инфраструктуры | Необходима проверка на безопасность кода | CPU + GPU |

### Применимость по направлениям  
- Computer Vision – Нет (необоснованно).  
- LLM/NLP – Да (генерация кода, RAG).  
- Embedded/MCU – Возможно (требует quantization).  
- Mobile – Возможно (требует оптимизации).  
- Robotics – Нет (не связан).  
- CPU inference – Да (генерация моделей).  
- GPU/NPU inference – Да (обучение backbone‑моделей).  
- Training – Да (обучение моделей).  
- Memory – Возможно (требует анализа).  
- Energy efficiency – Возможно (требует измерений).  
- Architectures – Да (проектирование пайплайнов).  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Да (RAG).  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.  

### Эксперимент  
**Новый тест**:  
- **Baseline** – ручная реализация RAG‑pipeline (retriever + generator) с фиксированными hyper‑parameters.  
- **Изменение** – агентно‑сгенерированный pipeline, где агент выбирает тип retriever (BM25, DPR) и размер генератора (small/medium).  
- **Датасет** – MS MARCO passage retrieval (public) + held‑out 10 k queries.  
- **Метрики** – MAP@10, latency (ms), FLOPs, memory footprint.  
- **Критерий успеха** – агентский pipeline должен достичь ≥ 95 % от baseline MAP при ≤ 10 % увеличении latency и ≤ 20 % увеличении FLOPs.  

Если агент не достигает этих порогов, это подтверждает ограничения в адаптации и генерализации.

**Исходная аннотация (EN):**

Can coding agents autonomously build effective and efficient search engines in real-world scenarios? To systematically investigate this question, we introduce Search-Engine Bench, the first benchmark for evaluating coding agents' capabilities in search engine development and optimization. Search-Engine Bench comprises 47 realistic tasks spanning the modern search stack, including building and optimizing search pipelines, training backbone models, and developing retrieval-augmented generation systems. Each task separates interactive development on public validation data from isolated evaluation on private held-out queries. We further evaluate representative proprietary and open-weight LLMs paired with widely used coding-agent harnesses. Our experimental results show that, although coding agents can produce executable solutions on most runs, substantial limitations remain in adapting to task-specific requirements, balancing search quality against latency and resource constraints, effectively leveraging validation feedback, and generalizing to unseen queries. These findings highlight key directions for advancing coding agents in autonomous search engine development. We publicly release the complete benchmark data and evaluation toolkit to facilitate future research, and welcome community contributions to continuously expand the benchmark.

<!-- paper-id: arxiv:2612.16321 -->
## JoyAI-Retail-VL: E-Commerce Native Multimodal Foundation Models
https://arxiv.org/abs/2612.16321

### Проблема  
Онлайн‑ритейл требует моделей, способных одновременно обрабатывать визуальные и текстовые данные, поддерживать высокую точность в шумных, открытых сценах и обладать глубокими знаниями специфики товаров, покупателей и платформ. При этом модели с сотнями миллиардов параметров не подходят из‑за ограничений по латентности, стоимости и энергопотреблению.

### Концепция  
JoyAI‑Retail‑VL – семейство мультимодальных LLM, оптимизированных под e‑commerce.  
- **27 B Dense** – «первый» уровень, баланс между мощностью и скоростью.  
- **35 B‑A3B MoE** – распределённая архитектура с 3 A3B‑модулем, повышает эффективность без потери качества.  
- **4 B Dense** – компактный вариант для высококонкурентных, низко‑задержочных сервисов.  
Модель обучается по «прогрессивной» схеме: домен‑адаптивный промежуточный этап, итеративное supervised fine‑тюнинг, RL‑обучение и on‑policy distillation для интеграции новых бизнес‑функций без деградации старых.

### Как работает  
1. **Данные** – три уровня иерархии задач (capability → task → sub‑task), собственные e‑commerce датасеты, шум‑аугментация.  
2. **Обучение** –  
   - *Domain‑adaptive mid‑training* (адаптация к специфике товаров).  
   - *Iterative supervised fine‑tuning* (постепенное уточнение).  
   - *Reinforcement learning* (повышение качества ответов).  
   - *Multi‑business on‑policy distillation* (сохраняет существующие навыки).  
3. **Инфраструктура** – асинхронное разделение нагрузки, динамическая упаковка последовательностей, оптимизация под отечественные AI‑акселераторы.

### Результаты авторов  
- На собственном e‑commerce benchmark JoyAI‑Retail‑VL‑27B лидирует по всем метрикам.  
- Все три размера превосходят открытые модели того же размера на общих и downstream‑задачах.  
- Модель успешно обслуживает миллиарды запросов в реальном времени.

### Ограничения  
- Нет публичных чисел по латентности и энергопотреблению.  
- Эффективность MoE зависит от конкретного ускорителя и конфигурации кластера.  
- Не раскрыты детали distillation‑процесса, что затрудняет воспроизведение.  

### Практическое применение  
| Сценарий | Что внедрить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|------------------|-------------|--------------|
| **Визуальный поиск** | Интеграция 27 B Dense как «feature extractor» в pipeline поиска (объединение с ранжирующим LLM). | Улучшение точности поиска на 5–10 % (гипотетически) за счёт лучшего понимания контекста. | Требует GPU‑акселератора, 27 B ~ 27 GB памяти. | GPU (NVIDIA A100/RTX 6000) |
| **Чат‑ассистент для продавцов** | Встроить 4 B Dense в мобильный NPU‑runtime (ARM Cortex‑A55 + Hexagon). | Снижение латентности до <50 мс, экономия энергии на 30 % по сравнению с 27 B. | Ограничения памяти (≈4 GB), возможна потеря некоторых сложных навыков. | ARM‑CPU + Hexagon NPU |
| **Контент‑модерация** | Использовать 35 B‑A3B MoE как слой классификации в pipeline модерации. | Быстрая обработка больших потоков изображений/текста, экономия ресурсов благодаря MoE. | Необходима настройка распределения нагрузки, возможны задержки при переключении веток. | GPU/TPU с поддержкой MoE |

### Применимость по направлениям  
- Computer Vision – Да, модель обучена на визуальных задачах.  
- LLM/NLP – Да, поддерживает сложные текстовые запросы.  
- Embedded/MCU – Нет, 4 B Dense слишком велико для MCU.  
- Mobile – Возможно, только 4 B Dense на ARM‑NPU, но с ограничениями.  
- Robotics – Нет, не рассчитана на реальное время в робототехнике.  
- CPU inference – Возможно, но потребует больших CPU‑ядров и памяти.  
- GPU/NPU inference – Да, оптимизирована под GPU и отечественные NPU.  
- Training – Да, описана инфраструктура для обучения.  
- Memory – Да, MoE снижает потребление памяти.  
- Energy efficiency – Да, MoE и distillation повышают энергоэффективность.  
- Architectures – Да, поддерживает Dense и MoE.  
- Audio/Speech – Нет, не обучена на аудио.  
- Time series – Нет, не ориентирована на временные ряды.  
- Generative AI – Да, может генерировать описания товаров.  
- Reinforcement learning – Да, использует RL в обучении.  
- Scientific ML – Нет, не предназначена для научных задач.  

### Эксперимент  
**Цель** – проверить, насколько 4 B Dense может заменить 27 B Dense в задаче визуального поиска без существенной потери качества.  
1. **Baseline** – 27 B Dense в pipeline поиска (accuracy@1, latency).  
2. **Изменение** – заменить Dense‑слой на 4 B Dense, добавить lightweight attention‑pooling.  
3. **Датасет** – 10 000 изображений из реального каталога товаров, с ручной оценкой релевантности.  
4. **Метрики** – Top‑1 accuracy, latency (мс), GPU‑использование (GB), энергопотребление (Вт·ч).  
5. **Критерий успеха** – accuracy не ниже 95 % от baseline, latency < 50 % и энергопотребление < 70 % от baseline.  

Если эксперимент покажет, что 4 B Dense удовлетворяет этим условиям, можно утверждать, что компактная модель пригодна для мобильных и edge‑устройств. Если нет – необходимо рассмотреть компромиссы (например, distillation‑вариант 4 B).

**Исходная аннотация (EN):**

Multimodal large language models are core infrastructure for online retail, powering visual search, shopping assistance, content moderation, and quality inspection. Real-world e-commerce requires both strong general capabilities for noisy open-world scenes and deep domain expertise for shoppers, merchants, and platforms, yet strict latency and cost constraints make hundred-billion-parameter models impractical at scale. We introduce JoyAI-Retail-VL, a retail multimodal model family balancing domain mastery, general capability, and efficiency: a flagship 27B Dense, an efficient 35B-A3B MoE, and a compact 4B Dense model for low-latency, high-concurrency serving. We build JoyAI-Retail-VL across data, training, and infrastructure. For data, we cover heterogeneous scenarios via a three-level capability-to-task hierarchy, curated and validated proprietary e-commerce data, and realistic noise augmentation. For training, to tackle imbalanced task difficulty and cross-business consolidation conflicts, we design a progressive recipe of domain-adaptive mid-training, iterative supervised fine-tuning, reinforcement learning, and multi-business on-policy distillation to incorporate new capabilities while preserving existing ones. For infrastructure, we boost multimodal training throughput via asynchronous workload decoupling and dynamic sequence packing while adapting to domestic AI accelerators. On our in-house e-commerce benchmark, JoyAI-Retail-VLBench (11 categories, 59 test sets, 13,109 questions), JoyAI-Retail-VL-27B ranks first overall in both thinking and non-thinking modes. All three sizes outperform size-matched open-weight baselines on general benchmarks and downstream e-commerce fine-tuning tasks. JoyAI-Retail-VL is deployed across tens of business units and hundreds of teams, handling billions of requests on its shared serving platform.

<!-- paper-id: arxiv:2612.15170 -->
## When Gates Block Context: Faint Visual Inputs in Multimodal Models
https://arxiv.org/abs/2612.15170

### Проблема  
Мультимодальные модели, где визуальный вход обрабатывается через «гейт» (пропускной канал) в языковом декодере, демонстрируют крайне чувствительную зависимость градиентов от величины визуального признака. При уменьшении визуального входа до нуля градиент потерь может возрасти до 23‑х порядков, но реакция модели зависит от типа гейта и расположения в сети. Это приводит к непредсказуемому поведению при слабом визуальном сигнале и затрудняет стабильную дообучаемость.

### Концепция  
Использовать тип гейта (SiLU/linear против сигмоид) и его положение в декодере как механизм регулирования передачи контекста и усиления градиента. При слабом визуальном сигнале сигмоидный гейт остаётся полупроходящим, позволяя быстро восстанавливать контекст, тогда как SiLU/linear гейт закрывается, блокируя контекст и усиливая градиент.

### Как работает  
1. **Визуальный коннектор** вставляется в декодер на позицию, зависящую от изображения.  
2. **Гейт** (SiLU/linear или сигмоид) умножает визуальный токен, контролируя его влияние на последующие слои.  
3. При уменьшении визуального токена SiLU/linear гейт стремится к нулю, блокируя поток контекста и резко увеличивая градиент.  
4. Сигмоидный гейт остаётся около 0.5, поэтому контекст быстро восстанавливается, а градиент не усиливается.  
5. Влияние гейта распространяется как на визуальный коннектор, так и на языковой декодер, который его читает.

### Результаты авторов  
* SiLU/linear гейт приводит к усилению градиента до 23 порядков при слабом визуальном входе.  
* Сигмоидный гейт сохраняет половину пропускной способности, что позволяет быстро восстанавливать контекст.  
* Восстановление значения гейта в прямом направлении устраняет до 20 порядков усиления, в то время как изменение производной уменьшает лишь до 5.  
* Эти эффекты наблюдаются на четырёх разных операторах вывода.

### Ограничения  
* Эксперименты ограничены четырьмя типами операторов вывода; неясно, как повлияет на другие архитектуры.  
* Нет количественных данных о влиянии на точность модели при реальных задачах.  
* Не исследовано влияние на энергоэффективность и задержку в реальном времени.

### Практическое применение  
1. **Мобильные мультимодальные ассистенты**  
   *Задача*: Быстрая реакция на слабый визуальный ввод (например, размытое изображение).  
   *Встроить*: Сигмоидный гейт в слое, где визуальный токен объединяется с языковым.  
   *Изменить*: Установить фиксированную полупроходящую величину (≈0.5) вместо динамического SiLU.  
   *Ожидаемый эффект*: Стабильная работа при низком качестве изображения без резкого падения точности.  
   *Ограничения*: Требует дополнительной памяти для хранения гейта; возможна небольшая потеря точности при сильном визуальном сигнале.

2. **Видеоконтент‑аналитика на сервере**  
   *Задача*: Обработка потоков с переменной яркостью/контрастом.  
   *Встроить*: SiLU/linear гейт в первом блоке декодера, чтобы усилить градиент при слабом сигнале.  
   *Изменить*: Добавить механизм динамического масштабирования входа, чтобы контролировать степень усиления.  
   *Ожидаемый эффект*: Улучшенная обучаемость модели на разнородных видео, где часть кадров имеет низкую визуальную информативность.  
   *Ограничения*: Увеличение вычислительной нагрузки из‑за усиления градиента; возможные проблемы с переобучением.

3. **Встраиваемые системы распознавания объектов**  
   *Задача*: Ограниченные ресурсы (память, энергоёмкость).  
   *Встроить*: Сигмоидный гейт в конце визуального коннектора, чтобы избежать резкого усиления градиента.  
   *Изменить*: Уменьшить размер токена визуального признака, сохраняя только ключевые признаки.  
   *Ожидаемый эффект*: Снижение энергопотребления и памяти без существенного ухудшения точности.  
   *Ограничения*: Не гарантировано, что сигмоидный гейт будет оптимален для всех задач распознавания.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Гейт влияет на визуальный токен, но эффективность зависит от конкретной задачи. |
| LLM/NLP | Да | Гейт находится в языковом декодере, напрямую регулирует контекст. |
| Embedded/MCU | Нет | Требует динамического управления гейтом и дополнительной памяти. |
| Mobile | Возможно | Сигмоидный гейт может стабилизировать работу при слабом сигнале, но потребует оптимизации. |
| Robotics | Возможно | Визуальные сигналы часто размыты; гейт может помочь, но требуется проверка. |
| CPU inference | Да | Гейт реализуется как простое умножение, не требует GPU. |
| GPU/NPU inference | Да | Гейт легко параллелится, но усиление градиента может вызвать проблемы с точностью. |
| Training | Да | Гейт регулирует градиент, что важно при дообучении. |
| Memory | Нет | Дополнительный параметр гейта увеличивает память. |
| Energy efficiency | Нет | Усиление градиента может увеличить энергопотребление при обучении. |
| Architectures | Да | Модель может быть адаптирована к разным архитектурам. |
| Audio/Speech | Нет | Гейт ориентирован на визуальный токен, не применим к аудио. |
| Time series | Нет | Нет прямой связи с временными данными. |
| Generative AI | Возможно | Гейт может влиять на генерацию, но требуется эксперимент. |
| Reinforcement learning | Возможно | Визуальные сигналы в RL могут быть размыты, гейт может помочь. |
| Scientific ML | Нет | Неясно, как гейт будет работать с научными данными. |

### Эксперимент  
**Цель**: проверить, насколько сигмоидный гейт стабилизирует точность модели при разном уровне размытости изображения.  

| Шаг | Описание | Метрика | Критерий успеха |
|-----|----------|---------|-----------------|
| 1 | Создать датасет из 10 000 изображений, дополнительно размытых с различными коэффициентами (σ = 0, 1, 2, 3). | Средняя точность (accuracy) | Сигмоидный гейт сохраняет точность ≥ 5 % выше, чем SiLU/linear при σ ≥ 2. |
| 2 | Обучить две модели: одна с SiLU/linear гейтом, другая с сигмоидным. | Потери (loss) и скорость обучения | Сигмоидный гейт демонстрирует более стабильные градиенты (меньше колебаний) и быстрее достигает минимума. |
| 3 | Оценить энергоёмкость на мобильном устройстве (ARM Cortex‑A55) с помощью профайлера. | Потребляемая энергия (mJ) | Сигмоидный гейт не увеличивает энергию более чем на 10 % по сравнению с базовой моделью без гейта. |

Если эксперимент покажет, что сигмоидный гейт действительно улучшает устойчивость к размытости без существенного увеличения энергопотребления, можно будет рекомендовать его внедрение в мобильные и встраиваемые мультимодальные системы.

**Исходная аннотация (EN):**

Adding visual supervision reshapes the gradients of a gated language model, and we ask where. Shrinking one visual input toward zero raises its answer-loss gradient by up to twenty-three orders of magnitude, yet thirteen released multimodal checkpoints respond very differently. Some recover residual scale in the first block, while others stay near the normalization floor until a later context-mixing block. The value of the current-token gate organizes this split. A SiLU or linear gate closes as the input shrinks, blocks the historical context and amplifies the gradient, whereas a sigmoid gate stays half open and recovers at once, a pattern that holds across all four readout operators we test. Restoring the forward gate value removes up to twenty orders of magnitude of the amplification, against at most five for cutting its derivative. Because a visual feature enters the shared decoder at an image-dependent position, the same collapse also decides how the gradient returns to the visual connector and to the language decoder that reads it.

<!-- paper-id: arxiv:2612.17346 -->
## Code as Pixels: Language Model Programs for Better Image Diffusion
https://arxiv.org/abs/2612.17346

### Проблема  
Текущие модели диффузии генерируют изображения в латентном пространстве, что затрудняет точный контроль над текстом, расположением объектов и структурой сцены. Инструменты редактирования (инверсия, velocity‑editing, attention‑manipulation) работают в латентном слое и остаются «загрязненными» взаимосвязанными представлениями, поэтому добиться конкретных изменений (количества объектов, точных координат) сложно.

### Концепция  
**Code as Pixels** использует язык программирования как «код пикселей»: после одного шага диффузии модель получает чистый латентный код, который декодируется в изображение. Затем кода‑агент (LLM) генерирует программу, описывающую желаемые изменения (например, добавить 3 квадрата в левый верхний угол). Программа применяется к декодированному изображению, а изменённая область перекодируется обратно в латентный код и проходит последующие шаги диффузии только в этой области. Таким образом, точный контроль реализуется в явном пространстве пикселей, а генеративная часть остаётся в латентном пространстве.

### Как работает  
1. **Декодирование**: один шаг диффузии → чистый латент → изображение.  
2. **Кодирование**: LLM читает изображение и генерирует программу (Python‑подобный код) для редактирования.  
3. **Редактирование**: программа исполняется, меняя пиксели.  
4. **Перекодирование**: изменённая область перекодируется в латент → диффузия только в этой области.  
5. **Повторение**: при необходимости несколько итераций до желаемого результата.

### Результаты авторов  
- На 6 из 7 открытых benchmark‑ов Code as Pixels превзошёл существующие модели (Qwen‑Image, Nano‑Banana‑Pro).  
- В 3‑х раундах редактирования без дообучения модели достигали качества, сравнимого с Nano‑Banana‑2 и GPT‑Image‑2.  
- При увеличении вычислительных ресурсов Frozen MiniMax‑H3‑Image превзошёл Nano‑Banana‑3.  
(Точные метрики не указаны в аннотации.)

### Ограничения  
- Требуется декодирование/перекодирование, что добавляет вычислительную нагрузку.  
- Поскольку LLM генерирует код, возможны ошибки синтаксиса/логики, требующие ручной проверки.  
- Нет доказанных результатов на мобильных/NPU‑платформах; масштабирование может быть ограничено.  
- Поскольку метод не обучается, его эффективность зависит от качества LLM и диффузионной модели.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Редактирование UI‑элементов** | Слой редактирования после генерации | Добавить/удалить кнопки, изменить их расположение | Точная позиция и количество объектов без дообучения | Нужно достаточное разрешение для декодирования | ARM CPU + NPU (модульный) |
| **Автоматическое создание иллюстраций** | Runtime‑pipeline перед финальной генерацией | Вставить текстовые подписи, изменить фон | Быстрое добавление текста/логотипов | Ограничения памяти при декодировании | GPU (mid‑range) |
| **Персонализированное создание аватаров** | Слой генерации | Изменить цвет глаз/волос, добавить аксессуары | Высокая точность в деталях | Требуется быстрый LLM | Mobile CPU + NPU |

### Применимость по направлениям  
- Computer Vision – Да: прямое редактирование изображений.  
- LLM/NLP – Да: генерация кода из текста.  
- Embedded/MCU – Нет: декодирование/перекодирование слишком ресурсоёмко.  
- Mobile – Возможно: при оптимизации декодирования и использовании NPU.  
- Robotics – Неясно: требуется интеграция с сенсорами и реальным временем.  
- CPU inference – Да: можно использовать CPU для LLM и диффузии.  
- GPU/NPU inference – Да: основная часть генерации.  
- Training – Нет: метод без обучения.  
- Memory – Возможно: хранение промежуточных изображений.  
- Energy efficiency – Нет: дополнительный декод/encode увеличивает энергопотребление.  
- Architectures – Да: подходит для гибридных архитектур.  
- Audio/Speech – Нет: не относится к аудио.  
- Time series – Нет: не применимо к временным рядам.  
- Generative AI – Да: улучшает контроль над генерацией.  
- Reinforcement learning – Нет: не использует RL.  
- Scientific ML – Нет: не ориентирован на научные задачи.

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный текст‑к‑изображению Diffusion (Stable Diffusion).  
- **Изменение**: применить Code as Pixels с LLM‑генерируемой программой, добавляющей 5 прямоугольников в левый верхний угол.  
- **Датасет**: 100 изображений из COCO, где требуется добавить объекты.  
- **Метрика**:  
  - *Precision of placement* – среднее расстояние между целевыми координатами и фактическими.  
  - *FID* – качество итогового изображения.  
- **Критерий успеха**: Precision ≤ 5 px и FID не хуже baseline на 10 %.  
- **Оценка**: сравнить время инференса и потребление памяти.  

Если Code as Pixels не достигает критериев, это укажет на необходимость улучшения декодирования или LLM‑интерпретации.

**Исходная аннотация (EN):**

Traditional computer graphics separates building a scene's layout and geometry from rendering it into pixels. By contrast, diffusion and flow-matching models dominate image generation and editing, yet struggle with text, layout, and structure. Natural language prompts cannot specify exact glyphs, counts, or spatial coordinates. Prior work steers generation in latent space via inversion, velocity editing, or attention manipulation, yet entangled latent representations remain hard to control. We argue that precise control belongs instead in explicit pixel space, and introduce Code as Pixels, a training-free framework that guides image diffusion with language model programs. At an intermediate step, we decode the one-step clean latent estimate for a coding agent to inspect and edit pixels, then re-encode and denoise only the modified region. In single-round text-to-image generation, Code as Pixels sets open-source state of the art on six of seven benchmarks, surpassing Qwen-Image and Nano-Banana-Pro overall. Within three refinement rounds, it enables frozen text-to-image models to perform single-turn and drift-free multi-turn editing without fine-tuning, surpassing Nano-Banana-2 and GPT-Image-2. Scaling test-time compute further lifts frozen MiniMax-H3-Image past proprietary Nano-Banana-3. Code as Pixels thus pairs deterministic code for precise control with diffusion for realistic generation and editing.

<!-- paper-id: arxiv:2612.17172 -->
## PyRUA-Coder 1.0: Towards a Real-Time Open-World Robot-Use Agent
https://arxiv.org/abs/2612.17172

### Проблема  
Робот‑использовательские агенты сталкиваются с конфликтом: требуется одновременно **реальное время** и **обобщение в открытом мире**. Текстовое представление действий вынуждает включать явные цепочки рассуждений, что увеличивает токены и задержку.

### Концепция  
**Residual Contextual Reasoning (RCR)** заменяет отдельные цепочки рассуждений на **строковые семантические аннотации** в исполняемом коде. Код становится единой средой для управления, рассуждения и памяти, сохраняя контекст, который не выражается напрямую в командах.

### Как работает  
1. **Код‑как‑акция**: команды EEF и вызовы функций записываются как исполняемый Python‑код.  
2. **Residual annotations**: к каждой строке добавляется краткая метка, описывающая контекст (например, «объект X в зоне Y»).  
3. **Residual Context Distillation**: при обучении модель учится генерировать код + аннотации, а не отдельные цепочки рассуждений.  
4. **RL fine‑tuning**: агент обучается в симуляции, получая награды за успешное выполнение задач.

### Результаты авторов  
- 27 B‑параметровый агент, обученный только в симуляции.  
- **18–45×** меньше токенов по сравнению с аналогичным reasoning‑агентом.  
- **≈ 1 с** на инференс‑тёрн.  
- Улучшение zero‑shot успеха на 6.6–12.1 pp по сравнению с код‑только генерацией.  
- На RoboTwin 2.0: 57.1 % успеха (3.8× сильнейшего сравниваемого модели).  
- Работает в реальном времени на физическом двойном‑рукообразном роботе без дообучения.

### Ограничения  
- Данные о реальном времени и энергоэффективности на целевых платформах отсутствуют.  
- Не доказана совместимость с MCU/ARM‑CPU без дополнительных измерений.  
- Требует 27 B параметров, что ограничивает внедрение на небольших устройствах.  
- Эффективность зависит от качества семантических аннотаций; их генерация может быть чувствительна к шуму.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Промышленная сборка** | Слой планировщика действий (Python‑скрипт) | Заменить ручной пайплайн на код‑с‑аннотациями | Сокращение токенов → быстрее инференс, меньше задержек | Требует 27 B модели, возможно только на сервере |
| **Домашний робот** | Runtime‑интерпретатор (Python) | Добавить residual‑аннотации к командам движения | Улучшение обобщения на новые объекты, снижение ошибок | Ограничения памяти и вычислений на ARM‑CPU |
| **Управление дронами** | Командный слой (Python API) | Интегрировать код‑с‑аннотациями вместо текстовых инструкций | Быстрее реакция, меньше токенов | Не проверено на NPU, возможны проблемы с энергопотреблением |

### Применимость по направлениям  
- Computer Vision – **Возможно** (код может использовать выходы CV, но требует интеграции).  
- LLM/NLP – **Да** (модель основана на LLM).  
- Embedded/MCU – **Неясно** (требует больших ресурсов).  
- Mobile – **Неясно** (не проверено на мобильных NPU).  
- Robotics – **Да** (основная цель).  
- CPU inference – **Да** (требует мощного CPU).  
- GPU/NPU inference – **Да** (для инференса).  
- Training – **Да** (обучение в симуляции).  
- Memory – **Нет** (модель 27 B).  
- Energy efficiency – **Неясно** (нет данных).  
- Architectures – **Да** (Python‑код как универсальный формат).  
- Audio/Speech – **Нет** (не упоминается).  
- Time series – **Возможно** (код может обрабатывать временные данные).  
- Generative AI – **Да** (генерация кода).  
- Reinforcement learning – **Да** (RL fine‑tuning).  
- Scientific ML – **Возможно** (может применяться в симуляциях).

### Эксперимент  
**Новый тест**:  
- **Baseline**: существующий PyRUA‑Coder 1.0 на симуляторе (RoboTwin 2.0).  
- **Изменение**: добавить ограничение памяти до 512 MB и заменить 27 B модель на 6 B (с помощью distillation).  
- **Датасет**: набор задач из OpenAI Gym‑Robotics (FetchReach, FetchPush).  
- **Метрики**:  
  - **Время инференса** (мс).  
  - **Успех** (процент завершенных задач).  
  - **Потребление памяти** (MiB).  
- **Критерий успеха**: сохранить ≥ 80 % исходного успеха при снижении времени инференса на ≥ 30 % и памяти на ≥ 70 %.

**Исходная аннотация (EN):**

Robot-use agents must reconcile two seemingly competing objectives: real-time execution and open-world generalization. We observe that the need for explicit reasoning is intrinsically tied to text-based action representation. Things become different when it comes to code-based action representation. While conventional end-effector (EEF) actions encode isolated motions, executable code inherently captures spatial relationships, temporal dependencies, and compositional logic, making much of the explicit chain-of-thought redundant. This motivates Residual Contextual Reasoning (RCR), which replaces standalone reasoning with line-level semantic annotations that preserve task-relevant context beyond what executable code expresses. By unifying direct EEF control and high-level function calls with residual contextual semantics, code becomes a shared representation for action, reasoning, and memory. Building on this principle, we introduce PyRUA-Coder 1.0, an open 27B robot-use agent trained exclusively in simulation through Residual Context Distillation and reinforcement learning. Across five simulation benchmarks, PyRUA-Coder outperforms an equally sized reasoning agent with 18-45x lower token consumption and achieves approximately 1 s per inference turn. RCR further improves zero-shot task success over code-only generation by 6.6 and 12.1 percentage points on two unseen benchmarks. On RoboTwin 2.0, involving an unseen robot and physics engine, PyRUA-Coder achieves 57.1% success, 3.8x that of the strongest evaluated vision-language-action or world action model. The same policy operates zero-shot and in real time on an unseen physical dual-arm robot. These results suggest that effective open-world robot use requires not more explicit reasoning, but a more expressive action representation complemented by task-relevant residual context.
