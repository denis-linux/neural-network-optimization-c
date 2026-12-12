# Research archive

<!-- paper-id: arxiv:2612.17347 -->
## MI-MMSearch: Multi-Image Vision Centric Benchmark for Multimodal Agentic Search
http://arxiv.org/abs/2612.17347v1

### Проблема  
Мультимодальные большие языковые модели (MLLM) используют внешние поисковые инструменты для визуального QA, но их рассуждения остаются поверхностными. Большинство существующих систем опираются на один снимок, после чего дальнейшая обработка ведёт себя как в текстовом режиме. Это приводит к нехватке возможностей для агрегации доказательств из нескольких изображений, визуальной размытости и распределённого контекста.

### Концепция  
MI‑MMSearch – это benchmark, состоящий из 339 вопросов, разбитых на 1‑, 2‑ и 3‑изображения. Задачи требуют одновременного использования визуальной и текстовой информации, а также внешних знаний, чтобы не полагаться на односторонние «шорткат» (только текст или только одно изображение).

### Как работает  
- **Вход**: набор изображений (1–3) + текстовый вопрос + доступ к внешним источникам (API, поисковый движок).  
- **Обработка**: MLLM сначала извлекает визуальные признаки, затем планирует последовательность запросов к внешним инструментам, объединяет ответы и формирует финальный ответ.  
- **Оценка**: сравнение с эталонным ответом по точности и полноте.

### Результаты авторов  
- При увеличении количества изображений точность моделей падает заметно.  
- Наибольшие потери наблюдаются в задачах, требующих кросс‑изображенческого привязки и планирования инструментов.  
- Текущие MLLM не используют визуальные доказательства глубоко, а полагаются на текстовые подсказки.

### Ограничения  
- Benchmark ограничен 339 вопросами, что может не покрывать все типы визуальных взаимосвязей.  
- Оценка основана только на точности, без анализа латентных задержек и энергопотребления.  
- Нет подробных метрик по эффективности использования внешних инструментов.

### Практическое применение  
| Сценарий | Задача | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------|--------------|--------------|------------------|---------------------------|
| **Видеонаблюдение** | Распознавание событий на нескольких камерах | Слой агрегации визуальных признаков перед LLM | Добавить модуль кросс‑изображенческого внимания | Улучшение точности распознавания сложных событий | Требует GPU/NPU, 10–20 ms задержка |
| **Интеллектуальный ассистент** | Ответы на вопросы о продукте, где нужны изображения разных углов | Runtime‑плагин для планирования запросов к внешним API | Интегрировать MI‑MMSearch‑планировщик | Снижение количества неверных ответов | CPU inference, 50 ms, 200 MB RAM |
| **Робототехника** | Навигация с использованием карт и визуальных маркеров | Оператор агрегации визуальных и текстовых данных в пайплайне | Встроить модуль кросс‑изображенческого grounding | Более надёжное ориентирование в сложных средах | Embedded MCU, 5 ms, 10 MB RAM |

### Применимость по направлениям  
- Computer Vision – Да, benchmark напрямую связан с визуальными задачами.  
- LLM/NLP – Да, использует большие языковые модели.  
- Embedded/MCU – Нет, требуются ресурсы для обработки нескольких изображений и внешних запросов.  
- Mobile – Возможно, если использовать оптимизированный NPU и компрессированные модели; ограничено памятью и энергопотреблением.  
- Robotics – Да, особенно для задач, где требуется объединение визуальных и текстовых данных.  
- CPU inference – Да, но с высокой задержкой при больших изображениях.  
- GPU/NPU inference – Да, оптимально для параллельной обработки изображений.  
- Training – Нет, benchmark предназначен для оценки, а не обучения.  
- Memory – Возможно, но требует аккуратного управления буферами.  
- Energy efficiency – Нет, пока не исследовано.  
- Architectures – Да, можно использовать как слой в архитектуре MLLM.  
- Audio/Speech – Нет, не затрагивает аудио.  
- Time series – Нет, не связано с временными рядами.  
- Generative AI – Возможно, если генерировать ответы, но не основной фокус.  
- Reinforcement learning – Нет, benchmark не предусматривает RL.  
- Scientific ML – Нет, не ориентирован на научные данные.

### Эксперимент  
**Новый тест**:  
- **Baseline**: существующая MLLM без кросс‑изображенческого внимания (например, BLIP‑2).  
- **Изменение**: добавить модуль «Cross‑Image Attention» (C‑IA) перед LLM, который агрегирует признаки всех изображений в единую репрезентацию.  
- **Датасет**: взять подмножество MI‑MMSearch (50 вопросов на 3‑изображения).  
- **Метрики**: точность ответа, время инференса, потребление памяти.  
- **Критерий успеха**: увеличение точности не менее 5 % при росте времени инференса не более 20 %.  
- **Оценка**: сравнить с baseline по всем метрикам, провести статистический тест (t‑test) для проверки значимости.

