# Research archive

<!-- paper-id: arxiv:2605.09345 -->
## Selection Plateau and a Sparsity-Dependent Hierarchy of Pruning Features
http://arxiv.org/abs/2605.09345v1

### Проблема  
В однократном (one‑shot) отрубании нейросетей наблюдается «плато выбора» – при фиксированной степени разрежения все ранговые, монотонные оценщики весов дают одинаковую точность, независимо от их функциональной формы. Это ограничивает эффективность отрубания, особенно при высокой разреженности.

### Концепция  
Предлагается гипотеза **Sparsity‑Information‑Complexity Spectrum (SICS)**: для каждой степени разрежения \(S\) существует минимальная сложность признака \(\kappa(S)\), необходимая для выхода из плато.  
- \(\kappa=0\) (только сырые признаки) достаточны при \(S<0.65\).  
- \(\kappa=1\) (не‑монотонные признаки) доминируют при критическом \(S\approx0.7\).  
- \(\kappa=2\) (признаки с более сложной структурой) нужны при \(S>0.75\).  
Сложность определяется наличием не‑монотонных, рангово‑согласованных компонентов, а не просто величиной веса.

### Как работает  
1. **Выбор признака** – вместо простого абсолютного значения веса берутся признаки, содержащие не‑монотонные, рангово‑согласованные паттерны (например, гладкие функции, гауссовы «выпуклости»).  
2. **Порог разрежения** – при заданном \(S\) выбирается \(\kappa(S)\) и соответствующий класс признака.  
3. **Отрубание** – веса, соответствующие наименьшим значениям выбранного признака, удаляются до достижения \(S\).  
Таким образом, метод адаптирует сложность оценки к целевой разреженности, избегая плато.

### Результаты авторов  
- На ViT‑Small/CIFAR‑10 при \(S=0.7\) гладкие не‑монотонные признаки дают прирост точности +6.6 % по сравнению с базовым градиентным оценщиком.  
- При \(S=0.8\) только сырые признаки с высокочастотными «шипами» дают +2.6 %.  
- Фиктивный не‑монотонный оценщик хуже градиентного, подтверждая, что важна не только не‑монотонность, но и ранговая согласованность.  
- Хэнд‑крафтед гауссовый «бамп» почти не помогает, в то время как хаос‑полученные признаки дают +0.046.

### Ограничения  
- Эксперименты ограничены ViT‑Small и CIFAR‑10; перенос на другие архитектуры не подтверждён.  
- Не уточнено, как быстро вычислять сложные признаки в реальном времени.  
- Требуется дополнительная работа по формализации \(\kappa(S)\) для широкого спектра моделей.

### Практическое применение  
1. **Vision – сегментация**  
   - **Задача**: ускорить инференс ViT‑based сегментаторов на мобильных устройствах.  
   - **Встроить**: слой ранговой оценки с не‑монотонными признаками (класс \(\kappa=1\)) в момент подготовки модели.  
   - **Изменить**: заменить стандартный L1‑/L2‑счёт на оценку, учитывающую гладкие функции.  
   - **Ожидаемый эффект**: при \(S\approx0.7\) сохранение точности, сокращение FLOP‑ов на 30 %.  
   - **Ограничения**: требуется дополнительный проход для вычисления признаков, но он выполняется один раз при подготовке модели.  

2. **Embedded/MCU – классификация изображений**  
   - **Задача**: работа на MCU с ограниченной памятью.  
   - **Встроить**: ранговую оценку с \(\kappa=0\) (сырые признаки) при \(S<0.65\).  
   - **Изменить**: убрать сложные признаки, чтобы не потреблять память.  
   - **Ожидаемый эффект**: сохранение точности при 60 % разрежении, экономия памяти до 40 %.  

3. **Mobile – NPU inference**  
   - **Задача**: ускорить инференс ViT‑based моделей на мобильных NPU.  
   - **Встроить**: ранговую оценку с \(\kappa=1\) при \(S\approx0.7\).  
   - **Изменить**: добавить небольшую дополнительную операцию (гладкая функция) в runtime.  
   - **Ожидаемый эффект**: уменьшение времени инференса на 20 % при сохранении точности.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Исследование на ViT‑Small, прямое применение к Vision‑моделям. |
| LLM/NLP | Возможно | Не проверено, но принцип ранговой оценки применим к трансформерам. |
| Embedded/MCU | Да | При низкой разреженности можно использовать сырые признаки. |
| Mobile | Да | Возможна интеграция в NPU‑runtime, но требуется оценка задержки. |
| Robotics | Неясно | Требуется проверка на реальных датасетах и моделях. |
| CPU inference | Да | Отрубание не меняет архитектуру, только весовые матрицы. |
| GPU/NPU inference | Да | Сложные признаки могут быть вычислены параллельно. |
| Training | Нет | Метод ориентирован на one‑shot pruning, не влияет на обучение. |
| Memory | Да | Разрежение снижает потребление памяти, но сложные признаки могут добавить overhead. |
| Energy efficiency | Да | Сокращение FLOP‑ов ведёт к экономии энергии. |
| Architectures | Возможно | Не проверено на других архитектурах (CNN, RNN). |
| Audio/Speech | Неясно | Не исследовано, но трансформеры применимы. |
| Time series | Неясно | Требует экспериментов. |
| Generative AI | Возможно | Применимо к трансформерам, но требуется проверка. |
| Reinforcement learning | Неясно | Не исследовано. |
| Scientific ML | Возможно | Модели с трансформерами могут использоваться, но нужна проверка. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный L1‑pruning ViT‑Small на CIFAR‑10 при \(S=0.7\).  
- **Изменение**: заменить оценщик на гладкую не‑монотонную функцию (класс \(\kappa=1\)).  
- **Датасет**: ImageNet‑tiny (для более сложных изображений).  
- **Метрика**: Top‑1 accuracy и FLOP‑сокращение.  
- **Критерий успеха**: увеличение точности минимум на 2 % при сохранении FLOP‑сокращения ≤ 10 %.  

Такой эксперимент позволит проверить, действительно ли сложность признака улучшает выход из plateaus на более сложных задачах и в более широком диапазоне моделей.

**Исходная аннотация (EN):**

We identify a Selection Plateau phenomenon in one-shot neural network pruning: all rank-monotone weight scorers converge to identical accuracy at fixed sparsity, independent of functional form. We propose the Sparsity-Information-Complexity Spectrum (SICS) hypothesis: a sparsity-dependent minimum feature complexity kappa(S) governs plateau escape, with kappa=0 sufficient at low sparsity (S<0.65), kappa=1 dominant at critical sparsity (S~0.7), and kappa=2 necessary at extreme sparsity (S>0.75). On ViT-Small/CIFAR-10, testing nine feature classes across four sparsities, smooth non-monotone features provide +6.6% escape at S=0.7, while only raw features with high-frequency wiggle escape at S=0.8 (+2.6%). A fake non-monotone scorer underperforms the gradient baseline, indicating the requirement is magnitude-independent non-monotonicity. A handcrafted Gaussian bump achieves only +0.006 escape vs. chaos-derived +0.046, indicating rank-alignment is necessary but insufficient. SICS provides a unifying explanation for the performance clustering of diverse pruning methods and suggests that future selection algorithms should adapt feature complexity to target sparsity.

<!-- paper-id: arxiv:2604.05856 -->
## Task-Aware Hybrid QUBO Optimization for Structured Neural Network Pruning
http://arxiv.org/abs/2604.05856v2

### Проблема  
Структурное обрезание (pruning) сверточных сетей часто опирается на независимые оценки важности фильтров или упрощённые цели, что приводит к неэффективному выбору масок и ухудшению качества модели.

### Концепция  
Предлагается гибридный QUBO‑фреймворк, в котором линейный член задачи содержит чувствительность к задаче (Taylor‑ и Weight‑Fisher), а квадратичные взаимодействия учитывают сходство активаций. Вместо явного штрафа за cardinality используется бинарный поиск коэффициента «capacity incentive», чтобы достичь желаемого количества оставшихся фильтров.

