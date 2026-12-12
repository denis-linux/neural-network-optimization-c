# Research archive

<!-- paper-id: arxiv:2509.18930 -->
## Tackling GNARLy Problems: Graph Neural Algorithmic Reasoning Reimagined through Reinforcement Learning
http://arxiv.org/abs/2509.18930v4

### Проблема  
Нейронные алгоритмические модели (NAR) обучаются по‑супервизионному принципу, но часто требуют пост‑обработки, не умеют строить несколько корректных решений, плохо работают на NP‑трудных задачах и не применимы, если нет известного алгоритма‑эксперта.

### Концепция  
GNARL переосмысливает задачу как Марковский процесс принятия решений (MDP). Это позволяет использовать имитационное и усиленное обучение, а также строить решения шаг за шагом, без необходимости после‑обработки. Архитектура ориентирована на графовые задачи и может работать как с известными алгоритмами, так и без них.

### Как работает  
1. **Перевод задачи в MDP** – состояние = частично построенное решение, действие = выбор следующего шага, награда = приближение к корректному решению.  
2. **Обучение** – сначала имитационное обучение на примерах (если доступны), затем усиленное обучение с использованием награды за достижение корректного состояния.  
3. **Архитектура** – графовый нейронный слой, который обновляет представление узлов/ребер, а затем выбирает действие через политику.  
4. **Пост‑обработка** – не требуется, так как модель сама строит корректное решение.

### Результаты авторов  
- Высокий процент достижений корректных состояний на наборе CLRS‑30.  
- Для NP‑трудных задач (например, TSP, SAT) показатели сопоставимы или превосходят узконаправленные NAR‑подходы.  
- При отсутствии эксперта модель всё равно обучается, но с большей вариативностью.

### Ограничения  
- Требует значительных вычислений при обучении (RL‑потенциал).  
- Награды могут быть шумными, что приводит к нестабильности обучения.  
- Нет измерений эффективности на мобильных/встроенных платформах.

### Практическое применение  
1. **Оптимизация маршрутов в логистике (TSP)**  
   - *Встроить*: слой выбора следующего узла в графовом рантайме.  
   - *Изменить*: заменить традиционный эвристический поиск на RL‑политику.  
   - *Ожидаемый эффект*: более гибкое решение при изменении топологии, возможность адаптации к динамическим ограничениям.  
   - *Ограничения*: требуется GPU/CPU с поддержкой графовых операций; задержка может быть >10 мс.  

2. **Планирование задач в робототехнике (Graph‑based task scheduling)**  
   - *Встроить*: оператор планирования в пайплайне ROS.  
   - *Изменить*: заменить статический граф планировщика на RL‑политику.  
   - *Ожидаемый эффект*: адаптивное распределение ресурсов в реальном времени.  
   - *Ограничения*: потребность в быстром инференсе; возможна необходимость оптимизации модели для ARM‑CPU.  

3. **Обнаружение аномалий в сетевых графах**  
   - *Встроить*: слой оценки состояния в системе мониторинга.  
   - *Изменить*: добавить RL‑политику для выбора следующего узла для проверки.  
   - *Ожидаемый эффект*: более точное выявление аномалий без ручного пост‑обработки.  
   - *Ограничения*: требуется достаточный объём графовых данных для обучения.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Модель ориентирована на графы, не на пиксели. |