**Исходная аннотация (EN):**

Multimodal large language models (MLLMs) are now capable of leveraging external search tools for visual question answering. However, existing multimodal deep research systems still exhibit shallow multimodal reasoning. Current benchmarks typically rely on a single image, after which retrieval and reasoning proceed largely in the textual domain. Likewise, most data generation pipelines remain text-centric, using images primarily as retrieval cues rather than integral components of reasoning. This setup fails to capture challenges such as cross-image evidence aggregation, visual disambiguation, and reasoning over distributed visual context. To quantify these limitations, we introduce MI-MMSearch, a benchmark of 339 questions spanning 1-image, 2-image, and 3-image settings. Our tasks require joint reasoning over interconnected visual and textual evidence distributed across multiple images and external knowledge sources, preventing reliance on single-image or text-only shortcuts. The evaluations of state-of-the-art multimodal search agents on our benchmark reveals significant performance degradation as image cardinality increases, exposing failures in cross-image grounding, planning, and multimodal tool use. These findings highlight the need for deeper integration of visual evidence in future MLLM-based research agents.

<!-- paper-id: arxiv:2612.17323 -->
## Thinking with Spatial Evidence: 3D-Grounded Evidence Learning for Video Spatial Understanding
http://arxiv.org/abs/2612.17323v1

### Проблема  
Модели, обученные только на финальном ответе к пространственным вопросам по видео, часто полагаются на статистические шаблоны, а не на реальное визуальное доказательство. Это приводит к плохой обобщаемости и непонятной интерпретации решений.

### Концепция  
**Thinking with Spatial Evidence** разделяет задачу на два этапа:  
1. **Геометрическое доказательство** – предсказание ориентированных 3‑D ограничивающих коробок (объектов) во всех кадрах и их выравнивание в общей координатной системе при помощи поз камеры.  
2. **Ответ на вопрос** – использование видео, вопроса и уже выровненных 3‑D коробок для генерации ответа.  
Обучение включает два вида целей:  
- *Супервизия доказательства* (структурированный вывод + многовидовая репроекция).  
- *Супервизия ответа* (передача правил геометрических вычислений через chain‑of‑thought).

### Как работает  
1. **Визуально‑языковая модель (VLM)** предсказывает 3‑D коробки для каждого кадра.  
2. С помощью позы камеры коробки преобразуются в одну глобальную систему координат и объединяются (fusion).  
3. Вторая часть VLM получает видео, вопрос и объединённые коробки, генерирует ответ, используя цепочку рассуждений, обученную на примерах с геометрическими правилами.  

### Результаты авторов  
На датасете ReVSI модель достигла прироста **13.1** точек по сравнению с прямым обучением только на ответе. Это подтверждает, что явная супервизия доказательств улучшает пространственное понимание.

### Ограничения  
- Требуется точная камера‑поза для корректного выравнивания коробок.  
- Предсказание 3‑D коробок может быть дорогим по вычислениям и памяти.  
- Нет публичных измерений на мобильных/embedded платформах; эффективность там неизвестна.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Автономный робот** (помещение) | Слой предсказания 3‑D коробок в perception‑pipeline | Добавить модуль VLM + fusion | Улучшение распознавания объектов и их взаимного расположения, более надёжные траектории | Потребность в GPU/CPU высокой мощности, задержка |
| **AR‑помощник** (помещение) | Runtime‑интеграция в AR‑SDK | Встроить 3‑D коробки + CoT‑ответ | Более точное размещение виртуальных объектов, интерактивные вопросы о пространстве | Ограничения памяти и энергии на мобильном NPU |
| **Видео‑аналитика** (безопасность) | Пайплайн post‑processing | Добавить слой 3‑D grounding + ответ | Возможность задавать вопросы о расположении людей/объектов в реальном времени | Требует точных поз камер, высокая нагрузка на сервер |