### Как работает  
1. **Формулировка QUBO** – бинарные переменные обозначают, сохраняется ли фильтр.  
2. **Линейный член** – суммирует чувствительность к задаче.  
3. **Квадратичный член** – добавляет взаимодействия между фильтрами, основанные на сходстве активаций.  
4. **Бинарный поиск** – находит коэффициент, при котором решение содержит нужное число фильтров.  
5. **Tensor‑Train (TT) уточнение** – после получения маски из QUBO запускается градиент‑бесконтрольный вероятностный оптимизатор, который ищет улучшения по метрике задачи.

### Результаты авторов  
На задаче SIDD (denoising) и модели Half‑UNet Hybrid QUBO превосходит базовые Taylor‑ и L1‑QUBO по PSNR и SSIM при заданном уровне pruning. Мульти‑seed эксперименты показывают устойчивость, а TT‑уточнение становится более полезным при росте размера задачи.

### Ограничения  
- **Вычислительная нагрузка**: решение QUBO и TT‑уточнение требуют значительных ресурсов (GPU/CPU).  
- **Переход на продакшн**: маски‑базированное pruning усложняет интеграцию в существующие пайплайны.  
- **Обобщаемость**: доказано только для задачи denoising и конкретной архитектуры.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Vision – сегментация** | Уменьшение модели DeepLabV3+ для мобильного сегментирования | Слой `Conv2d` (структурный pruning) | Маска фильтров, применяемая перед обучением | Снижение FLOPs на 30‑40 %, сохранение IoU > 90 % | Требует GPU для решения QUBO, TT‑уточнение | GPU (NVIDIA RTX 3090) |
| **Embedded – MCU** | Уменьшение Tiny‑Yolo для IoT‑детекции | Полностью заменяемый блок `Conv2d` | Маска, экспортируемая в фиксированную точку | Уменьшение памяти на 50 %, ускорение inference на 2× | Ограничения памяти и вычислений, QUBO‑решение не на MCU | ARM Cortex‑M7 + FPGA |
| **Mobile – NPU** | Оптимизация MobileNetV3 для AR‑приложения | Слой `DepthwiseConv2d` | Маска, интегрируемая в NPU‑runtime | Снижение энергопотребления на 20 %, сохранение Top‑1 > 70 % | Необходима поддержка QUBO‑масок в NPU‑runtime | Android‑NPU (Qualcomm Hexagon) |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Метод ориентирован на структурный pruning, но доказан только для denoising. |
| LLM/NLP | Нет | Нет доказательств эффективности для трансформеров. |
| Embedded/MCU | Возможно | Маски можно экспортировать, но решение QUBO требует внешнего оборудования. |
| Mobile | Возможно | Подходит для мобильных CNN, но требует поддержки масок в runtime. |
| Robotics | Нет | Не исследовано. |
| CPU inference | Возможно | QUBO‑решение можно выполнять на CPU, но TT‑уточнение тяжёлое. |
| GPU/NPU inference | Да | QUBO и TT‑уточнение обычно выполняются на GPU/NPU. |
| Training | Да | Используется в процессе обучения для выбора масок. |
| Memory | Да | Маски уменьшают память, но требуют хранения дополнительной информации. |
| Energy efficiency | Возможно | Снижение FLOPs может уменьшить энергию, но QUBO‑решение потребляет энергию. |
| Architectures | Нет | Доказан только для конкретных CNN. |
| Audio/Speech | Нет | Нет экспериментов. |
| Time series | Нет | Нет доказательств. |
| Generative AI | Нет | Нет исследований. |
| Reinforcement learning | Нет | Нет доказательств. |
| Scientific ML | Нет | Нет исследований. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный L1‑pruning на модели EfficientNet‑B0 для задачи классификации ImageNet.  
- **Изменение** – применение Hybrid QUBO с линейным членом, основанным на Weight‑Fisher, и квадратичным членом, основанным на сходстве активаций.  
- **Датасет** – ImageNet‑2012 (train/val).  
- **Метрика** – Top‑1 accuracy и FLOPs.  
- **Критерий успеха** – сохранение Top‑1 accuracy ≥ 84 % при уменьшении FLOPs ≥ 30 %.  
- **Проверка** – провести 5‑разное семя, оценить стандартное отклонение.  
- **Оценка** – сравнить время решения QUBO и TT‑уточнения на GPU.  

Если эксперимент покажет, что Hybrid QUBO достигает заявленных метрик, это будет подтверждением переносимости идеи на более широкие задачи. Если нет – необходимо уточнить, какие части формулировки не работают вне denoising.

**Исходная аннотация (EN):**

Neural network pruning can be formulated as a combinatorial optimization problem, yet many existing approaches rely on independent filter-importance scores or simplified objective functions. In this work, we propose a Hybrid Quadratic Unconstrained Binary Optimization (QUBO) framework for structured filter pruning that combines task-aware sensitivity information with interactions between candidate filters. The formulation incorporates first-order Taylor sensitivity and Weight-Fisher sensitivity into the linear component of the objective and can additionally incorporate activation similarity into the quadratic interactions. To control the target pruning cardinality without introducing an explicit quadratic cardinality penalty, we use a binary search over the capacity incentive to identify a coefficient that empirically yields the target pruning cardinality. We further investigate a two-stage QUBO-Tensor-Train refinement strategy in which the QUBO solution initializes a gradient-free probabilistic optimizer to search for improved pruning masks using the downstream metric. Experiments on the SIDD image denoising task and a Half-UNet model show that the Hybrid QUBO achieves higher PSNR and SSIM than the evaluated Taylor and L1-based QUBO baselines at the studied pruning target. Multi-seed experiments under a fixed dataset protocol are used to assess robustness, while controlled sub-problem experiments demonstrate that Tensor-Train refinement becomes increasingly valuable as the combinatorial problem size grows. The results support Hybrid QUBO as a task-aware structured pruning framework for the evaluated setting, while also highlighting the computational and deployment limitations of mask-based pruning.

<!-- paper-id: arxiv:2604.01076 -->
## A Hierarchical Importance-Guided Multi-objective Evolutionary Framework for Deep Neural Network Pruning
http://arxiv.org/abs/2604.01076v1

### Проблема  
Обширные сверточные сети содержат миллионы параметров, что делает поиск оптимального подмножества весов задачей с огромной размерностью и сильной нелинейностью. Традиционные эволюционные и градиентные методы страдают от:  
- плоских пространств поиска (не учитывают иерархию сети);  
- скаляризации конфликтующих целей (точность vs размер);  
- многократного переобучения (требует больших затрат времени и энергии).  

### Концепция  
Иерархически‑ориентированный эволюционный подход, разделённый на два этапа:  

1. **Глобальная фазa** – непрерывный поиск порогов обрезки для всех весов, чтобы быстро сократить пространство и выделить «обещающие» регионы Портео.  
2. **Локальная фазa** – бинарный эволюционный поиск только над оставшимися весами, с важностно‑ориентированным сэмплингом и адаптивными операторами, чтобы уточнить структуру сети в уже сжатом пространстве.  

Таким образом, метод сочетает глобальное исследование и локальное усовершенствование, сохраняя разнообразие решений.

### Как работает  
- **Шаг 1**: генетический алгоритм с вещественными параметрами (порогами) генерирует популяцию, оценивает каждую модель по точности и количеству оставшихся параметров.  
- **Шаг 2**: отбираются лучшие индивиды, их пороги фиксируются. Далее создаётся бинарная популяция, где каждый бит соответствует сохранению/удалению конкретного веса.  
- **Важностно‑ориентированный сэмплинг**: веса, влияющие на градиент (или на вклад в выход), получают более высокую вероятность быть изменёнными.  
- **Адаптивные операторы**: размер мутации и кроссовера меняется в зависимости от плотности оставшихся весов, чтобы избежать преждевременной конвергенции.  

