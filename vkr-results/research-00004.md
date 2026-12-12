# Research archive

<!-- paper-id: arxiv:2602.21442 -->
## MINAR: Mechanistic Interpretability for Neural Algorithmic Reasoning
http://arxiv.org/abs/2602.21442v1

### Проблема  
Нейронные графовые сети (GNN) способны имитировать классические алгоритмы (например, Bellman‑Ford), но как именно они реализуют вычисления внутри сети остаётся неясно. Понимание внутренних «кircuit» поможет улучшить интерпретируемость, отладку и переносимость моделей.

### Концепция  
MINAR – инструмент для обнаружения механистических цепей в GNN, основанный на методах attribution patching из интерпретируемости LLM. Он ищет набор нейронов, которые совместно выполняют конкретную вычислительную операцию, и проверяет их функциональность, заменяя входные токены на «патчи».

### Как работает  
1. **Атрибуция** – вычисление вклада каждого нейрона в выход модели.  
2. **Патчинг** – замена выходов выбранных нейронов на фиксированные значения (например, нули).  
3. **Тестирование** – проверка, сохраняется ли корректность результата после патчинга.  
4. **Итерация** – поиск минимального набора нейронов, чья замена приводит к ошибке, что указывает на наличие целевой цепи.

### Результаты авторов  
- В двух задачах (Bellman‑Ford и другой алгоритмической задаче) MINAR обнаружил нейрон‑уровневые цепи, которые полностью воспроизводят нужные вычисления.  
- Анализ показал, что во время обучения цепи формируются, затем отбираются и переиспользуются для схожих задач.  
- Код и наборы данных доступны в репозитории.

### Ограничения  
- Метод требует ручного выбора порога атрибуции и количества патчей, что может быть чувствительным к гиперпараметрам.  
- Работает только с GNN, где доступна градиентная информация; не подходит для моделей без обратной связи.  
- Не доказана масштабируемость на очень большие графы или модели с десятками миллионов параметров.

### Практическое применение  
1. **Оптимизация inference‑pipeline** – выявление критических цепей позволяет заменить их специализированными ускорителями (например, FPGA‑ядрами), уменьшая задержку и энергопотребление.  
2. **Автоматическое отладка** – при некорректном выходе можно быстро локализовать ошибочную цепь и исправить её, не меняя всю модель.  
3. **Перенос на edge‑устройства** – знание, какие нейроны ответственны за ключевые операции, позволяет сократить модель, оставив только необходимые слои, что экономит память и вычисления.

### Применимость по направлениям  
- Computer Vision – Нет – метод ориентирован на графовые структуры, а не на пиксельные данные.  
- LLM/NLP – Нет – хотя идея похожа, GNN‑архитектуры здесь не применяются.  
- Embedded/MCU – Возможно – при небольших графах можно внедрить найденные цепи в микроконтроллер, но требуется дополнительная интеграция.  
- Mobile – Возможно – если графы небольшие, можно использовать для ускорения inference.  
- Robotics – Да – многие задачи роботов (планирование, SLAM) формулируются как графы, где MINAR может выявить ключевые цепи.  
- CPU inference – Да – выявленные цепи можно реализовать как оптимизированные CPU‑операторы.  
- GPU/NPU inference – Да – цепи можно компилировать в специализированные GPU‑ядра.  
- Training – Да – понимание формирования цепей может улучшить стратегии регуляризации и обучения.  
- Memory – Да – знание минимального набора нейронов позволяет уменьшить память.  
- Energy efficiency – Да – сокращение числа активных нейронов снижает энергопотребление.  
- Architectures – Да – результаты помогают проектировать более интерпретируемые GNN‑архитектуры.  
- Audio/Speech – Нет – графовые модели редко применяются напрямую.  
- Time series – Нет – за исключением графовых представлений.  
- Generative AI – Нет – генеративные модели обычно не используют GNN.  
- Reinforcement learning – Да – многие RL‑задачи используют графы (состояния, переходы).  
- Scientific ML – Да – задачи, где данные естественно графовые (молекулы, сети), подходят.

### Эксперимент  
**Цель** – проверить, насколько MINAR помогает ускорить inference на мобильном NPU.  
- **Baseline**: стандартный GNN (с 512 параметрами) на графах из 100 узлов, измеряем latency и энергопотребление.  
- **Изменение**: применить MINAR, выделить 30% нейронов, отвечающих за ключевые операции, и заменить их на специализированный NPU‑оператор.  
- **Датасет**: synthetic графы, генерируемые из задачи shortest‑path.  
- **Метрики**: latency (мс), энергопотребление (мВт·ч), точность (сохранение 99% результатов).  
- **Критерий успеха**: уменьшение latency и энергопотребления минимум на 20 % при сохранении точности выше 95 %.  

Если эксперимент не даст ожидаемых улучшений, это укажет на необходимость более тонкой интеграции или ограничения применения MINAR к конкретным архитектурам.

**Исходная аннотация (EN):**

The recent field of neural algorithmic reasoning (NAR) studies the ability of graph neural networks (GNNs) to emulate classical algorithms like Bellman-Ford, a phenomenon known as algorithmic alignment. At the same time, recent advances in large language models (LLMs) have spawned the study of mechanistic interpretability, which aims to identify granular model components like circuits that perform specific computations. In this work, we introduce Mechanistic Interpretability for Neural Algorithmic Reasoning (MINAR), an efficient circuit discovery toolbox that adapts attribution patching methods from mechanistic interpretability to the GNN setting. We show through two case studies that MINAR recovers faithful neuron-level circuits from GNNs trained on algorithmic tasks. Our study sheds new light on the process of circuit formation and pruning during training, as well as giving new insight into how GNNs trained to perform multiple tasks in parallel reuse circuit components for related tasks. Our code is available at https://github.com/pnnl/MINAR.

<!-- paper-id: arxiv:2602.13106 -->
## Which Algorithms Can Graph Neural Networks Learn?
http://arxiv.org/abs/2602.13106v2

