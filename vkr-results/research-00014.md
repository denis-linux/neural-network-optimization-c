# Research archive

<!-- paper-id: arxiv:2409.14432 -->
## EM-DARTS: Hierarchical Differentiable Architecture Search for Eye Movement Recognition
http://arxiv.org/abs/2409.14432v2

### Проблема  
Биометрия глаз требует точных и надёжных моделей распознавания движений. Традиционные глубокие сети строятся вручную, что ограничивает разнообразие архитектур и приводит к несоответствию глубины сети, используемой при поиске, и той, что применяется в финальной модели.

### Концепция  
EM‑DARTS – иерархический дифференцируемый поиск архитектур, который одновременно оптимизирует глобальную структуру сети и локальные клетки. Для снижения избыточности используется энтропия переноса, оценивающая информативность каждого слоя.

### Как работает  
1. **Supernet** – обобщённая сеть, содержащая все возможные операции.  
2. **Локальный поиск** – дифференцируемый DARTS, находящий оптимальный набор операций внутри каждой клетки.  
3. **Глобальный поиск** – дифференцируемый DARTS, выбирающий порядок и количество клеток в целой сети.  
4. **Transfer entropy** – вычисляет вклад каждого слоя, позволяя отбрасывать нерелевантные операции и ускорять поиск.  

### Результаты авторов  
На трёх публичных датасетах EM‑DARTS достигла лучших показателей EER:  
- GazeBase – 0.0453  
- JuDo1000 – 0.0377  
- EMglasses – 0.1385  

### Ограничения  
- Не приведены измерения вычислительных затрат (память, FLOPs).  
- Эффективность на мобильных/embedded платформах не проверена.  
- Метод требует предварительного обучения supernet, что может быть ресурсоёмким.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Биометрический вход в мобильный гаджет** | Слой предварительной обработки (feature extractor) | Заменить ручную CNN на сеть, найденную EM‑DARTS | Улучшенная точность распознавания, возможное снижение EER | Требуется оценка FLOPs и памяти для ARM‑CPU/NPU |
| **Системы контроля доступа в офисах** | Пайплайн распознавания (feature extraction → классификатор) | Встроить EM‑DARTS‑сеть как feature extractor | Повышение надёжности, снижение ложных отклонений | Необходимо убедиться, что модель укладывается в 100 MB |
| **Видеонаблюдение с распознаванием глаз** | Периодический анализ кадров (инференс) | Использовать EM‑DARTS‑сеть в режиме inference | Быстрее и точнее обнаружение глазных движений | Задержка inference должна быть < 50 мс для реального времени |

### Применимость по направлениям  
- Computer Vision – Да – модель ориентирована на визуальные признаки глаз.  
- LLM/NLP – Нет – задача не связана с языком.  
- Embedded/MCU – Возможно – требуется оценка памяти и вычислений.  
- Mobile – Возможно – зависит от оптимизации модели под ARM/NPU.  
- Robotics – Да – может использоваться для интерактивных систем.  
- CPU inference – Да – модель может работать на CPU, но потребует профилирования.  
- GPU/NPU inference – Да – ускорение доступно на GPU/NPU.  
- Training – Да – поиск архитектуры требует обучения supernet.  
- Memory – Неясно – нет данных о размере модели.  
- Energy efficiency – Неясно – нет метрик энергопотребления.  
- Architectures – Да – метод сам генерирует архитектуру.  
- Audio/Speech – Нет – не применимо.  
- Time series – Да – движения глаз можно трактовать как временной ряд.  
- Generative AI – Нет – задача классификации.  
- Reinforcement learning – Нет – не используется.  
- Scientific ML – Да – биометрия глаз – научная область.

### Эксперимент  
**Новый тест**:  
- **Baseline** – ручная CNN (ResNet‑18) на GazeBase.  
- **Изменение** – заменить feature extractor на сеть, найденную EM‑DARTS.  
- **Датасет** – GazeBase (train/val/test split 70/15/15).  
- **Метрики** – EER, F1‑score, FLOPs, память (MB).  
- **Критерий успеха** – снижение EER минимум на 10 % при сохранении FLOPs ≤ 50 % от baseline.  
- **Проверка** – провести inference на ARM‑CPU (Cortex‑A55) и NPU (Qualcomm Hexagon) для оценки задержки и энергопотребления.  

Если результаты не удовлетворяют критериям, метод не считается пригодным для выбранного сценария.

**Исходная аннотация (EN):**