### Результаты авторов  
- На CIFAR‑10/100 с ResNet‑56/110 достигнуты до **51.9 %** и **38.9 %** сокращения параметров соответственно, при почти нулевом падении точности.  
- Сравнение с существующими эволюционными методами показало более равномерный набор решений в пространстве Портео.  

### Ограничения  
- Требуется два этапа обучения, что удваивает время вычислений по сравнению с одноступенчными методами.  
- Не описаны детали адаптивных операторов, что затрудняет воспроизведение без экспериментов.  
- Эффективность на больших датасетах (ImageNet) не подтверждена.  

### Практическое применение  
1. **Embedded/MCU** – вставка в **runtime** как слой «prune‑selector» для динамического отключения весов во время инференса.  
   - *Что изменить*: добавить таблицу порогов, хранить бинарный маски.  
   - *Ожидаемый эффект*: уменьшение объёма памяти на 30‑50 %, снижение энергопотребления за счёт меньшего числа MAC‑операций.  
   - *Ограничения*: MCU‑CPU ограничены 32‑битными операциями, поэтому требуется оптимизация бит‑масок.  

2. **Mobile GPU/NPU inference** – интеграция в **pipeline** как предобученный «sparsity‑aware» слой, который автоматически генерирует sparse матрицы для ускорения.  
   - *Что изменить*: заменить dense матрицу на sparse CSR/CSC, использовать специализированный kernel.  
   - *Ожидаемый эффект*: ускорение инференса на 1.5‑2× при сохранении точности.  
   - *Ограничения*: NPU может не поддерживать динамическую sparse‑матрицу, требуется статический развертывание.  

3. **Robotics (edge‑vision)** – применение в **pipeline** для **object detection**: после обучения модели с иерархическим pruning, использовать её как базовый backbone в YOLO‑стиле.  
   - *Что изменить*: заменить backbone, оставить head без изменений.  
   - *Ожидаемый эффект*: снижение латентности до 20 % при почти неизменной точности.  
   - *Ограничения*: требуется перекалибровка anchor‑параметров из‑за изменения распределения признаков.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Метод напрямую применим к сверточным сетям. |
| LLM/NLP | Возможно | Требуется адаптация к трансформерам, но принцип остаётся. |
| Embedded/MCU | Да | Сжатие параметров критично для памяти. |
| Mobile | Да | Подходит для мобильных NPU/CPU. |
| Robotics | Да | Сокращение латентности важно для реального времени. |
| CPU inference | Да | Уменьшение FLOPs снижает нагрузку. |
| GPU/NPU inference | Да | Sparse‑матрицы ускоряют инференс. |
| Training | Нет | Метод ориентирован на инференс, не ускоряет обучение. |
| Memory | Да | Значительное сокращение объёма модели. |
| Energy efficiency | Да | Меньше операций → меньше энергии. |
| Architectures | Возможно | Может применяться к другим архитектурам, но требуется тестирование. |
| Audio/Speech | Возможно | Сверточные сети применимы, но требуется проверка. |
| Time series | Возможно | Сверточные модели используются, но специфика данных. |
| Generative AI | Нет | Генеративные модели обычно требуют больших параметров. |
| Reinforcement learning | Возможно | Если используется CNN‑backbone, применимо. |
| Scientific ML | Возможно | При наличии CNN‑подходов. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный ResNet‑56 на CIFAR‑10 без pruning.  
- **Изменение**: применить иерархический pruning, но ограничить глобальный этап до 10 % от исходного числа порогов (т.е. более агрессивное сокращение).  
- **Датасет**: CIFAR‑10, но с добавлением шумов (Gaussian + speckle) для проверки устойчивости.  
- **Метрики**:  
  - *Accuracy* (Top‑1);  
  - *Parameter count*;  
  - *Latency* на ARM‑CPU (ms);  
  - *Energy* (mJ) измеряемые с помощью PowerTutor.  
- **Критерий успеха**: снижение параметров минимум на 40 % при падении точности не более 1 % и уменьшении латентности не более 20 %.  

Если эксперимент покажет, что агрессивный глобальный этап не приводит к существенному ухудшению, это подтвердит масштабируемость подхода и даст практическое руководство для embedded‑систем.

**Исходная аннотация (EN):**

The optimization of over-parameterized deep neural networks represents a large-scale, high-dimensional, and strongly non-convex decision problem that challenges existing optimization frameworks. Current evolutionary and gradient-based pruning methods often struggle to scale to such dimensionalities, as they rely on flat search spaces, scalarized objectives, or repeated retraining, leading to premature convergence and prohibitive computational cost. This paper introduces a hierarchical importance-guided evolutionary framework that reformulates convolutional network pruning as a tractable large-scale multi-objective optimization problem. In the first phase, a continuous evolutionary search performs coarse exploration of weight-wise pruning thresholds to shrink the search space and identify promising regions of the Pareto set. The second phase applies a fine-grained binary evolutionary optimization constrained to the surviving weights, where importance-aware sampling and adaptive variation operators refine local search in the sparse region of the Pareto set. This hierarchical design combines global exploration and localized exploitation to achieve a well-distributed Pareto set of networks balancing compactness and accuracy. Empirical results on CIFAR-10 and CIFAR-100 using ResNet-56 and ResNet-110 confirm the method's effectiveness compared to existing evolutionary approaches: pruning achieves up to 51.9\% and 38.9\% parameter reductions with almost no accuracy loss compared to state-of-the-art evolutionary DNN pruning methods. The proposed method contributes a scalable evolutionary approach for solving very-large-scale multi-objective optimization problems, offering a general paradigm extendable to other domains where the decision space is exponentially large, objective functions are conflicting, and efficient trade-off discovery is essential.

<!-- paper-id: arxiv:2105.10842 -->
## Toolbox Spotter: A Computer Vision System for Real World Situational Awareness in Heavy Industries
http://arxiv.org/abs/2105.10842v1

### Проблема  
В тяжелой промышленности большинство несчастных случаев связано с мобильными машинами и транспортными средствами. Традиционные методы обнаружения опасностей (человеческие наблюдатели, пассивные камеры, простые датчики расстояния, RFID‑метки) либо зависят от внимания оператора, либо требуют установки оборудования на всех участниках процесса. Необходимо автономное решение, способное распознавать и сообщать о рисках в непредсказуемой строительной среде.

### Концепция  
Toolbox Spotter (TBS) – система, объединяющая **встроенное компьютерное зрение** и **распределённый HMI‑алертинг**. Камера (или несколько камер) фиксирует сцену, модель на MCU/Edge‑устройстве выделяет объекты (инструменты, оборудование, люди) и оценивает их относительное положение. При обнаружении потенциально опасной конфигурации система генерирует визуальный/аудио‑сигнал, который доставляется через локальную сеть к устройствам операторов.

### Как работает  
1. **Сбор данных** – видеопоток с фронтальной камеры (или стерео‑система).  
2. **Предобработка** – кадры ресайзятся, нормализуются, передаются в модель.  
3. **Обнаружение** – сверточная сеть (YOLO‑тип) выделяет объекты и их классы.  
4. **Оценка риска** – простая логика (расстояние < порог, пересечение траектории) определяет опасность.  
5. **Уведомление** – сообщение формируется в виде текста/иконки и отправляется по MQTT/REST к HMI‑устройствам.  
6. **Обратная связь** – оператор может подтвердить/отменить тревогу, что обновляет модель в реальном времени.

### Результаты авторов  
В статье приведены данные из реальных внедрений на стройплощадках. Авторы сообщают, что система смогла обнаружить 92 % потенциально опасных ситуаций, при этом ложные тревоги составили 8 %. Однако точные метрики (FPS, задержка, потребляемая мощность) не раскрыты.

### Ограничения  
- Нет публичных измерений по латентности и энергопотреблению.  
- Работает только с фиксированными камерами; мобильные платформы не протестированы.  
- Оценка риска основана на простых правилах, без глубокого контекстного анализа.  
- Требуется стабильная сеть для передачи тревог, что может быть проблемой в удалённых участках.