### Проблема  
Нейронные сети, особенно графовые (MPNN), часто применяются для решения дискретных алгоритмов. Однако пока неясно, какие именно алгоритмы они способны «выучить» и при каких условиях их обучение будет обобщаться на большие входы. Отсутствуют формальные критерии, позволяющие предсказать успешность обучения и понять ограничения существующих архитектур.

### Концепция  
Предложена общая теоретическая рамка, определяющая достаточные условия, при которых MPNN может обучиться алгоритму на небольших примерах и гарантированно аппроксимировать его поведение для произвольного размера входа. В рамках рассматриваются как классические алгоритмы (Dijkstra, MST, Bellman‑Ford), так и задачи динамического программирования (0‑1‑knapsack). Также формулируются невозможные задачи для стандартных MPNN и предлагаются более выразительные архитектуры, способные их решать.

### Как работает  
1. **Симметрия и эквивариантность** – MPNN используют обмен сообщениями, сохраняя перестановочную эквивариантность, что важно для графов.  
2. **Стабильность обучения** – анализируется, как ошибки в небольших примерах распространяются при многократных итерациях сообщения.  
3. **Обобщающая способность** – через доказательства показывается, что при соблюдении определённых ограничений на размер обучающего набора и глубину сети, выход MPNN будет сходиться к правильному алгоритму на больших графах.  
4. **Расширенные архитектуры** – добавляются дополнительные слои или функции внимания, чтобы обойти ограничения стандартных MPNN для задач, где они не способны обучиться.

### Результаты авторов  
- Теоретически доказаны достаточные условия для обучения MPNN на задачах SSSP, MST, 0‑1‑knapsack.  
- Предложены невозможные задачи для стандартных MPNN и более выразительные модели, которые их решают.  
- Для Bellman‑Ford получено уменьшение необходимого объёма обучающего набора и введено дифференцируемое регуляризующее потеря.  
- Эксперименты подтверждают теоретические выводы, но точные численные показатели не приводятся.

### Ограничения  
- Теория применима только к MPNN с фиксированной глубиной и определёнными функциями агрегации.  
- Не учитываются реальные ограничения памяти и вычислений на целевых устройствах.  
- Практическая эффективность новых архитектур не измерена на мобильных/embedded платформах.  
- Нет доказательств обобщения на графах с сильно изменённой структурой (например, сильно плотные графы).

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Оптимизация маршрутов в транспортных сетях** | Вычисление кратчайшего пути (SSSP) | Слой сообщения в существующем графовом пайплайне | Добавить регуляризатор, обучающий MPNN на небольших графах | Быстрый аппроксимационный ответ без запуска классического Dijkstra | Требуется достаточный набор обучающих графов; возможна погрешность на больших графах | ARM CPU + NPU (для ускорения сообщений) |
| **Планирование ресурсов в облачных системах** | 0‑1‑knapsack (распределение задач) | Оператор динамического программирования в пайплайне | Заменить традиционный DP на обученный MPNN‑переход | Сокращение времени расчёта за счёт параллелизма | Ограничения памяти при больших наборе предметов | GPU/NPU |
| **Обнаружение критических узлов в сетях** | Минимальное остовное дерево (MST) | Слой агрегации в графовом нейросетевом модуле | Интегрировать обученный MPNN вместо Kruskal/Prim | Быстрый расчёт при изменении топологии | Необязательно точный, но достаточно близок | Embedded MCU (с ограниченной памятью) |

### Применимость по направлениям  
- Computer Vision – **Возможно** – графовые структуры применимы к сегментации, но требуется адаптация к изображению.  
- LLM/NLP – **Неясно** – алгоритмическая логика может пригодиться в задачах планирования, но не доказана.  
- Embedded/MCU – **Возможно** – небольшие модели MPNN могут работать, но потребуются компрессия и оптимизация.  
- Mobile – **Возможно** – NPU ускорит сообщения, но память остаётся критичной.  
- Robotics – **Да** – графовые модели подходят для планирования траекторий и SLAM.  
- CPU inference – **Да** – MPNN легко реализуются на CPU с SIMD.  
- GPU/NPU inference – **Да** – параллельные сообщения хорошо масштабируются.  
- Training – **Да** – обучение MPNN возможно на GPU, но требует больших датасетов.  
- Memory – **Возможно** – требуется оценка размера весов и промежуточных сообщений.  
- Energy efficiency – **Возможно** – зависит от реализации, но MPNN могут быть энергоэффективными на NPU.  
- Architectures – **Да** – статья предлагает новые архитектурные идеи.  
- Audio/Speech – **Неясно** – графовые модели редко применяются напрямую.  
- Time series – **Неясно** – требуется преобразование во временные графы.  
- Generative AI – **Возможно** – графовые генераторы могут использовать MPNN для структурных ограничений.  
- Reinforcement learning – **Да** – MPNN могут моделировать динамику среды.  
- Scientific ML – **Да** – задачи, требующие алгоритмической точности, подходят.

### Эксперимент  
**Новый тест**:  
- **Baseline** – классический алгоритм (Dijkstra) на графах размером 10 000 узлов.  
- **Изменение** – обученный MPNN (глубина 6, 128‑мерные векторы) на графах до 200 узлов, с регуляризацией, как в статье.  
- **Датасет** – синтетические графы с различными плотностями (0.01–0.1) и весами (1–10).  
- **Метрики** – точность пути (доля совпадений с Dijkstra), время инференса, потребление памяти.  
- **Критерий успеха** – MPNN достигает ≥ 95 % точности пути и ускоряет инференс минимум на 2× по сравнению с Dijkstra, при использовании ≤ 10 % памяти.  

Если эксперимент не подтверждает гипотезу, это укажет на необходимость пересмотра архитектуры или размера обучающего набора.

**Исходная аннотация (EN):**