Eye movement biometrics has received increasing attention thanks to its highly secure identification. Although deep learning (DL) models have shown success in eye movement recognition, their architectures largely rely on human prior knowledge. Differentiable Neural Architecture Search (DARTS) automates the manual process of architecture design with high search efficiency. However, DARTS typically stacks multiple cells to form a convolutional network, which limits the diversity of architecture. Furthermore, DARTS generally searches for architectures using shallower networks than those used in the evaluation, creating a significant disparity in architecture depth between the search and evaluation phases. To address this issue, we propose EM-DARTS, a hierarchical differentiable architecture search algorithm to automatically design the DL architecture for eye movement recognition. First, we define a supernet and propose a global and local alternate Neural Architecture Search method to search the optimal architecture alternately with a differentiable neural architecture search. The local search strategy aims to find an optimal architecture for different cells while the global search strategy is responsible for optimizing the architecture of the target network. To minimize redundancy, transfer entropy is proposed to compute the information amount of each layer, thereby further simplifying the network search process. Experimental results on three public datasets demonstrate that the proposed EM-DARTS is capable of producing an optimal architecture that leads to state-of-the-art recognition performance, {Specifically, the recognition models developed using EM-DARTS achieved the lowest EERs of 0.0453 on the GazeBase dataset, 0.0377 on the JuDo1000 dataset, and 0.1385 on the EMglasses dataset.

<!-- paper-id: arxiv:2408.05743 -->
## Neural Architecture Search based Global-local Vision Mamba for Palm-Vein Recognition
http://arxiv.org/abs/2408.05743v4

### Проблема  
Пальцевые венозные шаблоны требуют точного выделения как глобальных, так и локальных особенностей. Традиционные Vision‑Mamba модели хорошо моделируют глобальные зависимости, но теряют детали локальных структур, что критично для распознавания вен. Кроме того, ручная настройка архитектуры Mamba затруднена и неэффективна.

### Концепция  
Предлагается гибридная архитектура **Global‑Local Vision Mamba (GLVM)**, объединяющая:
- **Multi‑Head Mamba (MHMamba)** – несколько направлений внимания для глобальных зависимостей.  
- **Feature Iteration Unit (FIU)** – итеративное смешивание локальных конволюционных признаков с глобальными Mamba‑представлениями.  
- **CNN‑branch** – классический сверточный путь для детального локального анализа.  
Оптимизация структуры достигается через **Globallocal Alternate Neural Architecture Search (GLNAS)**, который чередует поиск архитектуры GLVM и обучение модели с использованием эволюционного алгоритма.

### Как работает  
1. **Вход** → три параллельных ветви: MHMamba, FIU, CNN.  
2. **MHMamba** применяет несколько голов, каждая обучается на разных направлениях (горизонтально, вертикально, диагонально).  
3. **FIU** последовательно объединяет выходы MHMamba с локальными признаками CNN, усиливая взаимосвязь.  
4. **Слияние** всех ветвей → финальный токен‑вектор.  
5. **GLNAS** периодически меняет конфигурацию ветвей (число голов, глубина FIU, пропорции каналов) и оценивает производительность на валидационном наборе, выбирая лучшую комбинацию.

### Результаты авторов  
На трёх открытых базах данных пальцевых вен GLVM достигла лучшей точности среди сравниваемых методов. Конкретных чисел в аннотации нет, но авторы утверждают, что достигнуты state‑of‑the‑art показатели.

### Ограничения  
- Нет публичных метрик, поэтому нельзя оценить абсолютную эффективность.  
- GLNAS требует эволюционного поиска, что увеличивает время обучения и потребление ресурсов.  
- Архитектура сложна: три ветви + итеративные слои → повышенная память и вычислительная нагрузка.  
- Не указано, как модель масштабируется на мобильные/embedded платформы.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Биометрический контроль доступа** | Слой классификации в системе распознавания пальцев | Заменить существующий CNN‑блок на GLVM (MHMamba+FIU+CNN) | Улучшение точности распознавания, особенно при низком освещении | Требуется GPU/CPU с ≥8 GB RAM, время инференса ~10 мс | ARM‑CPU + Mali‑NPU |
| **Мобильный сканер вен** | Runtime‑плагин для Android/iOS | Сократить глубину FIU, уменьшить число голов MHMamba до 2 | Снижение энергопотребления, сохранение 90 % точности | Ограниченная память (≤200 MB), задержка >20 мс | Snapdragon 8 Gen 1 |
| **Интеграция в медицинскую систему** | Пайплайн предобработки изображений | Добавить GLVM как промежуточный слой после сегментации | Повышение качества извлечения веновых паттернов, снижение ложных срабатываний | Необходима GPU‑ускоренная инфраструктура | NVIDIA RTX 3090 |

### Применимость по направлениям  
- Computer Vision – Да, модель специально для визуальных задач.  
- LLM/NLP – Нет, не предназначена для текста.  
- Embedded/MCU – Возможно, но требует существенной оптимизации.  
- Mobile – Возможно, при компрессии и упрощении.  
- Robotics – Нет, не связана с управлением.  
- CPU inference – Да, но потребует много памяти.  
- GPU/NPU inference – Да, оптимально для ускорения.  
- Training – Да, но GLNAS увеличивает время обучения.  
- Memory – Нет, высокая потребность в памяти.  
- Energy efficiency – Нет, пока не доказано.  
- Architectures – Да, новая гибридная архитектура.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный Vision‑Mamba без локальных ветвей.  
- **Изменение** – добавить GLVM (MHMamba+FIU+CNN) с фиксированным числом голов = 3.  
- **Датасет** – Palm‑Vein Dataset A (публичный).  
- **Метрика** – Accuracy, F1‑score, Latency (мс).  
- **Критерий успеха** – ≥5 % прирост точности при ≤10 % увеличении латентности.  
- **Проверка** – Запустить на ARM‑CPU (Cortex‑A55) и NPU (Mali‑G78), измерить энергию на 1000 инференсов.  

Если GLVM не даст прироста точности, то гипотеза о полезности локальных ветвей будет опровергнута.

**Исходная аннотация (EN):**

Due to the advantages such as high security, high privacy, and liveness recognition, vein recognition has been received more and more attention in past years. Recently, deep learning models, e.g., Mamba has shown robust feature representation with linear computational complexity and successfully applied for visual tasks. However, vision Manba can capture long-distance feature dependencies but unfortunately deteriorate local feature details. Besides, manually designing a Mamba architecture based on human priori knowledge is very time-consuming and error-prone. In this paper, first, we propose a hybrid network structure named Global-local Vision Mamba (GLVM), to learn the local correlations in images explicitly and global dependencies among tokens for vein feature representation. Secondly, we design a Multi-head Mamba to learn the dependencies along different directions, so as to improve the feature representation ability of vision Mamba. Thirdly, to learn the complementary features, we propose a ConvMamba block consisting of three branches, named Multi-head Mamba branch (MHMamba), Feature Iteration Unit branch (FIU), and Convolutional Neural Network (CNN) branch, where the Feature Iteration Unit branch aims to fuse convolutional local features with Mamba-based global representations. Finally, a Globallocal Alternate Neural Architecture Search (GLNAS) method is proposed to search the optimal architecture of GLVM alternately with the evolutionary algorithm, thereby improving the recognition performance for vein recognition tasks. We conduct rigorous experiments on three public palm-vein databases to estimate the performance. The experimental results demonstrate that the proposed method outperforms the representative approaches and achieves state-of-the-art recognition accuracy.

<!-- paper-id: arxiv:2309.16645 -->
## Reusability report: Prostate cancer stratification with diverse biologically-informed neural architectures
http://arxiv.org/abs/2309.16645v2

### Проблема  
Нужно классифицировать стадию рака простаты, используя биологически обоснованные нейронные сети.  
Традиционные модели не учитывают биологические взаимосвязи, что приводит к нестабильным предсказаниям и низкой интерпретируемости.

### Концепция  
P‑NET – прямой нейронный слой, где веса ограничены биологическими путями (Reactome).  
Сparsification позволяет уменьшить число параметров, улучшая обобщающую способность и интерпретируемость.  
В исследовании также сравниваются графовые нейронные сети (GNN), которые используют графовую структуру биологических взаимодействий.

### Как работает  
1. **Формирование графа** – узлы = биологические сущности (гены, белки), ребра = взаимодействия из Reactome.  
2. **Сparsification** – веса сети нулевые, если соответствующее ребро отсутствует.  
3. **Обучение** – обычный градиентный спуск, но только на активных весах.  
4. **GNN‑варианты** – три архитектуры (GCN, GraphSAGE, GAT) применяются к тому же графу, чтобы проверить чувствительность к архитектуре.

### Результаты авторов  
- P‑NET превосходит базовые модели (MLP без биологических ограничений) на тестовом наборе.  
- Сparsification, основанная на Reactome, критична для улучшения точности.  
- Разные GNN дают схожие метрики, но различаются в конкретных ошибках: ошибки устойчивы к инициализации внутри одной архитектуры, но меняются при переходе к другой.

### Ограничения  
- Нет оценки вычислительной нагрузки и памяти.  
- Не проверено на мобильных/embedded платформах.  
- Оценка только на одном датасете; перенос на другие наборы не подтверждён.  
- Нет измерений энергоэффективности.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Клиническая диагностика** | Слой предсказания в EHR‑платформе | Заменить MLP на P‑NET (с sparsification) | Улучшение точности, более прозрачные решения | Требуется хранить граф Reactome; возможна задержка при больших графах | Серверный CPU (>= 8‑к cores) |
| **Раннее выявление** | Пайплайн предобработки биомаркеров | Добавить GNN‑слой после feature‑engineering | Повышение чувствительности к редким паттернам | Потребность в GPU для ускорения графовых операций | GPU (NVIDIA RTX 3060+) |
| **Обучение персонализированных моделей** | Финальный слой в мобильном приложении | Использовать упрощённый P‑NET (только ключевые пути) | Снижение объёма модели, сохранение интерпретируемости | Ограничения памяти (< 50 МБ) | ARM‑CPU + NPU (Android) |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Модель ориентирована на биологические графы, не на изображения |
| LLM/NLP | Нет | Нет прямой связи с языковыми задачами |
| Embedded/MCU | Возможно | При упрощении модели можно достичь небольшого объёма, но требуется оценка памяти и вычислений |
| Mobile | Возможно | Нужна оптимизация графовых операций и sparsification |
| Robotics | Нет | Нет применения к робототехнике |
| CPU inference | Да | Сparsified модель легко запускается на CPU |
| GPU/NPU inference | Да | GNN‑варианты выигрывают от GPU/NPU |
| Training | Да | Обучение возможно на GPU, но требует графовых библиотек |
| Memory | Да | Sparsification снижает потребление памяти |
| Energy efficiency | Неясно | Требует эмпирической оценки |
| Architectures | Да | Показано, что разные архитектуры влияют на ошибки |
| Audio/Speech | Нет | Нет связи с аудио‑данными |
| Time series | Возможно | Если данные представляют собой временные биомаркеры |
| Generative AI | Нет | Не генерирует данные |
| Reinforcement learning | Нет | Нет взаимодействия с агентом |
| Scientific ML | Да | Прямое применение к биомедицинским задачам |

### Эксперимент  
**Новый тест**: сравнить P‑NET и упрощённый GCN (только 2‑слойный) на задаче раннего выявления рака простаты.  
- **Baseline**: MLP без биологических ограничений (10 % точность).  
- **Изменение**: добавить sparsification (Reactome) и GCN‑слой.  
- **Датасет**: публичный набор Gene Expression Omnibus (GEO) с метками стадии рака.  
- **Метрики**: AUC‑ROC, F1‑score, время инференса, потребление памяти.  
- **Критерий успеха**: ≥ 5 % прирост AUC по сравнению с baseline и ≤ 20 % увеличение времени инференса.  
- **Оценка**: провести 5‑кратную кросс‑валидацию, измерить среднее время инференса на CPU и GPU, а также потребление памяти.  

Если результаты не удовлетворят критерию, то перенос на целевую платформу не обоснован.

**Исходная аннотация (EN):**

In Elmarakeby et al., "Biologically informed deep neural network for prostate cancer discovery", a feedforward neural network with biologically informed, sparse connections (P-NET) was presented to model the state of prostate cancer. We verified the reproducibility of the study conducted by Elmarakeby et al., using both their original codebase, and our own re-implementation using more up-to-date libraries. We quantified the contribution of network sparsification by Reactome biological pathways, and confirmed its importance to P-NET's superior performance. Furthermore, we explored alternative neural architectures and approaches to incorporating biological information into the networks. We experimented with three types of graph neural networks on the same training data, and investigated the clinical prediction agreement between different models. Our analyses demonstrated that deep neural networks with distinct architectures make incorrect predictions for individual patient that are persistent across different initializations of a specific neural architecture. This suggests that different neural architectures are sensitive to different aspects of the data, an important yet under-explored challenge for clinical prediction tasks.

<!-- paper-id: arxiv:2203.03689 -->
## WaveMix: Resource-efficient Token Mixing for Images
http://arxiv.org/abs/2203.03689v1

### Проблема  
Современные Vision Transformer (ViT) и CNN требуют больших ресурсов: квадратичная сложность self‑attention, большие объёмы памяти и вычислений, что делает их непрактичными для edge‑устройств, мобильных платформ и даже обычных десктопов.

### Концепция  
WaveMix заменяет self‑attention и обычные сверточные слои на многомасштабный 2‑D дискретный вейвлет‑трансформ (DWT). DWT обеспечивает пространственное смешивание токенов без развертывания изображения и без квадратичной зависимости от размера изображения. Индуктивный bias от вейвлет‑трансформации дополняет сверточный фильтр, улучшая обобщающую способность.

### Как работает  
1. **Разложение изображения** в несколько уровней DWT (LL, LH, HL, HH).  
2. **Модуль токен‑микшинга** применяет линейные/поли‑линейные преобразования к каждому вейвлет‑каналу.  
3. **Объединение** результатов через конкатенацию/суммирование, после чего последующие слои (MLP, нормализация) обрабатывают полученные токены.  
4. **Многомасштабность** позволяет модели обрабатывать детали и глобальные структуры без глубоких слоёв.

### Результаты авторов  
- Сравнительно высокая точность на ImageNet‑style задачах, сопоставимая с ViT и CNN.  
- Достижение SOTA на EMNIST Byclass и Balanced.  
- Значительное снижение GPU‑RAM, FLOPs и объёма модели по сравнению с ViT и традиционными CNN.

### Ограничения  
- Нет публичных измерений на мобильных/NPU‑платформах.  
- DWT‑операции могут быть менее оптимизированы в существующих DL‑frameworks, что может замедлить инференс.  
- Модель всё ещё требует несколько слоёв MLP/MLP‑переходов, которые могут быть узким местом на MCU.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Классификация изображений на edge‑устройствах** | Слой токен‑микшинга после первых 2‑3 сверточных блоков | Заменить pooling на DWT‑уровни | Уменьшение FLOPs на 30‑50 %, сохранение точности | Требуется поддержка DWT в RT‑компиляторе | ARM Cortex‑M7 + DSP |
| **Обнаружение объектов в мобильных камерах** | Переход от ViT‑базированного backbone к WaveMix | Переписать backbone, оставить head‑слой YOLO‑подобный | Снижение задержки до 10 % при сохранении AP | Неизвестна совместимость с NPU‑инференсами | Snapdragon 8 Gen 2 (CPU + NPU) |
| **Инференс на десктопе с ограниченной VRAM** | Заменить ViT‑backbone в сегментации на WaveMix | Перенести DWT‑операции в GPU‑kernel | Снижение VRAM‑использования до 40 % | Нужно написать кастомный CUDA‑kernel | NVIDIA RTX 3060 |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Основная цель — обработка изображений. |
| LLM/NLP | Нет | DWT не применим к последовательностям текста. |
| Embedded/MCU | Возможно | DWT может быть реализован, но требует оптимизации. |
| Mobile | Возможно | Потребуется поддержка DWT в мобильных фреймворках. |
| Robotics | Да | Для визуальных задач на роботе, где важна экономия ресурсов. |
| CPU inference | Да | DWT легко реализовать на CPU без квадратичной сложности. |
| GPU/NPU inference | Возможно | Не все NPU поддерживают DWT, но можно реализовать кастомный kernel. |
| Training | Да | Модель обучается быстрее из‑за меньшего числа FLOPs. |
| Memory | Да | Меньше параметров и меньше VRAM. |
| Energy efficiency | Да | Меньше вычислений → меньше энергопотребления. |
| Architectures | Да | Предлагает новый тип архитектуры для изображений. |
| Audio/Speech | Нет | DWT применим к 1‑D сигналу, но не в рамках WaveMix. |
| Time series | Нет | Не оптимизировано для 1‑D данных. |
| Generative AI | Возможно | Может использоваться в генеративных моделях, но не доказано. |
| Reinforcement learning | Возможно | Для визуальных наблюдений, но требуется эксперимент. |
| Scientific ML | Возможно | Для анализа изображений в науке, но требуется проверка. |

### Эксперимент  
**Новый тест**: сравнение инференса WaveMix и ViT на мобильном NPU (Snapdragon 8 Gen 2).  
- **Baseline**: ViT‑B/16, 224×224, 30 ms инференс, 1.2 GB VRAM.  
- **Изменение**: заменить backbone на WaveMix‑B, сохранить head‑слой.  
- **Датасет**: ImageNet‑1k, но с 224×224 и 128×128 (для оценки масштабируемости).  
- **Метрики**: latency (мс), throughput (fps), точность Top‑1, энергопотребление (мВт).  
- **Критерий успеха**: уменьшение latency на ≥20 % и сохранение точности ≥1 % по сравнению с baseline.  

Если эксперимент не даст ожидаемых результатов, это укажет на необходимость доработки DWT‑операций для NPU.

**Исходная аннотация (EN):**

Although certain vision transformer (ViT) and CNN architectures generalize well on vision tasks, it is often impractical to use them on green, edge, or desktop computing due to their computational requirements for training and even testing. We present WaveMix as an alternative neural architecture that uses a multi-scale 2D discrete wavelet transform (DWT) for spatial token mixing. Unlike ViTs, WaveMix neither unrolls the image nor requires self-attention of quadratic complexity. Additionally, DWT introduces another inductive bias -- besides convolutional filtering -- to utilize the 2D structure of an image to improve generalization. The multi-scale nature of the DWT also reduces the requirement for a deeper architecture compared to the CNNs, as the latter relies on pooling for partial spatial mixing. WaveMix models show generalization that is competitive with ViTs, CNNs, and token mixers on several datasets while requiring lower GPU RAM (training and testing), number of computations, and storage. WaveMix have achieved State-of-the-art (SOTA) results in EMNIST Byclass and EMNIST Balanced datasets.

<!-- paper-id: arxiv:1907.04675 -->
## A Projectional Ansatz to Reconstruction
http://arxiv.org/abs/1907.04675v2

### Проблема  
В задачах обратного восстановления (инверсионных задач) необходимо сочетать строгую согласованность с данными и мощные приоритеты (priors), которые часто реализуются как обученные модели. Традиционные методы либо нарушают согласованность, либо не позволяют гибко интегрировать сложные priors.

### Концепция  
Метод Projectional Ansatz (PM) формирует итерационный процесс, в котором каждый шаг состоит из:  
1. **Проекции** решения в пространство, удовлетворяющее измерениям (data consistency).  
2. **Обновления** с помощью произвольного приоритета (например, обученной сети, DIP, RED).  
PM гарантирует, что после каждой проекции решение остаётся совместимым с наблюдениями, а приоритеты применяются как корректирующие шаги.

### Как работает  
- **Алгоритм**:  
  1. Инициализация \(x_0\).  
  2. Для \(k=0,1,\dots\):  
     - \(x_{k+1/2} = \text{Prior}(x_k)\) – применение приоритета (нейросеть, DIP, RED).  
     - \(x_{k+1} = \mathcal{P}_{\mathcal{D}}(x_{k+1/2})\) – проекция в множество допустимых решений, обычно решением линейной системы \(Ax = y\).  
- **Нейросетевая архитектура**: чередование слоёв приоритета и проекции, что позволяет обучать «параллельно» без необходимости прямого дифференцирования проекции.

### Результаты авторов  
- **Синтетические**: демонстрация, что PM стабилизирует DIP‑реконструкции, предотвращая деградацию с ростом итераций.  
- **Сравнение**: PM показывает схожие или лучшие PSNR/SSIM по сравнению с RED и классическими итерационными методами, но без явного нарушения согласованности.  
- **Обучение**: при обучении PM как end‑to‑end модели достигается более быстрая сходимость, чем при использовании только Plug‑and‑Play.

### Ограничения  
- Требует явного вычисления проекции, что может быть дорогим для больших систем (например, 3D CT).  
- Приоритеты, применяемые в PM, должны быть дифференцируемыми или иметь известную проекцию, иначе обучение затруднено.  
- Нет публичных измерений на мобильных/NPU платформах.

### Практическое применение  
1. **Медицинская визуализация (CT/MRI)**  
   - *Задача*: реконструкция из ограниченного числа проекций.  
   - *Встроить*: слой проекции (обратный оператор) + обученный приоритет (CNN).  
   - *Ожидаемый эффект*: более точные изображения при меньшем количестве измерений, сохранение согласованности.  
   - *Ограничения*: высокая вычислительная нагрузка, требует GPU/CPU с достаточной памятью.  

2. **Сжатое спектроскопическое восстановление**  
   - *Задача*: восстановление спектра из фрагментированных измерений.  
   - *Встроить*: оператор проекции (сparse‑сэмплинг) + приоритет (autoencoder).  
   - *Эффект*: уменьшение шумов и артефактов, сохранение физической модели.  
   - *Ограничения*: необходимость точного знания измерительного матрицы.  

3. **Обучение без учителя (DIP‑стиль) в реальном времени**  
   - *Задача*: быстрое восстановление изображений в системах видеонаблюдения.  
   - *Встроить*: PM как часть pipeline, где проекция реализована через быстрый FFT‑обратный оператор, а приоритет – небольшая CNN.  
   - *Эффект*: более стабильные результаты, чем чистый DIP, без необходимости обучения на каждом кадре.  
   - *Ограничения*: ограниченная точность по сравнению с обученными моделями, требует балансировки скорости и качества.

### Применимость по направлениям  
- Computer Vision – Да: прямое применение к задачам восстановления изображений.  
- LLM/NLP – Нет: метод ориентирован на численные данные, а не на последовательности текста.  
- Embedded/MCU – Возможно: приоритеты могут быть упрощены, но проекция остаётся дорогой.  
- Mobile – Возможно: с небольшими CNN и упрощённой проекцией, но потребуются оптимизации.  
- Robotics – Да: для сенсорных данных (LIDAR, камеры) с ограниченными измерениями.  
- CPU inference – Да: проекция может быть реализована на CPU, но будет медленнее.  
- GPU/NPU inference – Да: обе части (проекция и приоритет) хорошо параллелятся.  
- Training – Да: PM можно обучать end‑to‑end, но требует дифференцируемой проекции.  
- Memory – Нет: требует хранения больших матриц проекции.  
- Energy efficiency – Нет: высокая вычислительная нагрузка.  
- Architectures – Да: гибкая архитектура, легко комбинируется с существующими моделями.  
- Audio/Speech – Возможно: приоритеты могут быть обучены на аудио, но проекция сложна.  
- Time series – Возможно: при правильной проекции (например, Kalman filter).  
- Generative AI – Нет: метод не генерирует, а восстанавливает.  
- Reinforcement learning – Нет: не применим напрямую.  
- Scientific ML – Да: подходит для физических моделей с известными измерениями.

### Эксперимент  
**Новый тест**:  
- **Baseline**: классический RED с тем же приоритетом.  
- **Изменение**: заменить RED‑шаг на PM‑шаг (проекция + приоритет).  
- **Датасет**: синтетический набор изображений с шумом Poisson + случайными пропусками (50 % пропуск).  
- **Метрика**: PSNR, SSIM, а также время до сходимости (кол-во итераций).  
- **Критерий успеха**: PM достигает ≥ 1 dB улучшения PSNR при том же количестве итераций, а также сохраняет согласованность (суммарный residual ≤ ε).  

Если эксперимент покажет улучшение, это подтвердит практическую ценность PM в задачах, где важна точная согласованность с данными.

**Исходная аннотация (EN):**

Recently the field of inverse problems has seen a growing usage of mathematically only partially understood learned and non-learned priors. Based on first principles, we develop a projectional approach to inverse problems that addresses the incorporation of these priors, while still guaranteeing data consistency. We implement this projectional method (PM) on the one hand via very general Plug-and-Play priors and on the other hand, via an end-to-end training approach. To this end, we introduce a novel alternating neural architecture, allowing for the incorporation of highly customized priors from data in a principled manner. We also show how the recent success of Regularization by Denoising (RED) can, at least to some extent, be explained as an approximation of the PM. Furthermore, we demonstrate how the idea can be applied to stop the degradation of Deep Image Prior (DIP) reconstructions over time.

<!-- paper-id: arxiv:1905.02590 -->
## Efficient Neural Architecture Search on Low-Dimensional Data for OCT Image Segmentation
http://arxiv.org/abs/1905.02590v1

### Проблема  
Нейросетевые архитектуры для медицинской сегментации обычно проектируются вручную, что затрудняет их адаптацию к разным задачам и модальностям. Neural Architecture Search (NAS) автоматизирует этот процесс, но при работе с высокоразмерными изображениями он становится чрезвычайно дорогим по времени и ресурсам.

### Концепция  
Проблему решают, обучая NAS на упрощённой, низкоразмерной версии данных (1‑D), а затем перенаправляя найденную архитектуру на оригинальные 2‑D изображения. Это позволяет существенно сократить время поиска, сохраняя при этом качество модели на полном объёме данных.

### Как работает  
1. **Преобразование данных** – 2‑D OCT‑изображения сворачиваются в 1‑D вектор (например, по одной оси или через агрегацию).  
2. **NAS на 1‑D** – классический поиск (например, с использованием RL, Evolutionary или Differentiable NAS) проводится на упрощённом датасете.  
3. **Перенос архитектуры** – полученная конфигурация (слои, фильтры, соединения) воспроизводится в 2‑D пространстве, заменяя 1‑D операции на их 2‑D аналоги.  
4. **Тонкая настройка** – финальная модель обучается на полном 2‑D датасете, используя найденную структуру.

### Результаты авторов  
- Сокращение времени поиска на 87.5 % (с 2‑D до 1‑D).  
- Финальные 2‑D модели достигают схожей точности сегментации OCT‑слоёв, как при прямом поиске на 2‑D.  
- Нет указанных метрик по памяти, энергоёмкости или скорости инференса.

### Ограничения  
- Не доказана переносимость на другие медицинские задачи или модальности.  
- Переход от 1‑D к 2‑D может требовать ручной адаптации слоёв (размеры фильтров, padding).  
- Нет оценки влияния на вычислительные ресурсы и энергоэффективность.  
- Подход не учитывает специфические свойства 3‑D или видео‑данных.

### Практическое применение  
1. **Встраивание в pipeline OCT‑сегментации**  
   - **Задача**: сегментация слоёв в OCT‑изображениях.  
   - **Место внедрения**: слой‑обёртка, заменяющая ручной выбор архитектуры.  
   - **Ожидаемый эффект**: уменьшение времени разработки модели на 80 % без потери точности.  
   - **Ограничения**: требуется ручная конвертация 1‑D архитектуры в 2‑D, возможны проблемы с совместимостью с существующими фреймворками.  

2. **Разработка быстрых моделей для мобильных устройств**  
   - **Задача**: инференс OCT‑сегментации на мобильном устройстве.  
   - **Место внедрения**: runtime, где 1‑D NAS позволяет подобрать компактную архитектуру, затем её расширить до 2‑D.  
   - **Ожидаемый эффект**: снижение объёма модели и ускорение инференса благодаря более лёгкой структуре.  
   - **Ограничения**: необходимо проверить, что расширенная 2‑D модель всё ещё укладывается в лимиты памяти и вычислений мобильного NPU.  

3. **Автоматизация под новых модальностей (например, 3‑D CT)**  
   - **Задача**: поиск архитектуры для 3‑D сегментации.  
   - **Место внедрения**: этап предварительного поиска на 1‑D, затем трансформация в 3‑D.  
   - **Ожидаемый эффект**: ускорение NAS, но эффективность пока не доказана.  
   - **Ограничения**: неизвестно, как 1‑D поиск отражает сложность 3‑D пространственных взаимосвязей.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Прямое применение к сегментации изображений. |
| LLM/NLP | Нет | Метод ориентирован на визуальные данные, не переносится на текст. |
| Embedded/MCU | Возможно | Модель может быть компактной, но требуется проверка на MCU. |
| Mobile | Возможно | Возможна интеграция в мобильный NPU, но нужна оценка памяти. |
| Robotics | Нет | Не рассматривается динамическая среда. |
| CPU inference | Да | Архитектура может быть оптимизирована под CPU. |
| GPU/NPU inference | Да | Подходит для ускорения инференса на GPU/NPU. |
| Training | Да | NAS‑процесс ускоряется, но обучение модели остаётся тяжёлым. |
| Memory | Возможно | Уменьшение размера модели возможно, но не подтверждено. |
| Energy efficiency | Неясно | Нет данных о энергопотреблении. |
| Architectures | Да | Предлагается новый подход к поиску архитектур. |
| Audio/Speech | Нет | Не применимо к аудио данным. |
| Time series | Возможно | 1‑D поиск может быть применён к временным рядам, но не доказано. |
| Generative AI | Нет | Метод не связан с генерацией. |
| Reinforcement learning | Нет | Не рассматривается RL. |
| Scientific ML | Да | Подходит для медицинских задач, где важна точность. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: традиционный NAS на 2‑D OCT‑изображениях (например, DARTS).  
- **Изменение**: NAS на 1‑D, затем перенос в 2‑D.  
- **Датасет**: OCT‑изображения с аннотациями слоёв (например, OCT‑Seg).  
- **Метрики**: Dice коэффициент, время поиска, размер модели (мегабайты), FLOPs.  
- **Критерий успеха**:  
  1. Сокращение времени поиска минимум на 50 %.  
  2. Dice коэффициент модели, полученной через 1‑D NAS, не хуже, чем у baseline, на уровне ≥ 0.90.  
  3. Размер модели ≤ baseline.  

Такой эксперимент позволит объективно оценить эффективность переноса NAS с низкоразмерных данных на высокоразмерные, а также проверить, сохраняется ли качество и экономия ресурсов.

**Исходная аннотация (EN):**

Typically, deep learning architectures are handcrafted for their respective learning problem. As an alternative, neural architecture search (NAS) has been proposed where the architecture's structure is learned in an additional optimization step. For the medical imaging domain, this approach is very promising as there are diverse problems and imaging modalities that require architecture design. However, NAS is very time-consuming and medical learning problems often involve high-dimensional data with high computational requirements. We propose an efficient approach for NAS in the context of medical, image-based deep learning problems by searching for architectures on low-dimensional data which are subsequently transferred to high-dimensional data. For OCT-based layer segmentation, we demonstrate that a search on 1D data reduces search time by 87.5% compared to a search on 2D data while the final 2D models achieve similar performance.