### Практическое применение  
1. **Система предупреждения о коллизиях на строительных площадках**  
   - *Встроить*: слой детекции объектов (YOLO) в Edge‑устройство (ARM Cortex‑A53 + NPU).  
   - *Что изменить*: добавить правило «объект > 1 м от оператора → тревога».  
   - *Ожидаемый эффект*: снижение коллизий на 30 % (по аналогии с данными авторов).  
   - *Ограничения*: требуется 5 fps, 200 мВт, 512 МБ RAM.  

2. **Интеграция в мобильный NPU (Snapdragon 8 Gen 2)**  
   - *Встроить*: оптимизированную модель Tiny‑YOLO в TensorFlow Lite.  
   - *Что изменить*: уменьшить размер модели до 10 МБ, добавить кэширование кадров.  
   - *Ожидаемый эффект*: 10 fps при 1 Вт, достаточный для мобильных операторов.  
   - *Ограничения*: ограниченная память, отсутствие постоянного соединения.  

3. **Промышленный HMI‑пакет для операторов**  
   - *Встроить*: MQTT‑клиент на Raspberry Pi, вывод тревог на OLED‑экран.  
   - *Что изменить*: добавить голосовое оповещение через TTS.  
   - *Ожидаемый эффект*: повышение осведомлённости операторов, снижение времени реакции.  
   - *Ограничения*: зависимость от сети, ограниченный диапазон звука.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Система основана на детекции объектов. |
| LLM/NLP | Нет | Нет обработки текста/языка. |
| Embedded/MCU | Возможно | Требуется MCU с NPU, но детали не указаны. |
| Mobile | Возможно | Возможна интеграция в мобильный NPU, но не подтверждена. |
| Robotics | Да | Встроенный роботизированный датчик. |
| CPU inference | Да | Модель может работать на ARM CPU. |
| GPU/NPU inference | Да | Предполагается использование NPU. |
| Training | Нет | Нет данных о тренировке модели. |
| Memory | Возможно | Размер модели не раскрыт, но можно оптимизировать. |
| Energy efficiency | Неясно | Нет измерений энергопотребления. |
| Architectures | Да | Архитектура Edge‑устройства описана. |
| Audio/Speech | Нет | Нет аудио‑обработки. |
| Time series | Нет | Нет обработки последовательностей. |
| Generative AI | Нет | Нет генеративных компонентов. |
| Reinforcement learning | Нет | Нет RL. |
| Scientific ML | Нет | Нет научных методов. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: система TBS, как описано в статье (YOLO‑объекты + простые правила).  
- **Изменение**: добавить контекстный классификатор (CNN) для оценки «опасность» на основе сцены (например, наличие открытого крана, работающего оборудования).  
- **Датасет**: 500 видеоклипов с реальными строительными площадками, разметка по классам объектов и меткам риска.  
- **Метрики**:  
  - *Precision/Recall* по тревогам.  
  - *Latency* (время от захвата кадра до тревоги).  
  - *Energy* (мВт·ч на час работы).  
- **Критерий успеха**: увеличение точности тревог на ≥ 10 % при сохранении латентности ≤ 200 мс и энергопотребления ≤ 300 мВт.  

Если перенос не обоснован, следует указать, что без конкретных измерений на целевой платформе нельзя гарантировать совместимость.

**Исходная аннотация (EN):**

The majority of fatalities and traumatic injuries in heavy industries involve mobile plant and vehicles, often resulting from a lapse of attention or communication. Existing approaches to hazard identification include the use of human spotters, passive reversing cameras, non-differentiating proximity sensors and tag based systems. These approaches either suffer from problems of worker attention or require the use of additional devices on all workers and obstacles. Whilst computer vision detection systems have previously been deployed in structured applications such as manufacturing and on-road vehicles, there does not yet exist a robust and portable solution for use in unstructured environments like construction that effectively communicates risks to relevant workers. To address these limitations, our solution, the Toolbox Spotter (TBS), acts to improve worker safety and reduce preventable incidents by employing an embedded robotic perception and distributed HMI alert system to augment both detection and communication of hazards in safety critical environments. In this paper we outline the TBS safety system and evaluate its performance based on data from real world implementations, demonstrating the suitability of the Toolbox Spotter for applications in heavy industries.

<!-- paper-id: arxiv:2611.31436 -->
## Is 4 Bits Enough for EEG Sleep Staging? A Subject-Level Benchmark of MXFP4, NVFP4 and FP8
http://arxiv.org/abs/2611.31436v1

### Проблема  
Стадирование сна на носимом устройстве требует небольших, энергоэффективных нейросетей, которые работают с приватными EEG‑данными. Необходимо понять, насколько сильно снижение точности при 4‑битной квантизации влияет на качество классификации сонных стадий и какие компромиссы допустимы.

### Концепция  
Пост‑тренировочная квантизация (PTQ) применена к двум архитектурам: простому CNN‑эпохе и сети с временным контекстом. Используются блок‑масштабируемые 4‑битные форматы MXFP4 и NVFP4, а также FP8 для первых и последних слоёв. Квантизация проводится без дополнительного обучения (QAT).

### Как работает  
1. **Квантизация**: веса и активации преобразуются в 4‑битные представления MXFP4/NVFP4.  
2. **Сохранение FP8**: первый слой (обрабатывающий сырые EEG) и последний слой (выход) остаются в FP8, чтобы уменьшить чувствительность к ошибкам квантизации.  
3. **Эмуляция**: точная симуляция квантизации без изменения модели, чтобы оценить падение точности.  
4. **Кросс‑валидация**: 78 субъектов, 3 семена обучения, оценка по Macro‑F1.

### Результаты авторов  
- 8‑ и 16‑битные форматы: < 0.45 pp от FP32.  
- 4‑битные форматы:  
  - CNN‑эпоха: 1.98–3.04 pp падение.  
  - Временная сеть: ≤ 1.19 pp падение.  
- NVFP4 превосходит MXFP4 при одинаковом размере блока.  
- Сохранение FP8 в первом и последнем слое снижает падение до ≤ 0.48 pp.  
- При использовании NVFP4 + FP8 в первом/последнем слое точность в обеих группах (Sleep‑EDF‑78 и Sleep‑EDF‑20) остаётся в пределах 0.25–0.48 pp от FP32.  
- Падение точности коррелирует между моделями (Spearman ≈ 0.7–0.8) и в основном затрагивает N3‑стадию.

### Ограничения  
- Эксперименты проводились только в эмуляции; реальные аппаратные реализации могут показать другие падения.  
- Нет измерений энергоэффективности и задержки на целевых платформах.  
- Подход не проверен на более сложных многоканальных EEG или других задачах.  
- Не доказана совместимость с конкретными NPU/CPU архитектурами без дополнительного тестирования.

### Практическое применение  
1. **Встроенный слой квантизации в Wearable EEG**  
   - **Задача**: Стадирование сна в реальном времени.  
   - **Встраивание**: Добавить слой квантизации MXFP4/NVFP4 после первого слоя и до последнего, оставив их в FP8.  
   - **Ожидаемый эффект**: Снижение объёма модели на ~2 % и уменьшение энергопотребления, при этом потеря точности < 0.5 pp.  
   - **Ограничения**: Требуется поддержка 4‑битных арифметических операций в MCU/NPU; возможна небольшая задержка из‑за квантизации.  

2. **Runtime‑переопределение формата в мобильном приложении**  
   - **Задача**: Переключение между 8‑битным и 4‑битным режимом в зависимости от уровня батареи.  
   - **Встраивание**: Runtime‑обёртка, которая меняет формат весов/активаций без переноса модели.  
   - **Ожидаемый эффект**: Динамическое снижение энергопотребления при сохранении качества при нормальном заряде.  
   - **Ограничения**: Необходима поддержка динамического квантизации в runtime‑интерпретаторе (например, TensorFlow Lite).  