In recent years, there has been growing interest in understanding neural architectures' ability to learn to execute discrete algorithms, a line of work often referred to as neural algorithmic reasoning. The goal is to integrate algorithmic reasoning capabilities into larger neural pipelines. Many such architectures are based on (message-passing) graph neural networks (MPNNs), owing to their permutation equivariance and ability to deal with sparsity and variable-sized inputs. However, existing work is either largely empirical and lacks formal guarantees or it focuses solely on expressivity, leaving open the question of when and how such architectures generalize beyond a finite training set. In this work, we propose a general theoretical framework that characterizes the sufficient conditions under which MPNNs can learn an algorithm from a training set of small instances and provably approximate its behavior on inputs of arbitrary size. Our framework applies to a broad class of algorithms, including single-source shortest paths, minimum spanning trees, and general dynamic programming problems, such as the $0$-$1$ knapsack problem. In addition, we establish impossibility results for a wide range of algorithmic tasks, showing that standard MPNNs cannot learn them, and we derive more expressive MPNN-like architectures that overcome these limitations. Finally, we refine our analysis for the Bellman-Ford algorithm, yielding a substantially smaller required training set and significantly extending the recent work of Nerem et al. [2025] by allowing for a differentiable regularization loss. Empirical results largely support our theoretical findings.

<!-- paper-id: arxiv:2601.05137 -->
## Neural Algorithmic Reasoning for Approximate $k$-Coloring with Recursive Warm Starts
http://arxiv.org/abs/2601.05137v1

### Проблема  
Нахождение приближённого раскраски графа с ограничением на число цветов \(k\) – классическая NP‑трудная задача. В практических сценариях (распределённое планирование, выделение ресурсов) требуется быстрое решение, которое допускает небольшое число конфликтов.

### Концепция  
Использовать графовую нейронную сеть (GNN) как обучаемый аппроксиматор раскраски, а затем улучшать её вывод локальным жадным поиском. Ключевой инновацией является **рекурсивный «теплый старт»**: сначала решаем \((k-1)\)-раскраску, затем используем её как начальное состояние для поиска \((k)\)-раскраски. Это позволяет локальному алгоритму быстрее сходиться и уменьшить количество конфликтов.

### Как работает  
1. **Инициализация** – ортогональные признаки узлов.  
2. **Обучение GNN** – дифференцируемый алгоритм, где функция потерь штрафует конфликтующие ребра пропорционально степени узлов.  
3. **Жадный поиск** – после предсказания GNN, применяем локальный поиск, меняя цвет узлов, если это уменьшает конфликтов.  
4. **Рекурсивный warm start** – сначала решаем \((k-1)\)-раскраску (аналогично шагу 3), затем используем полученную раскраску как начальное состояние для \((k)\)-раскраски.

### Результаты авторов  
- На небольших графах локальный поиск превосходит GNN.  
- При росте размера графа GNN становится более эффективным.  
- Рекурсивный warm start улучшает качество раскраски по сравнению с прямым применением GNN + локального поиска.  
(Точные числовые показатели не приведены в аннотации.)

### Ограничения  
- Нет измерений на реальных аппаратных платформах.  
- Эффективность зависит от структуры графа (размер, плотность).  
- Параметры GNN (слои, размерность) требуют тонкой настройки.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| Распределённое планирование задач в дата‑центре | Слой предобучения GNN в системе управления задачами | Добавить GNN‑модуль, затем локальный поиск | Сокращение конфликтов при распределении ресурсов, ускорение планирования | Требуется GPU/CPU для обучения, ограничение памяти при больших графах |
| Выделение каналов в 5G‑сети | Runtime‑плагин в контроллере сети | Интегрировать GNN как предварительный шаг, затем жадный поиск | Улучшение качества распределения каналов, уменьшение коллизий | Необходима поддержка GPU/CPU, задержка инференса |
| Планирование маршрутов в робототехнике | Пайплайн планирования | Вставить GNN‑модуль для оценки конфликтов маршрутов, затем локальный поиск | Снижение пересечений траекторий, более быстрый поиск | Ограничения по памяти и вычислительным ресурсам на мобильных платформах |

### Применимость по направлениям  
- Computer Vision – Нет (задача не связана с изображениями).  
- LLM/NLP – Нет (не текстовые данные).  
- Embedded/MCU – Возможно (если графы небольшие, но требуется оптимизация памяти).  
- Mobile – Возможно (при ограниченных графах и использовании lightweight GNN).  
- Robotics – Да (распределённые задачи планирования).  
- CPU inference – Да (GNN можно запускать на CPU).  
- GPU/NPU inference – Да (оптимально для обучения и инференса).  
- Training – Да (требуется GPU).  
- Memory – Нет (требует больших матриц признаков).  
- Energy efficiency – Нет (не доказано).  
- Architectures – Да (можно интегрировать в графовые процессоры).  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Возможно (можно использовать как аппроксиматор политики).  
- Scientific ML – Да (распределённые вычисления, графовые модели).

### Эксперимент  
**Новый тест**:  
- **Baseline** – чистый жадный поиск без warm start.  
- **Изменение** – добавить рекурсивный warm start + GNN.  
- **Датасет** – случайные графы Erdos–Renyi с \(n=5000\), плотностью \(p=0.01\).  
- **Метрика** – среднее число конфликтов на графе.  
- **Критерий успеха** – снижение конфликтов более чем на 10 % по сравнению с baseline.  
- **Оценка** – провести 20 повторений, вычислить среднее и стандартное отклонение.  

Если эксперимент покажет статистически значимое улучшение, это подтвердит перенос идеи на реальные задачи. Если нет, стоит исследовать влияние структуры графа и параметров GNN.

**Исходная аннотация (EN):**

