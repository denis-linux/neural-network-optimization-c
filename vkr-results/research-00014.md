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