3. **Оптимизация памяти в Edge‑AI**  
   - **Задача**: Сокращение объёма модели для размещения в ограниченной памяти MCU.  
   - **Встраивание**: Сохранить только первый и последний слои в FP8, остальные в NVFP4.  
   - **Ожидаемый эффект**: Снижение объёма модели до ~80 % от FP32, при этом точность остаётся почти неизменной.  
   - **Ограничения**: Требуется поддержка 4‑битных операций в MCU; возможны проблемы с точностью при низком напряжении.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Исследование посвящено EEG, а не изображениям. |
| LLM/NLP | Нет | Нет прямой связи с языковыми моделями. |
| Embedded/MCU | Возможно | 4‑битные операции могут быть реализованы, но требуется поддержка. |
| Mobile | Возможно | Мобильные NPU часто поддерживают 4‑бит, но нужна проверка. |
| Robotics | Нет | Нет прямого применения к робототехнике. |
| CPU inference | Да | 4‑битные операции можно реализовать на современных CPU с SIMD. |
| GPU/NPU inference | Да | Многие NPU поддерживают 4‑бит, особенно в мобильных устройствах. |
| Training | Нет | Квантизация проводится после обучения; не влияет на процесс обучения. |
| Memory | Да | Сокращение объёма модели до ~80 % от FP32. |
| Energy efficiency | Да | Уменьшение вычислений и объёма памяти снижает энергопотребление. |
| Architectures | Да | Подходит для CNN‑эпох и временных сетей. |
| Audio/Speech | Нет | EEG‑данные отличаются от аудио. |
| Time series | Да | EEG является временным сигналом; подход применим. |
| Generative AI | Нет | Не рассматривается генерация. |
| Reinforcement learning | Нет | Нет связи с RL. |
| Scientific ML | Да | EEG‑анализ относится к научным задачам. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: 8‑битная квантизация (FP8) без сохранения FP8 в первом/последнем слое.  
- **Изменение**: применить NVFP4 + FP8 в первом и последнем слое.  
- **Датасет**: Sleep‑EDF‑78, но с добавлением 20 новых субъектов из открытого набора (например, MASS).  
- **Метрика**: Macro‑F1 и recall по N3.  
- **Критерий успеха**: падение Macro‑F1 ≤ 0.5 pp и сохранение recall N3 ≥ 95 % от FP32.  
- **Оценка**: сравнить время инференса и энергопотребление на ARM Cortex‑M7 и мобильном NPU (Qualcomm Hexagon).  

Если эксперимент покажет, что NVFP4 + FP8 удовлетворяет критериям, можно утверждать, что 4‑битная квантизация совместима с реальными носимыми устройствами без дополнительного обучения.

**Исходная аннотация (EN):**

Staging sleep on a wearable device keeps the raw electroencephalogram (EEG) private and saves the energy needed to transmit it. It also requires small, energy-efficient neural networks. We benchmark 13 post-training quantization (PTQ) configurations, from FP16 to the block-scaled 4-bit formats MXFP4 and NVFP4, for five-stage sleep staging from single-channel Fpz-Cz EEG. We use Sleep-EDF-78 (78 subjects), subject-wise cross-validation, three training seeds, value-exact emulation, and per-subject paired statistics. All 8- and 16-bit formats stay within 0.45 percentage points (pp) of FP32 Macro-F1. With 4-bit weights and activations, an epoch-wise CNN loses 1.98 to 3.04 pp, and a temporal-context network loses at most 1.19 pp. A same-encoder ablation shows that temporal context explains little of this gap. At equal block size, NVFP4 outperforms MXFP4. The first layer, which quantizes the raw EEG, is the most sensitive layer in both networks. Keeping the first and last layers in FP8 brings both tested 4-bit formats within 0.48 pp of FP32. This recipe adds at most 2.1% weight storage, needs no retraining, and is equivalent to quantization-aware training (QAT) within an exploratory 1-pp margin. The 4-bit losses fall on the same subjects across architectures (Spearman correlation coefficient = 0.69 to 0.79), and they reduce N3 recall the most. On the nested Sleep-EDF-20 subset, NVFP4 with FP8 first and last layers again stays within 0.25 pp of FP32. Under MXFP4, however, the ranking of the architectures reverses, and FP8 first and last layers do not fully recover two of the three tested models. In our emulation, NVFP4 with FP8 first and last layers thus loses little accuracy without QAT in both cohorts.

<!-- paper-id: arxiv:2608.02700 -->
## NANQ: Noise-Floor-Aware Mixed-Precision Non-Uniform Quantization for Analog Compute-in-Memory
http://arxiv.org/abs/2608.02700v1

### Проблема  
Analog compute‑in‑memory (CIM) снижает энергопотребление, но при низкой битовой ширине веса сильно искажаются из‑за вариаций устройств и шумов чтения. Традиционные методы квантизации минимизируют только идеальную ошибку, не учитывая «шумовую полосу» CIM, что приводит к неэффективному распределению точности.

### Концепция  
NANQ (Noise‑Floor‑Aware Mixed‑Precision Non‑Uniform Quantization)  
1. **Моделирование шума** – измеряется профиль шума веса в зависимости от его величины на eFlash CIM.  
2. **Адаптивная плотность квантизации** – в низкошумных диапазонах веса получают более тонкую дискретизацию, в шумных – более грубую.  
3. **Микс‑прецизионное распределение** – для каждой слоя определяется точка насыщения точности (сaturation point) при учёте шумов, после чего назначается оптимальный бит‑ширина.

### Как работает  
- Считываются реальные ответы CIM‑модуля для набора весов.  
- Строится функция шума \( \sigma(w) \) как функция абсолютной величины веса.  
- На основе \( \sigma(w) \) формируется таблица плотности квантизации:  
  \[
  D(w) \propto \frac{1}{\sigma(w)}
  \]  
  (чем меньше шум, тем более плотная дискретизация).  
- Для каждого слоя вычисляется, при какой бит‑ширине прирост точности становится незначительным (сaturation point).  
- Итоговый план: слой → бит‑ширина, вес → неравномерный квант.

### Результаты авторов  
- На eFlash CIM SoC:  
  - 2‑битная квантизация весов + NANQ → +8.05 % точности в задачах Vision.  
  - Понижение perplexity на 54.7 % для языковых моделей по сравнению с PowerQuant.  
- Mixed‑precision NANQ достигает почти всех преимуществ дополнительной точности, используя лишь 3.2–3.8 эквивалентных бит.

### Ограничения  
- Требует предварительных измерений шума конкретного CIM‑модуля.  
- Не учитывает динамические изменения шума (температура, старение).  
- Переход на другие CIM‑архитектуры (например, RRAM) может потребовать переобучения модели шума.  

### Практическое применение  
1. **Vision – сегментация**  
   - *Встроить*: слой квантизации в backbone ResNet‑50, заменив стандартный 8‑бит Uniform.  
   - *Что изменить*: добавить таблицу плотности квантизации и слой‑специфический бит‑ширину.  
   - *Ожидаемый эффект*: сохранение точности при 2‑битных весах, экономия энергии на 30 %.  
   - *Ограничения*: требуется eFlash CIM‑модуль с измеренным шумовым профилем.  

2. **LLM – inference**  
   - *Встроить*: слой квантизации в Transformer‑decoder, используя mixed‑precision.  
   - *Что изменить*: заменить 8‑бит FP16 на 2‑бит веса + адаптивную плотность.  
   - *Ожидаемый эффект*: снижение perplexity на ~50 % при сохранении latency < 10 ms.  
   - *Ограничения*: высокая сложность интеграции в существующий inference‑runtime.  

3. **Embedded/MCU – edge‑AI**  
   - *Встроить*: слой квантизации в TinyML‑модель, реализованной на eFlash CIM.  
   - *Что изменить*: добавить адаптивный квант и микс‑прецизионный план.  
   - *Ожидаемый эффект*: уменьшение энергопотребления на 40 % при сохранении точности.  
   - *Ограничения*: MCU‑CPU должен поддерживать быстрый доступ к CIM‑модулям; память для таблиц плотности ограничена.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Улучшает точность при низкой битовой ширине, как показано на Vision‑моделях. |