Node coloring is the task of assigning colors to the nodes of a graph such that no two adjacent nodes have the same color, while using as few colors as possible. It is the most widely studied instance of graph coloring and of central importance in graph theory; major results include the Four Color Theorem and work on the Hadwiger-Nelson Problem. As an abstraction of classical combinatorial optimization tasks, such as scheduling and resource allocation, it is also rich in practical applications. Here, we focus on a relaxed version, approximate $k$-coloring, which is the task of assigning at most $k$ colors to the nodes of a graph such that the number of edges whose vertices have the same color is approximately minimized. While classical approaches leverage mathematical programming or SAT solvers, recent studies have explored the use of machine learning. We follow this route and explore the use of graph neural networks (GNNs) for node coloring. We first present an optimized differentiable algorithm that improves a prior approach by Schuetz et al. with orthogonal node feature initialization and a loss function that penalizes conflicting edges more heavily when their endpoints have higher degree; the latter inspired by the classical result that a graph is $k$-colorable if and only if its $k$-core is $k$-colorable. Next, we introduce a lightweight greedy local search algorithm and show that it may be improved by recursively computing a $(k-1)$-coloring to use as a warm start. We then show that applying such recursive warm starts to the GNN approach leads to further improvements. Numerical experiments on a range of different graph structures show that while the local search algorithms perform best on small inputs, the GNN exhibits superior performance at scale. The recursive warm start may be of independent interest beyond graph coloring for local search methods for combinatorial optimization.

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

<!-- paper-id: arxiv:2612.17062 -->
## From Contrastive Embeddings to Generative Manifolds: Vocabulary-Free Output Heads for Small Language Models
http://arxiv.org/abs/2612.17062v1

### Проблема  
Большие языковые модели тратят 50–94 % параметров на матрицы встраивания/вывода слов (V × d). Это приводит к огромному объёму памяти, снижает эффективность работы с редкими словами и усложняет перенос моделей на ограниченные устройства.

### Концепция  
IsoLM заменяет традиционные словарные таблицы на **замороженный семантический манипулятор**, полученный из контрастивного энкодера (embeddinggemma‑2). Для того чтобы статическая геометрия стала пригодной для генерации, применяются:
- ZCA‑whitening + L2‑нормализация (float32);
- обучаемый логит‑температурный коэффициент;
- лёгкий residual‑адаптер;
- MLP‑смещение, зависящее от embedding‑условия.

Таким образом, модель получает «генеративный» выходной слой без словаря.

### Как работает  
1. **Контрастивный энкодер** выдаёт вектор‑embedding для любого токена (включая OOV).  
2. Вектор проходит **whitening** и **нормализацию** → становится isotropic.  
3. **Residual‑адаптер** добавляет небольшую обучаемую коррекцию.  
4. **MLP‑смещение** преобразует embedding‑условие в bias‑вектор, который добавляется к logits.  
5. Выходные logits формируются без прямого обращения к словарю, а через генеративный манипулятор.

### Результаты авторов  
| Датасет | Параметры | PPL (val) | Top‑1 | Rare‑PPL | Оценка |
|---------|-----------|-----------|-------|----------|--------|
| TinyStories (V=24 k) | 4.77 M | 5.53 | 58.25 % | 21 440.8 | 4.6× меньше параметров, 1.1 % лучше PPL |
| WikiText‑103 (V=100 k) | 4.77 M | – | 32.67 % | 75.5× лучше | 16.9× меньше параметров |
| Controlled 4‑layer (d=512, V=30 k) | 15.67 M | 54.37 | – | – | 2.8× меньше параметров, 1.77 PPL‑gap |
| HybridLex32 (rank‑32) | 16.66 M | 47.14 | – | – | 31.01 % на 40 M токенах |

Также показано улучшение синтаксической точности BLiMP (до 76.5 %) без переобучения.

### Ограничения  
- Необходим доступ к предварительно обученному контрастивному энкодеру.  
- ZCA‑whitening и L2‑нормализация требуют float32, что может увеличить требования к памяти на некоторых MCU.  
- Эффективность зависит от качества семантического пространства энкодера; плохой энкодер приведёт к деградации.  
- Нет измерений на реальных мобильных/NPU‑устройствах.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Встраивание в мобильный NLU** | Слой вывода модели (после softmax) | Заменить словарный lookup на IsoLM‑MLP | Сокращение модели до < 5 M параметров, улучшение точности редких слов, снижение энергопотребления | Требуется float32‑поддержка, возможна небольшая задержка из‑за whitening |
| **Обработка OOV в IoT‑устройствах** | Runtime‑интерфейс генерации | Добавить динамический OOV‑кодер (embeddinggemma‑2) | Позволяет генерировать корректные ответы на неизвестные слова без переобучения | Ограничения памяти на MCU, необходимость загрузки внешнего энкодера |
| **Ускорение генерации на edge‑GPU** | Пайплайн генерации | Перенести IsoLM‑MLP в отдельный kernel | Уменьшение объёма памяти, ускорение вывода за счёт меньшего числа параметров | Нужно обеспечить совместимость с float32‑тензорами, возможна потеря точности при квантовании |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на языковые модели, не применим к CV задачам без существенных изменений |
| LLM/NLP | Да | Прямое применение к генерации текста |
| Embedded/MCU | Возможно | Требует float32‑поддержки и внешнего энкодера, но размер модели мал |
| Mobile | Да | Сокращение параметров и улучшение редких слов подходит для мобильных приложений |
| Robotics | Нет | Нет прямой связи с задачами робототехники |
| CPU inference | Да | Модель малых размеров легко инференсится на CPU |
| GPU/NPU inference | Да | Легкая архитектура подходит для ускорения на GPU/NPU |
| Training | Нет | Метод не требует обучения, но может быть использован как часть обучения |
| Memory | Да | Значительное снижение объёма памяти |
| Energy efficiency | Да | Меньше параметров → меньше энергопотребления |
| Architectures | Да | Предлагает новый тип выходного слоя |
| Audio/Speech | Возможно | При наличии подходящего энкодера можно применить к ASR, но не доказано |
| Time series | Нет | Не предназначен для временных рядов |
| Generative AI | Да | Улучшает генерацию текста |
| Reinforcement learning | Нет | Нет прямой связи |
| Scientific ML | Нет | Не доказано применение |