| LLM/NLP | Возможно | Можно применить к графовым структурам текста, но не доказано. |
| Embedded/MCU | Нет | Требует больших вычислений, не подходит для MCU. |
| Mobile | Нет | Требует GPU/CPU с графовыми ускорителями. |
| Robotics | Да | Планирование задач в графах соответствует требованиям. |
| CPU inference | Да | Можно запускать на CPU с графовыми библиотеками. |
| GPU/NPU inference | Да | Оптимально для графовых операций. |
| Training | Да | Требуется обучение, но возможно на GPU. |
| Memory | Нет | Модель может быть большой, требует памяти >512 MB. |
| Energy efficiency | Нет | RL‑обучение и инференс энергозатратны. |
| Architectures | Да | Архитектура гибкая, может быть адаптирована. |
| Audio/Speech | Нет | Не соответствует графовым задачам. |
| Time series | Возможно | Можно построить граф из временных зависимостей, но не подтверждено. |
| Generative AI | Нет | Не генерирует контент, а решает задачи. |
| Reinforcement learning | Да | Основано на RL. |
| Scientific ML | Возможно | Может применяться к графовым моделям в науке, но не доказано. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – классический NAR‑модель (супервизионное обучение) на задаче 3‑D‑построения графа.  
- **Изменение** – применить GNARL с RL‑обучением без эксперта.  
- **Датасет** – синтетический набор графов размером 50–200 узлов, генерируемый случайным образом.  
- **Метрики** – точность корректного решения (процент достижений), среднее время инференса, количество шагов до завершения.  
- **Критерий успеха** – GNARL достигает ≥90 % корректных решений при не более чем 10 % увеличении времени инференса по сравнению с baseline.  

Если эксперимент не даст улучшений, это укажет на необходимость более тонкой настройки наград или архитектуры.

**Исходная аннотация (EN):**

Neural algorithmic reasoning (NAR) is a paradigm that trains neural networks to execute classic algorithms by supervised learning. Despite its successes, important limitations remain: inability to construct valid solutions without post-processing and to reason about multiple correct ones, poor performance on combinatorial NP-hard problems, and inapplicability to problems for which strong algorithms are not yet known. To address these limitations, we reframe the problem of learning algorithm trajectories as a Markov decision process, which imposes structure on the solution construction procedure and unlocks the powerful tools of imitation and reinforcement learning (RL). We propose the GNARL framework, encompassing the methodology to translate problem formulations from NAR to RL and a learning architecture suitable for a wide range of graph-based problems. We achieve high rates of reaching correct states on several CLRS-30 problems and performance matching or exceeding much narrower NAR approaches for NP-hard problems. Remarkably, GNARL remains applicable when no expert algorithm is available, though reward-driven learning can exhibit greater variability than direct supervision.

<!-- paper-id: arxiv:2612.15995 -->
## On the Robustness of Small Language Models for Smishing Detection Against Adversarial Text Perturbations
http://arxiv.org/abs/2612.15995v1

### Проблема  
SMS‑phishing (smishing) становится всё более распространённым, а защита на устройстве требует небольших моделей. Однако малые языковые модели (SLM) плохо изучены в контексте устойчивости к реальным текстовым искажениям, которые могут использовать злоумышленники для обхода детекторов.

### Концепция  
Оценка устойчивости 6 открытых SLM (3–10 B параметров) к четырём типам текстовых искажений (символьные, словесные, предложенческие, многоуровневые) с сохранением семантической близости. Используются четыре конфигурации подсказок, меняющие роль модели и формат вывода.

### Как работает  
1. **Подготовка корпуса** – 2 107 SMS‑сообщений, сбалансированное по классам.  
2. **Пайплайн искажений** – генерация вариантов, отбрасываемых по порогу схожести.  
3. **Тестирование** – каждое искажение подаётся модели в каждой из четырёх подсказок.  
4. **Анализ** – измеряется процент успешных обходов, изменение меток и качество объяснений.

### Результаты авторов  
- **Успех обхода**: наибольший процент – при предложенческих перефразах.  
- **Негативные искажения**: символьные изменения чаще приводят к ложным срабатываниям (правильные сообщения помечаются как smishing).  
- **Стабильность**: метки обычно не меняются при смене подсказки, но добавление объяснений или экспертного фрейминга может изменить результат.  
- **Объяснения**: при корректных предсказаниях объяснения более похожи между чистыми и искажёнными версиями, чем между несвязными сообщениями.