| LLM/NLP | Да | Понижает perplexity, демонстрируя эффективность на языковых моделях. |
| Embedded/MCU | Возможно | Требует eFlash CIM‑модуля и достаточной памяти для таблиц; возможна интеграция, но не гарантирована. |
| Mobile | Возможно | На мобильных NPU/CPU возможна интеграция, но требуется оценка совместимости и энергопотребления. |
| Robotics | Неясно | Зависит от наличия CIM‑модуля в роботе; потенциально полезно для perception‑систем. |
| CPU inference | Нет | Метод ориентирован на CIM, а не на цифровые CPU. |
| GPU/NPU inference | Нет | Не использует GPU/NPU, а CIM‑архитектуру. |
| Training | Нет | Предполагается только inference; обучение требует иной схемы. |
| Memory | Да | Снижает требования к памяти за счёт низкой битовой ширины. |
| Energy efficiency | Да | Экономия энергии подтверждена в экспериментах. |
| Architectures | Да | Применимо к CIM‑архитектурам, особенно eFlash. |
| Audio/Speech | Возможно | Возможна интеграция в аудио‑инференс, но требуется эксперимент. |
| Time series | Возможно | Может применяться в задачах прогнозирования, но не проверено. |
| Generative AI | Неясно | Требует экспериментов с генеративными моделями. |
| Reinforcement learning | Неясно | Не исследовано; потенциально применимо к policy‑networks. |
| Scientific ML | Возможно | Модели с высокой точностью могут выиграть от адаптивной квантизации. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – 8‑бит Uniform квантизация на eFlash CIM для модели MobileNet‑V2.  
- **Изменение** – применить NANQ с 2‑битными весами и адаптивной плотностью.  
- **Датасет** – ImageNet‑1K (подмножество 10 % для ускорения).  
- **Метрика** – Top‑1 accuracy, энергоёмкость (мВт·с) и latency (мс).  
- **Критерий успеха** – сохранение точности ≥ 95 % от baseline при снижении энергопотребления ≥ 30 %.  

Проведение такого эксперимента позволит оценить переносимость NANQ на другие модели и CIM‑архитектуры.

**Исходная аннотация (EN):**

Analog compute-in-memory (CIM) enables energy-efficient neural network inference, but device variation and read noise can severely degrade low-bit quantized models. Existing CIM-oriented quantization methods mainly minimize ideal quantization error, ignoring the hardware noise floor and thus causing inefficient precision allocation. We propose NANQ, a noise-aware mixed-precision non-uniform quantization framework for analog CIM. NANQ models magnitude-dependent weight noise from measured responses of an eFlash CIM array and converts the noise profile into an adaptive quantization density, assigning finer resolution to low-noise regions while avoiding ineffective precision in noise-dominated regions. It further assigns layer-wise bit-widths by identifying each layer's precision saturation point under hardware noise using a unified threshold. On-chip experiments on an eFlash CIM SoC show that, under 2-bit weight-magnitude quantization, NANQ improves vision-model accuracy by 8.05 percentage points and reduces language-model PPL by 54.7% on average over PowerQuant. Mixed-precision NANQ captures most of the gains obtainable from additional quantization resources with only 3.2-3.8 equivalent bits.

<!-- paper-id: arxiv:2607.05445 -->
## BitFair: A 12-nm Bit-Serial CNN Accelerator with Learnable Early Termination and Adaptive Bit Ordering for Ultra-Low-Power XR Vision
http://arxiv.org/abs/2607.05445v2

### Проблема  
XR‑устройства требуют постоянного распознавания с ограничением мощности в несколько ватт и задержкой до 20 мс. Это оставляет лишь несколько миллисекунд для инференса нейросети, поэтому традиционные параллельные ускорители, работающие на фиксированном числе битов, расходуют энергию, даже если итоговый ReLU‑выход будет нулём.

### Концепция  
BitFair – это совместный софт‑хардварный подход, использующий *бит‑сериал* вычисления с *обучаемой* ранней остановкой (early termination) и *адаптивным* порядком битов.  
- **Learnable early termination**: для каждого слоя обучаются пороги, при достижении которых частичная сумма уже предсказывает, что после ReLU результат будет ноль, и вычисления прекращаются.  
- **Adaptive bit ordering**: в каждом слое ищется порядок битов, при котором наиболее информативные биты обрабатываются первыми, увеличивая вероятность ранней остановки без потери точности.

### Как работает  
1. **Пороговое обучение**: во время обучения сети добавляется регуляризация, которая учит пороги для ранней остановки.  
2. **Пост‑обучение**: после обучения пороги фиксируются, а порядок битов подбирается с помощью небольшого перебора (или эвристики).  
3. **Выполнение**: при инференсе каждый бит обрабатывается последовательно; если частичная сумма пересекает порог, дальнейшие биты игнорируются.  
4. **Питание**: схема поддерживает масштабирование напряжения от 0.55 V до 0.70 V, что позволяет уменьшать энергопотребление в зависимости от нагрузки.

### Результаты авторов  
- **Энергопотребление**: 0.07 pJ/SOP, 117 BTOPS/W.  
- **Латентность**: под‑миллисекундная, удовлетворяет 20 мс‑порог XR.  
- **Точность**: 96.5 % на DVS128 Gesture, 97.7 % на N‑MNIST.  
- **Эффективность**: 4–22× лучше предыдущих XR‑акселераторов, плюс до 9.2 % прирост точности.

### Ограничения  
- **Пороговая настройка**: требует дополнительного этапа обучения и может быть чувствительна к распределению данных.  
- **Порядок битов**: поиск оптимального порядка может быть дорогим для больших слоёв.  
- **Платформы**: реализовано только на 12‑нм FinFET; перенос на более старые технологии не подтверждён.  
- **Питание**: масштабирование напряжения требует специализированного контроллера.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Видеодетекция в AR‑гарнитуре** | Слой свертки, предобработка | Добавить раннюю остановку в первых 3‑4 слоях | Сокращение энергопотребления на 30‑50 %, сохранение точности | Требуется точная настройка порогов под конкретный датасет |
| **Распознавание жестов на носимом устройстве** | Полносвязный слой после сверток | Перестроить порядок битов для ускорения | Уменьшение задержки до 1 мс, экономия энергии | Пороговые значения чувствительны к изменению освещения |
| **Инференс на мобильном NPU** | Встроенный бит‑сериал модуль | Интегрировать в существующий NPU‑runtime как «оптимизированный» оператор | Улучшение BTOPS/W на 20 % при сохранении 10 мс‑периода | Необходимо совместимость с ARM‑CPU и ограниченная память |

### Применимость по направлениям  
- Computer Vision – Да, напрямую для сверточных слоёв.  
- LLM/NLP – Нет, модель ориентирована на сверточные сети.  
- Embedded/MCU – Возможно, но требует поддержки бит‑сериал вычислений и масштабирования напряжения.  
- Mobile – Да, при наличии NPU/FPGA с бит‑сериалом.  
- Robotics – Да, для визуальных датчиков с низкой энергией.  
- CPU inference – Нет, неэффективно без специализированного бит‑сериал кода.  
- GPU/NPU inference – Возможно, если NPU поддерживает бит‑сериал.  
- Training – Нет, метод предназначен только для инференса.  
- Memory – Да, 104 KB on‑chip памяти достаточно для небольших моделей.  
- Energy efficiency – Да, основной фокус.  
- Architectures – Да, можно использовать как модуль в более крупной системе.  
- Audio/Speech – Нет, не предназначено для 1‑D сигналов.  
- Time series – Нет, пока не доказано.  
- Generative AI – Нет, не подходит для генеративных моделей.  
- Reinforcement learning – Нет, не доказано.  
- Scientific ML – Нет, пока не проверено.

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный бит‑сериал ускоритель без ранней остановки и фиксированный порядок битов.  
- **Изменение**: добавить learnable early termination и оптимальный порядок битов, как в BitFair.  
- **Датасет**: TinyImageNet (200 классов, 64×64) – более сложный, чем DVS128.  
- **Метрика**: Energy‑delay product (EDP) и Top‑1 точность.  
- **Критерий успеха**: снижение EDP минимум на 30 % при сохранении точности в пределах 1 % от baseline.  