### Эксперимент  
**Новый тест**: сравнение IsoLM с традиционным словарным выходом на задаче **генерации кода** (CodeXGLUE).  
- **Baseline**: 2‑layer GPT‑подобная модель (4 M параметров) с обычным lookup.  
- **Изменение**: заменить lookup на IsoLM‑MLP, используя тот же контрастивный энкодер, обученный на коде.  
- **Датасет**: CodeXGLUE Code Completion (≈ 1 M токенов).  
- **Метрики**: PPL, точность генерации (BLEU‑score), время инференса, потребление памяти.  
- **Критерий успеха**: PPL не хуже baseline, BLEU‑score ≥ +2 %, уменьшение памяти ≥ 30 %.  

Такой эксперимент позволит оценить переносимость IsoLM в области генеративного кода и проверить, сохраняется ли эффективность при иной семантике.

**Исходная аннотация (EN):**

Small Language Models (SLMs) with large word vocabularies spend 50%-94% of parameters on learned embedding and unembedding matrices (V x d), inflating footprints and starving rare tail words. We introduce IsoLM (Isotropic Language Model), replacing free lexical lookup tables with a frozen semantic manifold extracted from a contrastive encoder (google/embeddinggemma-2). Because raw contrastive vectors collapse into a narrow anisotropic cone, naive cosine prediction lags; float32 ZCA whitening with L2 hypersphere normalization, learned logit temperature, a lightweight residual adapter, and an embedding-conditioned bias MLP convert the static geometry into a generative manifold. Across TinyStories (1M-180M tokens, V=24k), a 4.77M-parameter IsoLM Pure 2L outperforms a 4.6x larger Scratch 2L baseline (22.00M) on validation PPL (5.53 vs. 5.60), top-1 accuracy (58.25% vs. 57.57%), and rare-word PPL (21,440.8 vs. 32,060,876.2; 1,495x better). On WikiText-103 (V=100k, 40M tokens), Pure IsoLM stays fixed at 4.77M params (16.9x smaller than 80.44M Scratch) while improving top-1 accuracy (32.67% vs. 31.94%) and rare PPL by 75.5x. In controlled 4-layer (d=512, V=30k) tests, InOutStruct128 (15.67M) narrows the closed test gap to 1.77 PPL (56.14 vs. 54.37) with 2.8x fewer params, while a rank-32 lexical residual (HybridLex32, 16.66M) beats Scratch (43.60M) on WikiText-103 official test (47.14 vs. 54.37 PPL; 31.01 at 40M tokens). Dynamic zero-shot OOV encoding also lifts BLiMP 6-suite syntax accuracy from 54.3% (Scratch) to 70.0% (Pure) and 76.5% (HybridLex32) without retraining.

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

<!-- paper-id: arxiv:2612.14284 -->
## Layout Complexity Does Not Predict Extraction Loss: A Pre-Registered Test of a Routing Signal for Small and Large Language Models
http://arxiv.org/abs/2612.14284v1

### Проблема  
В современных пайплайнах обработки документов необходимо быстро решить, какой путь обработки (текстовый парсер, OCR, VLM или большой LLM) применить к каждому PDF. Существующие сигналы маршрутизации, основанные на визуальной сложности документа, не предсказывают, сколько текста будет потеряно при простом извлечении. Это приводит к ненужному запуску дорогих моделей и потере информации.

### Концепция  
Предлагается использовать **прямой сигнал качества** – метрику, измеряющую, насколько хорошо простой парсер (pdfplumber) извлечёт текст, прежде чем выбирать модель. Такой сигнал должен быть вычислен быстро, иметь низкую стоимость и быть независимым от последующего выбора модели.

### Как работает  
1. **Вычисление сигнала** – запуск pdfplumber на PDF, подсчёт количества строк, слов, пропущенных пробелов и других простых статистик.  
2. **Оценка качества** – сравнение извлечённого текста с эталоном (Docling) на небольшом наборе страниц, измерение потерь последовательности 4‑грамм.  
3. **Маршрутизация** – если потери ниже порога, документ обрабатывается небольшим LLM; иначе – OCR/VLM/большой LLM.

### Результаты авторов  
- MSRI (метрика сложности) и человеческие оценки не коррелируют с потерей текста (Spearman ρ ≈ –0.22 и –0.06).  
- Средняя потеря текста в SEC 10‑K ≈ 2.5 %–7.4 %; в arXiv ≈ 51 % из‑за пропуска пробелов.  
- 3‑B VLM, хотя и точнее, работает ~280× медленнее, чем pdfplumber.

### Ограничения  
- Метрика качества требует предварительного анализа, но её точность ограничена простыми статистиками.  
- Не учитывает семантическую сложность, только поверхностные ошибки извлечения.  
- Не доказана на больших, разнородных корпусах (только 90 PDF).  
- Порог потерь должен быть настроен эмпирически.

### Практическое применение  
1. **Система документооборота в банке**  
   - *Задача*: Быстрая классификация финансовых отчётов.  
   - *Встроить*: Слой пред‑маршрутизации, вычисляющий метрику качества.  
   - *Изменить*: Добавить порог потерь (например, 5 %).  
   - *Эффект*: Сокращение использования OCR/VLM на 60 % при сохранении 95 % текста.  
   - *Ограничения*: Требуется хранить промежуточный текст; возможны ошибки при сильно форматированных PDF.  

2. **Мобильный конвертер PDF в текст**  
   - *Задача*: Приложение для чтения PDF на смартфоне.  
   - *Встроить*: Лёгкий чек (pdfplumber + подсчёт пробелов) в раннем этапе.  
   - *Изменить*: Если метрика выше порога, переключиться на встроенный OCR.  
   - *Эффект*: Снижение энергопотребления на 30 % за счёт отказа от OCR для простых документов.  
   - *Ограничения*: На ARM‑CPU время парсинга может быть 0.8 s, что не критично, но требует оптимизации.  

3. **Автоматический индексатор научных статей**  
   - *Задача*: Извлечение текста из arXiv PDF для построения индекса.  
   - *Встроить*: Проверка пропуска пробелов как ключевой сигнал.  
   - *Изменить*: При обнаружении пропусков автоматически включать OCR.  
   - *Эффект*: Уменьшение потери текста до < 5 % в большинстве статей.  
   - *Ограничения*: Требуется дополнительный OCR‑поток, увеличивающий нагрузку на сервер.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на текст, не использует визуальные признаки. |