### Ограничения  
- Нет измерений на реальных мобильных устройствах (ARM, NPU).  
- Оценка ограничена только семантической схожестью, без анализа конкретных атак.  
- Не исследованы влияния размера модели на энергоэффективность и задержку.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Фильтрация входящих SMS** | Слой предобработки на мобильном NPU | Добавить SLM‑детектор в pipeline перед обычным фильтром | Уменьшение количества smishing‑сообщений, сохранение точности | Требует 3–10 B параметров → возможно только на более мощных NPU |
| **Проверка безопасности в мессенджерах** | Runtime‑плагин для Android | Интегрировать модель как сервис, вызываемый при открытии сообщения | Быстрая реакция на подозрительные тексты, снижение фальсификаций | Задержка и потребление памяти могут быть критичны для слабых устройств |
| **Обучение персонализированных моделей** | Backend‑обучение | Использовать pipeline искажений для data‑augmentation | Улучшение устойчивости к локальным языковым особенностям | Требует дополнительного времени обучения и ресурсов |

### Применимость по направлениям  
- Computer Vision – Нет (модель не предназначена для изображений).  
- LLM/NLP – Да (основная область).  
- Embedded/MCU – Нет (модель слишком тяжёлая).  
- Mobile – Возможно (только на NPU/ARM с достаточной памятью).  
- Robotics – Нет (не связано с текстом).  
- CPU inference – Да (можно запускать на CPU, но медленно).  
- GPU/NPU inference – Да (оптимально).  
- Training – Да (pipeline можно использовать для augmentation).  
- Memory – Нет (потребность в 3–10 B параметров).  
- Energy efficiency – Нет (не доказана).  
- Architectures – Да (подход применим к любой архитектуре).  
- Audio/Speech – Нет (текстовый контекст).  
- Time series – Нет.  
- Generative AI – Возможно (модель может генерировать объяснения).  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – точность модели на чистых SMS.  
- **Изменение** – добавить в pipeline «словарный шум» (замена слов синонимами из ограниченного словаря).  
- **Датасет** – 500 SMS из тестовой выборки, дополнительно сгенерированных 500 искажённых.  
- **Метрика** – F1‑score и процент ложных срабатываний.  
- **Критерий успеха** – снижение F1 ниже 0.85 или рост ложных срабатываний более чем на 10 % по сравнению с baseline.  

Такой эксперимент позволит оценить, насколько модель устойчива к типичным ошибкам ввода, которые встречаются в реальных мобильных приложениях.

**Исходная аннотация (EN):**

Small language models (SLMs) are promising for on-device smishing (SMS phishing) detection, yet their robustness to realistic text perturbations remains understudied. We evaluate six open-weight, instruction-tuned SLMs (3-10B parameters) on a near-balanced corpus of 2,107 SMS messages, examining prediction robustness, prompt-configuration sensitivity, and explanation reliability. Our black-box framework applies character-, word-, sentence-, and multi-level perturbations, retaining only variants that satisfy a semantic-similarity threshold. We evaluate each model under four prompt configurations varying role framing and output mode. Our results reveal attack-specific failure modes. Among retained variants, sentence-level paraphrasing yields the highest observed evasion rate, whereas character-level perturbations primarily cause legitimate messages to be misclassified as smishing, which is a failure mode not captured by attack success rate alone. Predictions are generally stable across prompt configurations, but requesting explanations or adding expert framing can alter labels, with model-dependent and sometimes opposing effects. For one model, rationale generation itself depends on prompt framing. When both clean and perturbed predictions are correct, rationales for true clean-perturbed pairs are more similar than rationales for unrelated clean messages with the same predicted label, indicating that explanations retain message-specific information. Overall, the robustness of SLM-based smishing detection depends on both perturbation type and prompt configuration, with substantial variation across models. We release our perturbation pipeline, prompt templates, and evaluation code to support reproducibility.