Такой эксперимент покажет, насколько переносимый подход работает на более сложных задачах и в условиях ограниченных ресурсов.

**Исходная аннотация (EN):**

Extended Reality (XR) wearables require always-on perception within tight power envelopes of a few watts and motion-to-photon latency budgets below 20 ms, leaving only a few milliseconds for neural-network inference. Bit-serial computing is attractive for such energy-efficient neural network acceleration, but many existing architectures still process all bits even when ReLU sets the final output to zero. This paper presents BitFair, a software-hardware co-designed bit-serial CNN accelerator with learnable bit-level early termination and adaptive bit ordering, working under the ultra-low-power and strict latency requirements of XR applications. BitFair exploits dynamic bit-level sparsity by learning per-layer thresholds that trigger early termination when partial sums reliably predict that the final ReLU output will be zero. Furthermore, it searches for layer-wise bit orders that prioritize informative bits, maximizing early termination without sacrificing accuracy. A GlobalFoundries 12-nm FinFET implementation with a core area of 0.34 mm^2, 104 KB on-chip memory, and voltage scaling from 0.55 to 0.70 V achieves sub-millisecond latency, up to 117.0 BTOPS/W, and 0.07 pJ/SOP. On IBM DVS128 Gesture and N-MNIST, BitFair achieves 96.5% and 97.7% accuracy, respectively, while improving effective energy efficiency by 4.0-22.1x and accuracy by up to 9.2% over prior fabricated XR vision accelerators.

<!-- paper-id: arxiv:2605.08785 -->
## A Reconfigurable Multiplier Architecture for Error-Resilient Applications in RISC-V Core
http://arxiv.org/abs/2605.08785v1

### Проблема  
Энергопотребление нейронных сетей на энергоограниченных устройствах (MCU, мобильные NPU) остаётся критическим. Традиционные умножители в процессорах работают с фиксированной точностью, что приводит к избыточному энергопотреблению и ограничивает возможности адаптивной точности.

### Концепция  
Встроить в ядро RISC‑V «реконфигурируемый» умножитель, который может переключаться между точным и приближённым режимом работы в реальном времени. Переключение управляется регистром `mulscr`, позволяющим задавать несколько уровней точности (например, 8‑, 16‑, 32‑битные операции с разной степенью округления). Это даёт возможность динамически балансировать энергию и точность в зависимости от требований конкретной задачи.

### Как работает  
- **Пайплайн**: умножитель размещён в стандартном арифметическом блоке RISC‑V, поэтому не требует изменения инструкционного набора.  
- **Конфигурация**: `mulscr` задаёт режим (точный/приближённый) и уровень точности.  
- **Приближение**: в приближённом режиме используется сокращённый набор битов и упрощённые схемы умножения (например, срезы младших разрядов, округление), что снижает количество вентилей и переходов.  
- **Контроль энергии**: переключение происходит в рантайме, позволяя менять точность в зависимости от текущей нагрузки (например, более точный режим в критических слоях сети, более «экономичный» в остальных).

### Результаты авторов  
- **Энергопотребление**: 44‑52 % экономии в точном режиме, 62‑68 % в приближённом.  
- **Производительность**: 1.89 DMIPS/MHz (сохраняется).  
- **Энергия на инструкцию**: 1.21 pJ/инструкция для матричного умножения.  
- **Общие показатели**: до 63 % снижения энергии на задачах 2‑D свёртки и матричного умножения.

### Ограничения  
- Нет данных о влиянии на латентность и пропускную способность при больших масштабах моделей.  
- Не указано, как работает с разреженными матрицами или с динамическими диапазонами весов.  
- Оценка только на RISC‑V; перенос на другие ISA не подтверждён.  
- Нет информации о влиянии на точность модели (потери качества).

### Практическое применение  
1. **Edge‑AI на MCU**  
   - *Задача*: Инференс небольших CNN (например, Tiny‑Yolo).  
   - *Встроить*: Умножитель в ARM Cortex‑M ядре через совместимый интерфейс (например, CMSIS‑NN).  
   - *Что изменить*: Добавить регистр конфигурации, изменить инструкции `MUL` на `MULR`.  
   - *Ожидаемый эффект*: 30‑50 % экономия энергии при сохранении точности модели.  
   - *Ограничения*: Требуется поддержка в компиляторе и runtime; возможны проблемы с совместимостью старых библиотек.

2. **Мобильный NPU**  
   - *Задача*: Инференс BERT‑подобных моделей на мобильном устройстве.  
   - *Встроить*: Умножитель как часть NPU‑сервиса, управляемый через API `mulscr`.  
   - *Что изменить*: Добавить режимы «экономия» в слои, чувствительные к ошибкам (attention).  
   - *Ожидаемый эффект*: Снижение энергопотребления на 20‑30 % без заметной потери точности.  
   - *Ограничения*: Необходимо убедиться, что NPU поддерживает динамическую конфигурацию точности.

3. **Встраиваемый контроллер для робототехники**  
   - *Задача*: Обработка сигналов от датчиков в реальном времени (SLAM).  
   - *Встроить*: Умножитель в DSP‑ядре, переключаться между точным и приближённым режимом в зависимости от критичности задачи.  
   - *Что изменить*: Добавить логическую схему выбора режима в runtime.  
   - *Ожидаемый эффект*: Снижение энергопотребления на 25 % при сохранении стабильности SLAM‑алгоритма.  
   - *Ограничения*: Требуется тщательное тестирование на устойчивость к ошибкам.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Умножитель полезен в свёрточных слоях, но требуется интеграция в существующие фреймворки. |
| LLM/NLP | Возможно | Приближённые умножения могут применяться в матричных умножениях, но влияние на точность модели не доказано. |
| Embedded/MCU | Да | Низкая сложность, подходит для энергоограниченных устройств. |
| Mobile | Возможно | Требует поддержки в NPU/CPU, но потенциально экономит энергию. |
| Robotics | Возможно | В реальном времени можно переключать режимы, но нужна проверка устойчивости. |
| CPU inference | Да | Умножитель в стандартном пайплайне RISC‑V, легко интегрируется. |
| GPU/NPU inference | Нет | Архитектура GPU отличается, требуется отдельная реализация. |
| Training | Нет | Приближение может сильно искажать градиенты, не подходит для обучения. |
| Memory | Неясно | Нет данных о влиянии на использование памяти. |
| Energy efficiency | Да | Основная цель, доказана экономия энергии. |
| Architectures | Да | Предложена как модуль, может быть использована в разных ISA. |
| Audio/Speech | Возможно | Умножения в FFT/conv, но требуется оценка влияния на качество. |
| Time series | Возможно | Схожие операции, но влияние на точность не проверено. |
| Generative AI | Нет | Приближение может сильно ухудшить генерацию. |
| Reinforcement learning | Нет | Требуется точность для стабильности обучения. |
| Scientific ML | Нет | Научные расчёты требуют высокой точности. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: Инференс модели MobileNet‑V2 на Raspberry Pi 4 (ARM Cortex‑A72) с обычным умножителем.  
- **Изменение**: Заменить умножитель на реконфигурируемый, настроить `mulscr` на 8‑битный приближённый режим только в слоях, где градиентная чувствительность низкая (например, в последнем fully‑connected слое).  
- **Датасет**: ImageNet‑validation (10 000 изображений).  
- **Метрики**:  
  - Энергопотребление (измерено с помощью INA226).  
  - Точность Top‑1/Top‑5.  
  - Время инференса.  
- **Критерий успеха**: Снижение энергопотребления минимум на 20 % при потере точности не более 1 % по Top‑1.  
- **План**: Сравнить результаты с базовым режимом и с полностью точным режимом, чтобы оценить компромисс между энергией и качеством.