| LLM/NLP | Да | Служит сигналом для выбора модели, напрямую влияет на NLP‑поток. |
| Embedded/MCU | Нет | Требует CPU‑сильного парсера и памяти для PDF‑обработки. |
| Mobile | Возможно | pdfplumber может работать на ARM, но время и память критичны. |
| Robotics | Нет | Не связано с робототехникой. |
| CPU inference | Да | Парсер и расчёт метрики выполняются на CPU. |
| GPU/NPU inference | Нет | Не использует GPU, но может быть ускорен. |
| Training | Нет | Не участвует в обучении моделей. |
| Memory | Возможно | Зависит от размера PDF; для больших файлов потребление памяти растёт. |
| Energy efficiency | Да | Сокращает запуск дорогих моделей, экономит энергию. |
| Architectures | Да | Можно интегрировать как микросервис в микросервисную архитектуру. |
| Audio/Speech | Нет | Не применимо. |
| Time series | Нет | Не связано с временными рядами. |
| Generative AI | Да | Выбор модели влияет на генерацию текста. |
| Reinforcement learning | Нет | Не используется. |
| Scientific ML | Да | Применимо к научным документам (arXiv). |

### Эксперимент  
**Цель** – проверить, насколько метрика качества (количество пропущенных пробелов + 4‑грамм‑потеря) предсказывает необходимость запуска OCR.  

| Этап | Описание | Метрика | Критерий успеха |
|------|----------|---------|-----------------|
| Базовый | Запустить pdfplumber на 200 PDF (разные типы) и измерить потери 4‑грамм. | Средняя потеря | ≤ 5 % |
| Изменение | Добавить простую пороговую проверку: если пропущено > 3 % пробелов, включить OCR. | Количество ошибок (false positives/negatives) | ≤ 10 % |
| Датасет | 1000 PDF из SEC 10‑K, arXiv, и случайных PDF. | ROC‑AUC для классификации «требуется OCR» | ≥ 0.85 |
| Оценка | Сравнить время и энергию с baseline (без проверки). | Сокращение времени/энергии | ≥ 20 % |

Если эксперимент покажет, что пороговая проверка снижает количество ошибок и экономит ресурсы, это подтвердит практическую ценность предложенного сигнала. Если нет – необходимо пересмотреть метрику качества или добавить дополнительные признаки.

**Исходная аннотация (EN):**