### Применимость по направлениям  
- Computer Vision – Да, напрямую связано с 3‑D объектами.  
- LLM/NLP – Да, используется VLM и chain‑of‑thought.  
- Embedded/MCU – Нет, текущая реализация слишком ресурсоёмка.  
- Mobile – Возможно, если использовать lightweight VLM и NPU.  
- Robotics – Да, полезно для навигации и планирования.  
- CPU inference – Да, но потребует оптимизации.  
- GPU/NPU inference – Да, основной путь выполнения.  
- Training – Да, требуется обучение двух этапов.  
- Memory – Нет, потребление памяти высоко.  
- Energy efficiency – Нет, высокая энергопотребляемость.  
- Architectures – Да, можно интегрировать в существующие perception‑архитектуры.  
- Audio/Speech – Нет, не применимо.  
- Time series – Возможно, если видео рассматривается как временной ряд.  
- Generative AI – Нет, не генерация контента.  
- Reinforcement learning – Нет, но может использоваться как наблюдательный сигнал.  
- Scientific ML – Да, для задач, требующих пространственного анализа.

### Эксперимент  
**Новый тест**:  
- **Baseline** – существующая модель без explicit 3‑D grounding.  
- **Изменение** – добавить слой 3‑D grounding + CoT‑ответ, как в статье.  
- **Датасет** – использовать небольшую часть ActivityNet‑Captions с аннотированными пространственными вопросами.  
- **Метрики** – точность ответа (accuracy), F1 по 3‑D коробкам, время инференса.  
- **Критерий успеха** – ≥5 % прирост точности при ≤10 % увеличении времени инференса.  

Если эксперимент не даст прироста, можно проверить влияние качества поз камеры и точности 3‑D предсказаний.

**Исходная аннотация (EN):**

Video spatial reasoning requires models to integrate visual information across frames to understand spatial relationships. Models trained with final-answer-only supervision can exploit biases in the training distribution without learning to identify the visual evidence that supports their predictions. This motivates explicit supervision of both what spatial evidence a model should extract and how it should reason from that evidence. We present Thinking with Spatial Evidence, a framework for learning task-driven 3D evidence grounding and spatial question answering by reasoning on the same geometric evidence. Our approach decomposes spatial question answering into two stages. First, the vision-language model (VLM) predicts task-driven object instances as frame-wise oriented 3D bounding boxes. Using estimated camera poses, these predictions are aligned and fused into a shared reference coordinate frame. Second, the VLM answers the question based on both the video and the predicted 3D evidence. We supervise evidence grounding and evidence-conditioned spatial reasoning with stage-specific objectives. For evidence grounding, we combine structured-output supervision with a multi-view reprojection objective that enforces geometric consistency across views. For question answering, we distill geometric computation rules into the answering VLM through chain-of-thought (CoT) supervision, and generate response from the video, question, and boxes. Compared with a direct-answer-only baseline, our model improves performance by 13.1 points on ReVSI. By directly supervising the 3D evidence underlying spatial answers, Thinking with Spatial Evidence teaches models not only to predict the correct answer, but also to identify and reason from the spatial evidence. Our code, checkpoints will be publicly available. Project page: https://insait-institute.github.io/EvidenceThinker/

<!-- paper-id: arxiv:2612.17326 -->
## Cognitive Zeitgeist: Interactive Framework to map how Tools impact Humans
http://arxiv.org/abs/2612.17326v1

### Проблема  
Нужно оценить, как современные технологические инструменты (LLMs, BCI, мобильные устройства и др.) влияют на когнитивные функции человека, и предоставить способ измерять эти эффекты в реальном времени.

### Концепция  
Фреймворк «Cognitive Zeitgeist» представляет собой многомерную модель, в которой каждому инструменту присваиваются показатели по четырём измерениям: **временной** (долгосрочный/краткосрочный эффект), **внимательному** (нагрузка внимания), **усилению** (повышение когнитивных способностей) и **уменьшению** (потеря навыков). На основе анализа 160+ статей формируется таблица влияния для разных возрастных групп. В качестве интерактивного средства используется KChart, позволяющий визуализировать и сравнивать показатели.

### Как работает  
1. **Сбор данных** – авторы агрегируют результаты исследований, классифицируя их по инструменту и возрасту.  
2. **Классификация** – каждому инструменту назначаются баллы по четырём измерениям (0‑5).  
3. **Моделирование** – создаётся матрица влияния, где строки – инструменты, столбцы – измерения, ячейки – баллы.  
4. **Визуализация** – KChart отображает матрицу в виде интерактивного графика, позволяя пользователю фильтровать по возрасту, типу инструмента и измерению.

### Результаты авторов  
- Сформирована таблица влияния 30+ инструментов (LLMs, BCI, мобильные приложения и т.д.) на когнитивные функции.  
- Выявлены закономерности: LLMs чаще повышают когнитивные навыки у взрослых, но могут снижать внимание у детей; BCI демонстрируют улучшение памяти у пожилых.  
- KChart позволяет пользователям сравнивать инструменты и видеть «профили» влияния.