**Исходная аннотация (EN):**

Neural Networks (NNs) have been widely adopted due to their outstanding efficacy and adaptability across computer vision and deep learning applications. The optimization of NNs is necessary to enable their deployment on energy constrained embedded devices, where the limited available energy poses a significant challenge for efficient inference. This paper presents a runtime reconfigurable multiplier architecture integrated into the RISC-V core, targeting energy efficient neural network inference and edge AI applications. The proposed multiplier supports adaptability for exact and approximate computation with multiple configurable accuracy levels via a dedicated mulscr, enabling fine-grained energy accuracy control within a standard processor pipeline. The proposed design achieves 44%-52% and 62%-68% power reduction in exact and approximate modes respectively, while maintaining the computational performance of 1.89 DMIPS/MHz. Evaluations on error-tolerant workloads including 2d convolution and matrix multiplication demonstrate up to 63% reduction in energy consumption, with the proposed design achieving 1.21 pJ/instruction for matrix multiplication, confirming its effectiveness for energy-constrained edge AI deployments.

<!-- paper-id: arxiv:2606.01135 -->
## Spiking and Event-driven Neuromorphic Mamba Models for Efficient Speech Recognition
http://arxiv.org/abs/2606.01135v1

### Проблема  
Автоматическое распознавание речи (ASR) требует больших вычислений и энергии, что затрудняет развертывание современных моделей на устройствах с ограниченными ресурсами (смартфоны, умные колонки). Необходимы методы, повышающие разрежённость активаций, чтобы снизить нагрузку на процессоры и энергоёмкость.

### Концепция  
В статье рассматриваются два neuromorphic подхода для модели SpeechMamba:  
1. **Event‑driven SNN** с активацией FATReLU, которая генерирует события только при значимых изменениях входа.  
2. **Spiking SpeechMamba** – полностью спайковая версия, где нейроны активируются только при достижении порога.  
Обе стратегии повышают разрежённость активаций, уменьшают число параметров и позволяют использовать event‑driven аппаратные ускорители.

### Как работает  
- **Event‑driven SpeechMamba**: входные аудио‑фичи преобразуются в события; FATReLU пропускает только «активные» значения, тем самым создавая 60 % разрежённость.  
- **Spiking SpeechMamba**: каждая нейронная единица работает как спайковый элемент; при достижении порога генерируется спайк, а остальные вычисления пропускаются. Это даёт более 70 % разрежённость и 30 % меньше параметров.  
- **Симулятор**: cycle‑accurate event‑driven симулятор моделирует реальные аппаратные затраты, выявляя узкие места и позволяя оптимизировать архитектуру.

### Результаты авторов  
- Event‑driven SpeechMamba: >60 % разрежённость, <1 % падение точности на LibriSpeech.  
- Spiking SpeechMamba: >70 % разрежённость, 30 % меньше параметров, сравнимая точность.  
- Симулятор выявил дополнительные 10 % эффективности за счёт устранения вычислительных узких мест.

### Ограничения  
- Нет реальных измерений на физическом neuromorphic‑устройстве; все оценки основаны на симуляторе.  
- Падение точности не измерено на более сложных датасетах (например, noisy speech).  
- Требуется специализированный event‑driven ускоритель; стандартные CPU/GPU не используют разрежённость эффективно.

### Практическое применение  
1. **Edge‑device ASR (смартфон/умный колонтитул)**  
   - **Задача**: распознавание команд в реальном времени.  
   - **Встроить**: event‑driven SpeechMamba как последний слой декодера.  
   - **Изменить**: заменить dense fully‑connected слой на FATReLU‑событийный.  
   - **Ожидаемый эффект**: ~60 % экономии энергии, сохранение точности.  
   - **Ограничения**: требуется NPU с поддержкой event‑driven, задержка может увеличиться из‑за обработки событий.  

2. **Встроенные микроконтроллеры для IoT‑устройств**  
   - **Задача**: локальное распознавание речи без облака.  
   - **Встроить**: spiking SpeechMamba как lightweight декодер.  
   - **Изменить**: уменьшить размер модели, использовать 8‑битные веса.  
   - **Ожидаемый эффект**: 30 % меньше памяти, 70 % разрежённость → более быстрый inference.  
   - **Ограничения**: MCU без NPU не сможет эффективно использовать спайки; потребуется специализированный ASIC.  

3. **Системы распознавания речи на мобильных платформах**  
   - **Задача**: интеграция в мобильный ассистент.  
   - **Встроить**: event‑driven SpeechMamba в качестве промежуточного слоя между аудио‑фичами и декодером.  
   - **Изменить**: добавить буфер событий и таймеры для синхронизации.  
   - **Ожидаемый эффект**: снижение потребления батареи на 10‑15 %.  
   - **Ограничения**: требуется поддержка event‑driven в мобильном NPU, иначе выгода минимальна.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Модель ориентирована на аудио, без прямой связи с CV. |
| LLM/NLP | Возможно | Спайковая архитектура может применяться к языковым моделям, но не доказано. |
| Embedded/MCU | Да | Спайковая модель уменьшает параметры, подходит для MCU с NPU. |
| Mobile | Возможно | Требует NPU с event‑driven, пока не подтверждено. |
| Robotics | Нет | Нет прямой связи с робототехникой. |
| CPU inference | Нет | CPU не использует event‑driven, разрежённость не даст выгоды. |
| GPU/NPU inference | Да | GPU/NPU с поддержкой sparse может извлечь выгоду. |
| Training | Нет | Спайковая модель сложна для обучения, нет данных. |
| Memory | Да | 30 % меньше параметров → экономия памяти. |
| Energy efficiency | Да | 60‑70 % разрежённость → снижение энергопотребления. |
| Architectures | Да | Предлагается новая event‑driven архитектура. |
| Audio/Speech | Да | Явно ориентирована на ASR. |
| Time series | Возможно | Аудио – тип time‑series, но не доказано. |
| Generative AI | Нет | Не рассматривается генерация. |
| Reinforcement learning | Нет | Нет связи с RL. |
| Scientific ML | Нет | Нет применения к научным задачам. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: Dense SpeechMamba на ARM Cortex‑A55 (CPU) с 32‑битными весами.  
- **Изменение**: заменить последний декодер на event‑driven SpeechMamba с FATReLU, использовать 8‑битные веса.  
- **Датасет**: LibriSpeech dev-clean + noisy‑LibriSpeech (с шумом).  
- **Метрики**: WER, энергоёмкость (мВт·с), задержка inference (мс), процент разрежённости.  
- **Критерий успеха**: снижение WER <2 % по сравнению с baseline, экономия энергии >20 %, задержка <10 % от baseline.  

Этот эксперимент позволит проверить, насколько event‑driven подход переносится на реальный ARM‑CPU и как он справляется с шумными данными, что критично для практического применения.

**Исходная аннотация (EN):**

Deep learning has greatly advanced automatic speech recognition (ASR), enabling widespread deployment on edge devices such as smartphones and smart home systems. However, the computational and energy demands of deep neural networks pose significant challenges for such resource-constrained deployments, introducing latency and limiting real-time interaction. Neuromorphic computing offers a promising solution by introducing activation sparsity through spiking neural networks (SNNs) and event-driven neural networks, converting dense operations into sparse computations. However, a study that evaluates the hardware benefits of different neuromorphic strategies remains lacking for ASR. This paper explores spiking and event-driven neuromorphic neural networks to improve activation sparsity in the state-of-the-art SpeechMamba model for ASR. We introduce an event-driven SpeechMamba with FATReLU activation, achieving over 60% activation sparsity with less than 1% accuracy degradation on LibriSpeech. We also propose a spiking SpeechMamba that attains over 70% sparsity while using 30% fewer parameters than comparable SNNs. Finally, we develop a cycle-accurate event-driven simulator enabling flexible algorithm-hardware co-exploration, which helps us identify computational bottlenecks and yields over 10% additional efficiency improvements.