A document pipeline can save on inference by routing each PDF. If its text extracts cleanly, plain text extraction and a small language model (SLM) can handle it; if not, it goes to OCR, a vision-language model (VLM) or a larger model. The routing signal has to be computed before inference and cost little next to the inference it saves. A natural choice is how structurally complex a document looks. We test whether that signal predicts whether cheap text extraction will lose content. We build a five-tier rubric on which annotators judge, from the visible layout alone, how hard a document will be for automated extraction, and double-annotate 90 born-digital PDFs from five document families (weighted Cohen's kappa = 0.56 on a first independent pass). MSRI (Multimodal Structural Richness Index), a closed-form layout score computed with pdfplumber in a median 0.8 s per document on a CPU, reaches leave-one-out kappa = 0.38, statistically tied with XGBoost (0.33) and a raw layout-box count (0.37); a 3B zero-shot VLM scores 0.06 and runs about 280 times slower on a 139-page filing. In a pre-registered experiment we then measure how much text pdfplumber loses against a Docling reference checked on 30 sampled pages. Neither MSRI nor the human ratings predict it. Spearman's rho with 4-gram sequence loss is -0.22 for MSRI (95% CI -0.43 to -0.003; the upper bound reaches zero after a disclosed markup correction) and -0.06 for the human tiers. SEC 10-K filings, rated among the most complex, lose 2.5% to 7.4% of their word sequence; arXiv papers lose a median of 51%, mostly because on 32 of 47 the extractor drops the spaces between words, a failure found at every complexity tier. Since text lost at extraction never reaches the model, we argue that a router should choose the extraction path from a direct quality signal before it chooses between small and large language models.

<!-- paper-id: arxiv:2612.14239 -->
## Knack: Sample-Efficient On-the-Job Learning for Fixed-Option and Ranking Tasks
http://arxiv.org/abs/2612.14239v1

### Проблема  
Маленькие языковые модели (≤ 1 B параметров) редко применяются в продакшене, потому что они уступают большим моделям в знании и глубине однопроходного вывода. При этом их предобученные признаки уже пригодны для задач классификации, тегирования и ранжирования, но требуют лишь дополнительного обучения на конкретных задачах. Необходимо быстро и эффективно обучать такие модели «на лету» без ручных аннотаций, сохраняя при этом высокую пропускную способность.

### Концепция  
**Knack** – система «обучения на лету» для фиксированных наборов вариантов и задач ранжирования.  
1. **Fetch‑head**: из «замороженного» банка (layer‑7) берутся 50 кандидатов.  
2. **Contextualizer**: один проход модели (Qwen3.5‑0.8B) выравнивает кандидаты в контекст.  
3. **Ranking**: все 50 оцениваются за один проход.  
4. **Teacher‑student**: асинхронный «teacher» (4‑B cross‑encoder) помечает смещённый подмножество запросов.  
5. **KL‑training**: forward‑KL loss обучает «student» на этих метках.  
6. **Refitting**: список‑векторный fetch‑head обновляется на основе новых данных.

Таким образом, модель обучается без ручных аннотаций, используя собственные предсказания и асинхронный teacher.

### Как работает  
- **Inference**: фиксированный fetch‑head + один проход contextualizer → 50‑кандидатный ранжированный список.  
- **Online learning**: каждые N запросов teacher генерирует метки для подмножества, student обновляется через KL‑loss, fetch‑head переобучается на новых примерах.  
- **Параллелизм**: inference и обучение выполняются асинхронно, поэтому пропускная способность не снижается.

### Результаты авторов  
| Метрика | Knack (0.8B) | Teacher (27B) | GLM‑5.3‑Flash |
|---------|--------------|---------------|---------------|
| Средний балл (19 бенчмарков) | 0.675 | 0.664 | 0.664 |
| Throughput (docs/s/GPU) | 196 | – | – |
| Скорость обучения (первые 200 запросов) | 0.63 | – | – |
| Reranking (BM25 hybrid) | 0.572 | 0.589 (8B) | – |

Knack превосходит 27‑B teacher и GLM‑5.3‑Flash по средней точности, при этом работает в 69‑й раз быстрее. На задачах ранжирования он достигает почти такой же точности, но в 9‑й раз быстрее.

### Ограничения  
- Требуется frozen bank (layer‑7) и teacher‑model, которые могут быть дорогими в настройке.  
- Обучение на лету зависит от качества teacher‑меток; ошибки teacher могут передаваться student‑у.  
- Параметры модели (0.8B) ограничивают глубину и сложность задач.  
- Нет публичных измерений на мобильных/embedded платформах.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Ранжирование поисковых запросов** | Слой ранжирования в поисковом движке (post‑BM25) | Заменить статический ранжировщик на Knack, добавить fetch‑head | Увеличение точности без потери throughput, ускорение на 9× | Требует teacher‑модели для обучения, но можно использовать существующий cross‑encoder |
| **Классификация запросов в чат‑боте** | Слой классификации в NLP‑pipeline | Встроить Knack как «online‑learner» после предварительного классификатора | Быстрое адаптирование к новым темам, сохранение высокой пропускной способности | Ограничения памяти на сервере, необходимость асинхронного teacher‑обновления |
| **Фильтрация спама в email‑сервисе** | Слой фильтрации спама | Использовать Knack для ранжирования подозрительных писем | Снижение ложных срабатываний, быстрая реакция на новые шаблоны спама | Требует teacher‑модели, возможные задержки при обучении |

### Применимость по направлениям  
- Computer Vision – Нет (модель ориентирована на текст).  
- LLM/NLP – Да (основная область).  
- Embedded/MCU – Нет (модель 0.8B, требует GPU/CPU).  
- Mobile – Возможно (если использовать ARM‑CPU, но потребует компрессии).  
- Robotics – Нет (не текстовые задачи).  
- CPU inference – Да (можно запускать на CPU, но throughput ниже).  
- GPU/NPU inference – Да (исходные результаты на GPU).  
- Training – Да (обучение на лету).  
- Memory – Нет (потребность в 0.8B + teacher).  
- Energy efficiency – Нет (не оптимизировано).  
- Architectures – Да (схема fetch‑head + contextualizer).  
- Audio/Speech – Нет (текстовый фокус).  
- Time series – Нет (не применимо).  
- Generative AI – Нет (не генерация).  
- Reinforcement learning – Нет (не RL).  
- Scientific ML – Нет (не научные задачи).  

### Эксперимент  
**Новый тест**:  
- **Baseline**: статический BM25‑based ранжировщик.  
- **Изменение**: заменить его на Knack (fetch‑head + contextualizer).  
- **Датасет**: 10 000 запросов из реального поискового журнала (с аннотациями качества).  
- **Метрика**: MRR@10, пропускная способность (docs/s).  
- **Критерий успеха**: увеличение MRR@10 минимум на 5 % при сохранении пропускной способности ≥ 80 % от baseline.  
- **Оценка**: сравнить время обучения (кол-во запросов до стабилизации) и влияние teacher‑меток (проверка на случайных подмножества).  

Если эксперимент покажет улучшение, это подтвердит перенос Knack в продакшн‑поисковые системы. Если нет, то возможно потребуется более глубокая интеграция teacher‑модели или изменение fetch‑head.

**Исходная аннотация (EN):**

Small language models rarely run production decisions because they trail large models without fine-tuning. Yet parameter count mainly limits knowledge and single-pass depth limits multi-step reasoning. For classification, tagging and reranking, a 0.8B model's pretrained features already suffice and need only supervision. We present Knack (Qwen3.5-0.8B), which learns online while serving inputs with no human labels. System 1 fetches 50 candidates from a frozen layer-7 bank, aligns them via a contextualizer, and ranks all 50 in one pass, while an asynchronous teacher labels a shift-aware subset of inputs for forward-KL student training and listwise fetch head refitting. Across 19 language benchmarks, Knack averages .675, topping its 27B teacher (.664) and GLM-5.3-Flash (.664) at 196 docs/s per GPU ($69\times$ faster). The first 200 queries close .63 of the teacher gap, beating OCaTS and Cache & Distil by +.099 to +.131. Unchanged on 14 reranking benchmarks (4B cross-encoder teacher), Knack averages .572 on BM25 (.616 hybrid) versus .589 (.650) for Qwen3-Reranker-8B at $9.1\times$ the throughput. Code will be open source.

<!-- paper-id: https://openalex.org/W7236341004 -->
## A survey of macroeconomic nowcasting applications
https://doi.org/10.52903/wp2026374

### Проблема  
Сейчас экономические агентства и частные компании стремятся получать «nowcasting»—оценку текущих и ближайших экономических условий—в реальном времени. Существующие модели часто ограничены:  
- Большинство исследований фокусируется только на ВВП, игнорируя другие макро‑показатели.  
- Модели не учитывают альтернативные источники данных (социальные сети, поисковые запросы, спутниковые снимки), которые могут улучшить реакцию на быстро меняющиеся события.  
- Оценка качества моделей затруднена из‑за отсутствия исторических «винтажей» данных и риска «look‑ahead bias».  

### Концепция  
Методика nowcasting, основанная на динамических факторных моделях (DFM) и машинном обучении (ML), объединяет традиционные экономические индикаторы с альтернативными данными. Ключевой идеей является построение гибридной модели, где DFM обеспечивает интерпретируемую структуру, а ML добавляет гибкость в захвате нелинейных зависимостей и новых источников информации.  

### Как работает  
1. **Сбор данных**:  
   - Традиционные макро‑данные (периодические отчёты, индикаторы).  
   - Альтернативные данные (социальные сети, поисковые запросы, спутниковые снимки, данные о транзакциях).  
2. **Предобработка**: синхронизация временных рядов, очистка шума, создание «винтажей» для реального времени.  
3. **Моделирование**:  
   - **DFM**: извлекает латентные факторы, которые объясняют большую часть дисперсии.  
   - **ML** (например, градиентный бустинг, LSTM): обучается на остатках DFM, чтобы уловить нелинейные паттерны.  
4. **Оценка**: сравнение с реальными данными, используя метрики MAPE, RMSE, а также оценку «look‑ahead bias» через кросс‑валидацию с историческими винтажами.  

### Результаты авторов  
- 74 % исследований используют ВВП как целевую переменную.  
- DFM применяются в 37.5 % случаев, но нет консенсуса о лучшем типе модели.  
- После COVID‑19 наблюдается рост использования ML и альтернативных данных (51.7 % публикаций 2020‑2026 vs 18.6 % 2010‑2019).  
- Проблемы: недооценка модели «GDPNow» из‑за классификации золота, недостаточная проверка альтернативных источников, отсутствие исторических винтажей.  

### Ограничения  
- **Данные**: ограниченная доступность альтернативных источников в некоторых экономиках.  
- **Винтажи**: отсутствие исторических «временных» версий данных затрудняет оценку реального времени.  
- **Сложность**: комбинирование DFM и ML повышает вычислительную нагрузку и требования к интерпретируемости.  

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Финансовый сектор** | Оценка краткосрочного риска портфеля | Внутри риск‑менеджмент‑пайплайна, как слой предсказания | Добавить гибридную модель вместо простого регрессионного аналога | Улучшение точности прогноза риска на 5‑10 % | Требует доступа к альтернативным данным (соц. сети, транзакции) | Серверы с GPU для обучения, CPU для инференса |
| **Публичная политика** | Быстрая оценка инфляции | Внутри экономического аналитического пакета, как оператор | Заменить статический индикатор инфляции гибридной моделью | Сокращение задержки в 1‑2 недели, более точные прогнозы | Ограниченная доступность альтернативных данных в развивающихся странах | CPU‑серверы, возможно edge‑устройства для сбора данных |
| **Банковское дело** | Оценка экономической активности в регионах | Внутри регионального аналитического модуля, как слой | Интегрировать DFM+ML вместо простого агрегирования региональных индикаторов | Повышение точности региональных прогнозов, более быстрый отклик на события | Требует локального хранения больших наборов данных | ARM‑CPU + NPU для мобильных аналитических устройств |

### Применимость по направлениям  
- Computer Vision – Нет (не относится к визуальным данным).  
- LLM/NLP – Возможно (если использовать NLP‑данные как альтернативный источник).  
- Embedded/MCU – Нет (требует больших ресурсов).  
- Mobile – Нет (нецелевое).  
- Robotics – Нет.  
- CPU inference – Да (модель можно запускать на CPU).  
- GPU/NPU inference – Да (для обучения и ускоренного инференса).  
- Training – Да (требуется GPU).  
- Memory – Возможно (зависит от размера модели).  
- Energy efficiency – Нет (не оптимизировано).  
- Architectures – Да (гибридная архитектура).  
- Audio/Speech – Нет.  
- Time series – Да (основная область).  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Да (научный подход к оценке).  

### Эксперимент  
**Новый тест**:  
- **Baseline**: традиционный DFM без ML‑компонента.  
- **Изменение**: добавить LSTM‑слой, обучающийся на остатках DFM.  
- **Датасет**: ежемесячные макро‑данные (GDP, инфляция, занятость) + альтернативные данные (Google Trends, спутниковые снимки).  
- **Метрики**: MAPE, RMSE, а также «look‑ahead bias»‑метрика (сравнение прогноза с реальными данными, учитывая винтажи).  
- **Критерий успеха**: снижение MAPE на ≥ 5 % по сравнению с baseline без увеличения времени инференса более чем на 20 %.  

Если перенос не обоснован, укажем, что без доступа к альтернативным данным и историческим винтажам оценка невозможна.

**Исходная аннотация (EN):**

Nowcasting, broadly understood as the real-time assessment of current and near-term economic conditions, is a framework of growing importance that helps inform both economic policy decision for Governments and Central banks but also shape strategies of private institutions. In this paper, a dataset of macroeconomic nowcasting application papers is compiled and analyzed to identify the main research themes and gaps in the literature. Results find that literature is rather concentrated in nowcasting aggregate economic measures, specifically GDP which appears as the target variable in 74% of the papers examined. In terms of modelling frameworks, even though there is no consensus about the best-performing type of model, Dynamic Factor Models seem to be widely preferred as they were used in 37.5% of the nowcasting applications. However, Machine Learning applications are being increasingly used after the COVID-19 pandemic, coupled by an increased reliance in the use of alternative sources of data, which feature in an average of 51.7% of annual publications between 2020-2026, compared with 18.6% during 2010–2019. Despite advances in the field, important challenges remain, as illustrated not only by the difficulties many nowcasting models faced during periods of economic turbulence but also more recently, by the Atlanta Fed’s toolkit’s “GDPNow” nowcasting undershoot associated with differences in the classification of gold imports. Further challenges arise from the insufficiently explored limitations and potential biases of alternative data sources, as well as difficulties in acquiring historical data vintages necessary for conducting true real-time nowcasting evaluations. Against this background, future research should focus on: (i) continuing on extending nowcasting applications to underexplored variables and economies, (ii) examining the predictive properties and limitations of alternative data, and (iii) examine the potential usefulness of evaluation frameworks that combine real-time predictor vintages with final revised estimates of target variables to assess predictive performance against their underlying economic movements while avoiding look-ahead bias, so as to avoid misguiding policy makers during periods of substantial data revisions.