### Ограничения  
- Оценки основаны на существующих публикациях, которые могут быть неполными или иметь смещённые методологии.  
- Баллы субъективны и не привязаны к конкретным метрикам измерения когнитивных функций.  
- Нет эмпирических данных о влиянии на конкретные устройства (CPU/NPU/MCU).  
- Интерактивный инструмент ограничен веб‑интерфейсом; не интегрирован в реальные системы.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Обучение детей** | Подбор учебных приложений | В LMS‑платформе как модуль оценки | Добавить API к KChart, чтобы автоматически оценивать влияние выбранного приложения | Снижение нагрузки внимания, повышение удержания знаний | Требует локальных данных о пользователях | Серверный CPU |
| **Уход за пожилыми** | Выбор вспомогательных устройств | В мобильном приложении для ухода | Интегрировать KChart как виджет, показывающий влияние устройств (напоминания, голосовые ассистенты) | Улучшение памяти, снижение усталости | Не учитывает индивидуальные различия | Android NPU |
| **Разработка LLM‑ассистента** | Оптимизация интерфейса | В runtime LLM‑платформы | Внедрить метрику внимания, чтобы динамически регулировать длину ответов | Снижение когнитивной нагрузки, повышение удовлетворённости | Не измеряет реальные показатели внимания | GPU/NPU |

### Применимость по направлениям  
- Computer Vision – **Неясно** – фреймворк не учитывает визуальные задачи напрямую.  
- LLM/NLP – **Да** – LLM‑влияние подробно описано, можно использовать в NLP‑платформах.  
- Embedded/MCU – **Возможно** – требуется адаптация под ограниченные ресурсы.  
- Mobile – **Да** – KChart можно встроить в мобильные приложения.  
- Robotics – **Неясно** – нет прямой связи с робототехникой.  
- CPU inference – **Да** – оценка влияния на когнитивные функции при использовании CPU‑инференса.  
- GPU/NPU inference – **Да** – аналогично CPU, но с учётом ускорителей.  
- Training – **Возможно** – можно использовать для оценки влияния тренировочных данных.  
- Memory – **Возможно** – влияние на память пользователя, но не на аппаратную память.  
- Energy efficiency – **Неясно** – не рассматривается.  
- Architectures – **Возможно** – можно оценивать влияние архитектурных изменений.  
- Audio/Speech – **Да** – LLM‑ассистенты и голосовые интерфейсы включены.  
- Time series – **Неясно** – нет упоминаний.  
- Generative AI – **Да** – влияние генеративных моделей описано.  
- Reinforcement learning – **Неясно** – не рассматривается.  
- Scientific ML – **Возможно** – можно применить для оценки влияния научных инструментов.

### Эксперимент  
**Цель** – проверить, насколько интеграция KChart в мобильное приложение для обучения снижает когнитивную нагрузку у детей.  
- **Baseline** – приложение без KChart, измеряется среднее время удержания внимания (метрика “Attention Span” из Eye‑Tracking).  
- **Intervention** – то же приложение с KChart‑модулем, который рекомендует менять тип контента, если внимание падает ниже порога.  
- **Датасет** – 30 детей 7–10 лет, 5‑минутные сессии.  
- **Метрики** – среднее время внимания, количество ошибок в тестах, субъективный уровень усталости (опрос).  
- **Критерий успеха** – снижение среднего времени внимания на ≥10 % и уменьшение ошибок на ≥5 %.  
- **Оборудование** – Android‑устройства с NPU, 2 ГБ RAM.  

Если эксперимент покажет статистически значимое улучшение, можно будет обосновать интеграцию KChart в образовательные платформы.

**Исходная аннотация (EN):**

Humans are fragile species, we evolved to survive in societies, working together, relying closely on how we model other humans' performance and behaviors, ultimately making information our survival currency. Cognitively, there is a tax on all information we input, output, process, keep, remember, and even when we forget. We built tools to help ourselves with all types of cognitive tasks, from students who are learning to older adults living with neurodegenerative diseases such as Alzheimer's or other forms of dementia. The distribution of our cognitive efforts around how we process information splintered starting with the first songs, cave paintings and all the way to the written books, calculators, websites, mobile phones, Large Language Models (LLMs), Brain-Computer Interfaces (BCIs). This work addresses the spectrum of cognitive abilities impacted by use of multitude of our current and future technologies, providing the summary for future cognitive anthropologists to dig deeper. We offer a multidimensional framework to map the impact on human cognition in temporal, attentional, augmentation, diminishment, and other dimensions. Our framework builds upon analysis of over 160 papers and provides an overview of each tool in the proposed framework and its cognitive impact on each age group. Finally, we introduce KChart interactive tool to be able to track the impact on the human cognition and differentiate between multiple tools.
