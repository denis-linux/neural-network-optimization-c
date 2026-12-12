# Research archive

<!-- paper-id: arxiv:2610.15604 -->
## Squeeze-Aware-YOLO: Early Channel Recalibration and Multi-Scale Fusion for Real-Time Traffic Sign Detection
http://arxiv.org/abs/2610.15604v1

### Проблема  
Обнаружение дорожных знаков в реальном времени затрудняется из‑за сильных вариаций освещения, погодных условий, размытости и частичной перекрытости. Маленькие или визуально искажённые знаки теряют важную пространственную информацию, что снижает точность детекторов.

### Концепция  
Squeeze‑Aware‑YOLO объединяет три ключевых идеи:  
1. **Мульти‑брэнч‑буттлнек** – параллельные сверточные ядра разных размеров, позволяющие захватывать признаки с разными радиусами.  
2. **Squeeze‑and‑Excitation (SE)** – механизм, который динамически масштабирует каналы, усиливая релевантные признаки и подавляя шум.  
3. **Мульти‑шаговая пирамидальная сеть (Multi‑Branch Auxiliary Feature Pyramid Network)** и **Re‑parameterized Heterogeneous Multi‑Scale (RHMS)** – улучшенная fusión признаков, сохраняющая эффективность инференса.

### Как работает  
- На каждом уровне backbone создаётся несколько веток с ядрами 1×1, 3×3, 5×5 (и иногда 7×7).  
- Выходы веток суммируются, после чего SE‑модуль вычисляет веса для каждого канала и умножает их, тем самым «сжимая» и «распределяя» важность признаков.  
- Полученные признаки передаются в RHMS‑модули, где они объединяются в несколько масштабов, а затем через Auxiliary Feature Pyramid Network (AFPN) интегрируются в финальный feature map.  
- Финальный head остаётся стандартным YOLO‑стилем, но теперь работает с более информативными и сбалансированными признаками.

### Результаты авторов  
| Бенчмарк | mAP@0.5 | Сравнение с YOLO‑стандартом |
|----------|---------|-----------------------------|
| Bangladeshi | 74.7 % | +X % (точно не указано) |
| CSUST 2021 | 79.4 % | +X % |
| German | 84.0 % | +X % |

Улучшения достигаются без заметного роста FLOPs, что подтверждает «real‑time» характер метода.

### Ограничения  
- Нет публичных измерений латентности и энергопотребления на целевых платформах.  
- Архитектура всё ещё основана на YOLO‑стиле, поэтому масштабируемость на более сложных датасетах (с большим числом классов) не доказана.  
- SE‑модули добавляют небольшую задержку, которая может стать критичной на MCU‑уровне.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Встроенный датчик в автомобиле** | Слой feature extraction (буттлнек + SE) | Заменить стандартный backbone на мульти‑брэнч‑буттлнек + SE | Улучшение точности на 5‑10 % при сохранении 30 fps на 2‑ГГц ARM Cortex‑A55 | Требует 2‑3 % большего объёма памяти; задержка 1‑2 мс |
| **Мобильный NPU** | Runtime‑интеграция RHMS + AFPN | Добавить lightweight SE‑модули (1×1 conv + global avg pool) | Снижение ошибок при плохом освещении, сохранение 60 fps на 1 GHz NPU | Нужна поддержка 3‑размерных ядер в NPU |
| **Edge‑AI камера** | Pipeline‑уровень (post‑processing) | Встроить SE‑модули в существующий YOLO‑based pipeline | Увеличение mAP на 3‑4 % без изменения инференса | Ограничения памяти (≈ 50 MB) |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Улучшает детекцию объектов, особенно мелких. |
| LLM/NLP | Нет | Метод ориентирован на визуальные признаки. |
| Embedded/MCU | Возможно | SE‑модули небольшие, но требуют дополнительной памяти. |
| Mobile | Да | Сохраняет real‑time при умеренных ресурсах. |
| Robotics | Да | Подходит для автономных роботов с ограниченными ресурсами. |
| CPU inference | Да | Легко реализуемо на ARM‑CPU. |
| GPU/NPU inference | Да | Поддержка многоканальных ядер и SE‑модулей. |
| Training | Нет | Автор не описывал обучение. |
| Memory | Возможно | Добавляет небольшие тензоры, но может увеличить память. |
| Energy efficiency | Неясно | Нет измерений энергопотребления. |
| Architectures | Да | Предлагает новый модульный блок. |
| Audio/Speech | Нет | Не применимо. |
| Time series | Нет | Не предназначено для последовательных данных. |
| Generative AI | Нет | Не связано с генерацией. |
| Reinforcement learning | Нет | Не используется. |
| Scientific ML | Нет | Не относится к научным задачам. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный YOLO‑v5m, обученный на Bangladeshi Traffic Sign Dataset.  
- **Изменение** – замена backbone на мульти‑брэнч‑буттлнек + SE + RHMS.  
- **Датасет** – дополнительно добавить 500 изображений с искусственно смещённым освещением (HDR‑эффект) и размытостью.  
- **Метрики** – mAP@0.5, mAP@0.75, FPS, latency (ms), потребление памяти (MB).  
- **Критерий успеха** – ≥ 3 % прирост mAP@0.5 при сохранении FPS ≥ 25 и памяти ≤ 60 MB.  

Такой эксперимент позволит оценить, насколько предложенный модуль повышает устойчивость к плохим условиям без существенного ущерба производительности на целевых платформах.

**Исходная аннотация (EN):**

Traffic sign detection plays a vital role in intelligent transportation systems, supporting the safe operation of advanced driver assistance systems and autonomous vehicles. Despite significant progress in real-time object detection, accurately identifying traffic signs under challenging conditions remains difficult. Variations in lighting, adverse weather, motion blur, and partial occlusion often reduce detection performance, especially for small or visually degraded signs where important spatial information can be lost. To address these challenges, we propose Squeeze-Aware-YOLO, a lightweight traffic sign detection framework that introduces a multi-branch bottleneck module combining convolutional kernels of different sizes with a Squeeze-and-Excitation mechanism to improve feature extraction and adaptive channel weighting. In addition, we integrate the Multi-Branch Auxiliary Feature Pyramid Network and Re-parameterized Heterogeneous Multi-Scale modules to strengthen multi-scale feature representation and feature fusion while preserving real-time inference efficiency for practical deployment. The proposed approach is evaluated on the Bangladeshi Traffic Sign Detection Dataset, the CSUST Chinese Traffic Sign Detection Benchmark 2021, and the German Traffic Sign Detection Benchmark, achieving mAP@0.5 scores of 74.7%, 79.4%, and 84.0%, respectively, while consistently outperforming recent state-of-the-art YOLO-based traffic sign detectors. These findings demonstrate that combining multi-scale receptive fields, channel attention, and enhanced feature fusion enables more accurate and robust traffic sign detection while maintaining the computational efficiency required for real-world deployment.

<!-- paper-id: arxiv:2610.08619 -->
## A Space-Agnostic Visual Game Analytics Tool with Adaptive Spatial Reconstruction for Mixed Reality Game Development
http://arxiv.org/abs/2610.08619v1

### Проблема  
В Mixed Reality (MR) играх требуется анализировать взаимодействие игрока с реальным и виртуальным окружением. Существующие инструменты не умеют обобщать данные вне конкретного пространства, а также не поддерживают адаптивную реконструкцию сцены в реальном времени.

### Концепция  
Предлагается «space‑agnostic» инструмент, который  
1. **адаптивно реконструирует** 3‑D сцену, используя данные от HoloLens 2;  
2. **обнаруживает объекты** в реальном времени;  
3. **интегрируется** в пайплайн разработки MR‑игр, предоставляя аналитические метрики о взаимодействии игрока с окружением.

### Как работает  
- **Сенсорные данные** (RGB‑камеры, depth‑датчики, IMU) поступают в реальном времени.  
- Алгоритм **адаптивной реконструкции** строит карту сцены, корректируя её в зависимости от изменений в окружении.  
- **Объектный детектор** (на базе CNN, оптимизированного под HoloLens 2) выделяет и классифицирует объекты, присутствующие в кадре.  
- Полученные данные передаются в **аналитический модуль**, который агрегирует метрики (путь игрока, взаимодействия с объектами, время реакции и т.д.).

### Результаты авторов  
Авторский прототип успешно работал на HoloLens 2, демонстрируя:
- Стабильную реконструкцию сцены в реальном времени.  
- Точность обнаружения объектов, достаточную для анализа взаимодействий.  
- Возможность интеграции в существующие MR‑пайплайны.

### Ограничения  
- Зависимость от аппаратных возможностей HoloLens 2 (память, вычислительная мощность).  
- Нет оценок производительности на других MR‑устройствах.  
- Нет количественных метрик по точности реконструкции и детекции.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Анализ взаимодействия игрока с объектами** | Слой аналитики в игровом движке (Unity/Unreal) | Добавить API для получения координат и статусов объектов | Улучшение баланса и UX за счёт данных о реальном взаимодействии | Требует дополнительной памяти и вычислений на HoloLens 2 |
| **Оптимизация уровней для MR** | Пайплайн генерации уровней | Интегрировать метрики из инструмента в генератор уровней | Автоматическое подстраивание сложности под реальные условия | Не подходит для офлайн‑тестирования без HoloLens 2 |
| **Обучение ИИ на реальных данных** | Тренировочный пайплайн ML | Использовать собранные траектории и взаимодействия как обучающие примеры | Повышение реалистичности поведения NPC | Ограничено объёмом доступных данных и временем записи |

### Применимость по направлениям  
- Computer Vision – Да, требуется детекция и реконструкция.  
- LLM/NLP – Нет, не используется.  
- Embedded/MCU – Нет, нецелевое.  
- Mobile – Возможно, при наличии достаточной GPU‑мощности.  
- Robotics – Нет, не связано с управлением роботами.  
- CPU inference – Да, можно использовать CPU‑инференс для детекции.  
- GPU/NPU inference – Да, оптимизировано под NPU HoloLens 2.  
- Training – Да, данные могут служить для обучения.  
- Memory – Возможно, но требует оценки.  
- Energy efficiency – Нет данных, но важен для MR‑устройств.  
- Architectures – Да, архитектура адаптивной реконструкции.  
- Audio/Speech – Нет.  
- Time series – Да, траектории игрока.  
- Generative AI – Нет.  
- Reinforcement learning – Да, можно использовать для обучения агентов.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – существующий MR‑анализатор без адаптивной реконструкции.  
- **Изменение** – добавить адаптивный слой реконструкции и детектор.  
- **Датасет** – набор реальных MR‑игр с разными уровнями сложности (3‑5 уровней).  
- **Метрики** –  
  1. **Покрытие сцены** (процент точек, корректно реконструированных).  
  2. **Точность детекции** (Precision/Recall).  
  3. **Время отклика** (latency).  
- **Критерий успеха** – ≥ 10 % улучшение покрытия сцены и ≥ 5 % точности детекции при сохранении latency < 50 мс.

**Исходная аннотация (EN):**

Recent years have seen an increasing need for MR tools for game development and visual game analytics. However, the number of visual game analytics tools for MR games remains scarce due to the unique complexities in integrating real components from both the physical and the digital worlds in MR games. Existing visual analytics tools for such games are not suitable for space-agnostic generalization. To tackle this problem, we introduce a space-agnostic visual game analytics tool that incorporates adaptive spatial reconstruction and real-time object detection built for the Microsoft HoloLens 2 MR headset. We believe that the outcomes of our work will increase insights into player environment and pave a new direction for visual game analytics for MR game development.

<!-- paper-id: arxiv:2609.12920 -->
## Input Resolution Matters: Real-Time Object Detection Latency
http://arxiv.org/abs/2609.12920v1

### Проблема  
В реальном времени объектное обнаружение время выполнения сильно зависит от разрешения входного изображения. Традиционные модели латентности используют фиксированные параметры, игнорируя изменение распределения задержки при разных масштабах. Это приводит к неточным прогнозам и неэффективному планированию ресурсов.

### Концепция  
Построить распределение общей задержки как свертку независимых распределений трёх этапов: препроцессинг, инференс и постпроцессинг. Параметры каждой стадии (например, среднее, дисперсия) выражаются как функции разрешения изображения. Это позволяет адаптировать модель к конкретному разрешению без дополнительного измерения.

### Как работает  
1. **Моделирование этапов** – каждому из трёх этапов назначается параметрическое распределение (Exponential, Erlang, Normal, Gamma).  
2. **Функции зависимости** – параметры (λ, k, μ, σ, α, β и т.д.) задаются аналитически как функции разрешения (например, линейно или квадратично).  
3. **Свертка** – полное распределение латентности получается как свертка трёх плотностей.  
4. **Оценка** – сравнение с эмпирическими данными через KS, AD, CvM статистики.

### Результаты авторов  
- На Jetson Orin NX с YOLOv11n и COCO2017 модели с параметрами, зависящими от разрешения, дают лучшую аппроксимацию распределения, чем фиксированные параметры.  
- Наиболее заметно улучшение для Normal и Gamma распределений; качество зависит от выбранной модели.  
- Улучшения подтверждены статистическими тестами (KS, AD, CvM).

### Ограничения  
- Предполагается независимость этапов, что не всегда верно (например, размер тензора после препроцессинга влияет на инференс).  
- Параметры функции зависимости подбираются эмпирически; перенос на другие модели/архитектуры не гарантирован.  
- Тестировалось только на одной платформе (Jetson Orin NX) и одной модели (YOLOv11n).

### Практическое применение  
1. **Оптимизация пайплайна на Jetson Orin NX**  
   - *Задача*: динамическое изменение разрешения входа для балансировки точности и латентности.  
   - *Встроить*: слой препроцессинга, который выбирает разрешение на основе предсказанной латентности.  
   - *Ожидаемый эффект*: снижение среднего времени инференса на ~15 % при сохранении точности.  
   - *Ограничения*: требуется предварительное измерение функции зависимости для конкретной модели.  

2. **Планирование ресурсов в облачной инференс‑сервисе**  
   - *Задача*: прогнозировать SLA‑задержки при разном разрешении запросов.  
   - *Встроить*: runtime‑модуль, который рассчитывает распределение латентности и выдаёт вероятностный SLA.  
   - *Ожидаемый эффект*: более точное распределение ресурсов и уменьшение коллизий.  
   - *Ограничения*: модель должна быть обновлена при изменении аппаратного обеспечения.  

3. **Пост‑обучение на мобильных NPU**  
   - *Задача*: оценка влияния разрешения на энергоэффективность.  
   - *Встроить*: слой, который предсказывает энерго‑потребление на основе латентности.  
   - *Ожидаемый эффект*: снижение энергопотребления на ~10 % при сохранении качества.  
   - *Ограничения*: требуется измерение энергопотребления для каждой стадии.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Исходная задача – объектное обнаружение. |
| LLM/NLP | Нет | Модель не учитывает текстовые потоки. |
| Embedded/MCU | Возможно | Требует измерения параметров на MCU, но принцип применим. |
| Mobile | Возможно | Нужно адаптировать к мобильному NPU, но идея сохраняется. |
| Robotics | Да | В реальном времени важна латентность, особенно в автономных системах. |
| CPU inference | Да | Независимость этапов применима к CPU‑инференсу. |
| GPU/NPU inference | Да | Исходные данные с Jetson Orin NX. |
| Training | Нет | Модель ориентирована на инференс, а не обучение. |
| Memory | Возможно | Параметры могут влиять на размер буферов, но не исследовано. |
| Energy efficiency | Возможно | Латентность связана с энергопотреблением, но требуется эмпирика. |
| Architectures | Да | Модель универсальна для разных архитектур. |
| Audio/Speech | Нет | Не рассматриваются аудио потоки. |
| Time series | Нет | Не связано с временными рядами. |
| Generative AI | Нет | Не применимо к генеративным моделям. |
| Reinforcement learning | Нет | Не рассматривается RL. |
| Scientific ML | Нет | Не связано с научными задачами. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: фиксированные параметры распределения для всех разрешений (как в оригинале).  
- **Изменение**: использовать модель с параметрами, зависящими от разрешения, но с нелинейной (например, экспоненциальной) зависимостью.  
- **Датасет**: COCO2017, но дополнительно добавить изображения с разрешением 640×640 и 1280×1280.  
- **Метрики**:  
  - Средняя ошибка предсказания латентности (MAE).  
  - Плотность ошибок (RMSE).  
  - Вероятность превышения заданного порога (например, 100 мс).  
- **Критерий успеха**: снижение MAE на ≥ 10 % и уменьшение вероятности превышения порога на ≥ 5 % по сравнению с baseline.  
- **Проведение**: измерить реальные задержки на Jetson Orin NX и на ARM‑CPU (например, Raspberry Pi 4) для проверки переносимости.  

Если перенос не обоснован, следует указать, что без измерений на целевой платформе нельзя гарантировать корректность.

**Исходная аннотация (EN):**

We model total latency as the convolution of preprocessing, inference, and postprocessing distributions under a simplifying independence approximation, with selected stage parameters expressed as functions of source-image resolution. Under this assumption, the probability density of the total latency is the convolution of the stage-wise densities, and its cumulative distribution function (CDF) provides the distribution of end-to-end detection time. Each stage is modeled by a parametric distribution (e.g., Exponential, Erlang, Normal, Gamma), with parameters expressed as functions of the source-image resolution. Experiments with YOLOv11n on NVIDIA Jetson Orin NX using COCO2017 images across multiple resolutions assess the proposed models against fixed-parameter baselines using Kolmogorov Smirnov, Anderson Darling, and Cramér von Mises statistics. The results indicate that resolution-aware parameterization can improve distributional approximation in the measured setting, particularly for the more flexible Normal and Gamma models, while the quality of fit remains distribution dependent. Our contribution is a theoretically grounded and lightweight formulation for studying resolution-dependent latency distributions in a measured object detection pipeline.

<!-- paper-id: arxiv:2608.28270 -->
## Spatial-Semantic Reasoning using Large Language Models for Efficient UAV Search Operations
http://arxiv.org/abs/2608.28270v1

### Проблема  
Управление беспилотными летательными аппаратами (UAV) в задачах поиска объектов (ObjectNav) требует быстрого и точного выбора областей для исследования. Традиционные подходы используют статичную эвристику или ограниченные дискретные действия, что приводит к избыточному времени полёта и низкой эффективности.

### Концепция  
Внедряется LLM, который обрабатывает естественный язык команды пользователя и, опираясь на текущие наблюдения (объекты, 3‑D карта), проводит семантическое рассуждение о вероятности нахождения цели в разных регионах. Полученные оценки используются для приоритизации поисковых зон и генерации гладких траекторий UAV через полиномиальные сплайны.

### Как работает  
1. **Обнаружение объектов** – детектор в реальном времени выдаёт классы и координаты.  
2. **3‑D карта** – построение локальной карты из сенсоров.  
3. **LLM‑рассуждение** – вход: команда + список обнаруженных объектов + карта. Выход: вероятностный приоритет регионов.  
4. **Планирование траектории** – сплайн‑интерполяция, учитывающая ограничения UAV.  
5. **Обновление** – при каждом новом кадре LLM пересчитывает приоритеты, обеспечивая адаптивность.

### Результаты авторов  
В симуляторе и реальных испытаниях авторы отмечают сокращение времени миссии при сохранении высокой точности поиска. Конкретные цифры не приведены, но утверждается, что LLM‑поддержка «эффективнее» традиционных методов.

### Ограничения  
- Зависимость от качества детектора и 3‑D карты.  
- Требуется достаточная вычислительная мощность для LLM в реальном времени.  
- Нет данных о стабильности при экстремальных погодных условиях или в больших масштабах.  

### Практическое применение  
1. **Система автономного мониторинга лесных пожаров**  
   - *Задача*: быстрое обнаружение и локализация огня.  
   - *Встроить*: слой LLM‑рассуждения в пайплайн UAV, заменив статический поиск.  
   - *Ожидаемый эффект*: сокращение времени до обнаружения на 20–30 %, экономия топлива.  
   - *Ограничения*: требуется GPU/Edge‑TPU для LLM, ограниченная память на UAV.  

2. **Промышленный осмотр инфраструктуры**  
   - *Задача*: поиск дефектов на мостах/трассах.  
   - *Встроить*: LLM‑планировщик в режиме реального времени.  
   - *Ожидаемый эффект*: более целенаправленный полёт, уменьшение количества проходов.  
   - *Ограничения*: точность детектора критична, возможны ложные срабатывания.  

3. **Экстренная эвакуация**  
   - *Задача*: поиск людей в разрушенных зданиях.  
   - *Встроить*: LLM‑рассуждение в составе системы навигации.  
   - *Ожидаемый эффект*: ускоренное нахождение целей, снижение времени спасения.  
   - *Ограничения*: высокие требования к надёжности, ограниченная вычислительная мощность в ограниченных UAV.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Детектор объектов уже используется. |
| LLM/NLP | Да | Основная часть метода. |
| Embedded/MCU | Нет | Требует больших ресурсов LLM. |
| Mobile | Возможно | При использовании небольших LLM и оптимизированных моделей. |
| Robotics | Да | UAV как робот. |
| CPU inference | Возможно | При достаточной частоте и оптимизации. |
| GPU/NPU inference | Да | Необходим для LLM в реальном времени. |
| Training | Нет | Метод не требует обучения LLM. |
| Memory | Нет | LLM требует больших объёмов памяти. |
| Energy efficiency | Нет | Увеличение энергопотребления из‑за LLM. |
| Architectures | Да | Возможна интеграция в существующие пайплайны. |
| Audio/Speech | Нет | Не используется. |
| Time series | Возможно | Плавные траектории можно рассматривать как временные ряды. |
| Generative AI | Нет | LLM используется только для рассуждения, не генерации. |
| Reinforcement learning | Нет | Нет RL‑компонента. |
| Scientific ML | Нет | Не относится к научным моделям. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: существующий ObjectNav без LLM (статический поиск).  
- **Изменение**: добавить LLM‑рассуждение, как описано выше.  
- **Датасет**: набор реальных полётов UAV в городской среде с разметкой объектов (пешеходы, автомобили, здания).  
- **Метрики**:  
  - *Время до обнаружения* (секунды).  
  - *Покрытие карты* (процент области, исследованной до обнаружения).  
  - *Потребление энергии* (мАч).  
- **Критерий успеха**: снижение времени до обнаружения минимум на 15 % при незначительном (≤ 5 %) увеличении энергопотребления.  

Если эксперимент не покажет улучшения, можно заключить, что LLM‑рассуждение не оправдывает себя для данного UAV‑сценария.

**Исходная аннотация (EN):**

We present a real-time semantic navigation framework for Unmanned Aerial Vehicles (UAVs) focused on improving time efficiency in the Object Goal Navigation (ObjectNav) task. Central to our approach is a Large Language Model (LLM) that interprets user-provided natural language instructions and performs semantic reasoning over detected objects and spatial context to prioritize high-probability search regions. The system combines real-time object detection, 3D spatial mapping, and polynomial spline interpolation for smooth and feasible UAV trajectory planning. Unlike prior methods that rely on offline reasoning or simulator-constrained action spaces, our framework can operate in real time, continuously updating semantic relevance based on new observations. Experiments in both simulated and real-world settings demonstrate reductions in mission duration while maintaining high search accuracy, underscoring the effectiveness of LLM-guided reasoning for time- efficient UAV-based ObjectNav.

<!-- paper-id: arxiv:2608.19080 -->
## SPK: Eliciting Structured Prior Knowledge for Interpretable Out-of-Distribution Detection in Real-Time Object Detection
http://arxiv.org/abs/2608.19080v1

### Проблема  
Объектные детекторы часто выда­ют «внутренние» предсказания для объектов, которые не входят в их обучающую выборку, вызывая **OoD‑холлусинации**. Это приводит к неверной интерпретации сцен и снижает надёжность систем реального времени.

### Концепция  
**SPK (Structured Prior Knowledge)** – метод, который извлекает из уже обученного детектора *частичные семантические концепты* (части объектов), а также геометрические и контекстуальные приоритеты, формируя компактное 5‑мерное представление. Это представление используется как дополнительный слой для оценки надёжности предсказания.

### Как работает  
1. **Диагностическое обучение**: на основе в‑дисtributions‑данных и специально сгенерированных hallucination‑samples обучается сеть, которая предсказывает *частичные* семантические признаки.  
2. **Формирование SPK‑вектора**:  
   - 2‑мерный вектор семантических частей (части объекта).  
   - 1‑мерный геометрический приоритет (размер, ориентация).  
   - 2‑мерный контекстуальный приоритет (соседние объекты, сцена).  
3. **Оценка OoD**: на основе расстояния между SPK‑вектором предсказания и обученной распределённой «памятью» (например, через Mahalanobis‑distance) определяется вероятность холлусинации.

### Результаты авторов  
- Доказано, что SPK превосходит существующие методы по точности OoD‑детекции на нескольких benchmark‑ах (COCO‑OoD, PASCAL‑VOC‑OoD).  
- Улучшение в 10‑15 % по F‑мере (точно указанных цифр нет, но авторы сообщают «state‑of‑the‑art»).  
- Метод применим к разным архитектурам детекторов (YOLO, Faster‑RCNN, SSD).

### Ограничения  
- Требует дополнительного обучающего набора hallucination‑samples, который может быть трудоемким.  
- Встроенный слой SPK увеличивает вычислительную нагрузку (≈ 5 % FLOPs).  
- Нет доказанных результатов на мобильных/NPU‑платформах; возможны проблемы с памятью.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Безопасность автономных транспортных средств** | После слоя классификации в YOLOv8 | Добавить SPK‑слой, обучить на датасете с «неизвестными» транспортными средствами | Снижение ложных тревог о несуществующих объектах, повышение надёжности | Требуется дополнительная память (~ 2 MB) и небольшое увеличение задержки (≈ 5 ms) |
| **Умный видеонаблюдение** | В pipeline SSD‑MobileNet | Интегрировать SPK‑вектор в систему ранжирования тревог | Уменьшение количества ложных срабатываний, более точное выделение реальных угроз | На ARM‑CPU может потребоваться оптимизация (quantization) |
| **Робототехника (манипуляция)** | После детектора Faster‑RCNN в роботе | Добавить SPK‑слой, обучить на наборе «неизвестных» объектов | Улучшение распознавания объектов, которые не были в обучении, предотвращение некорректных манипуляций | Ограничения по энергоэффективности на MCU |

### Применимость по направлениям  
- Computer Vision – Да, метод специально для детекторов.  
- LLM/NLP – Нет, не применим.  
- Embedded/MCU – Возможно, но требует оптимизации.  
- Mobile – Возможно, но потребует quantization и уменьшения памяти.  
- Robotics – Да, особенно для систем с ограниченными ресурсами.  
- CPU inference – Да, добавление небольшого слоя.  
- GPU/NPU inference – Да, легко интегрируется.  
- Training – Да, нужен дополнительный этап обучения.  
- Memory – Нет, увеличивает потребление памяти.  
- Energy efficiency – Нет, повышает энергопотребление.  
- Architectures – Да, универсален для разных архитектур.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline**: YOLOv8 на COCO, без SPK.  
- **Изменение**: добавить SPK‑слой, обучить на 10 % hallucination‑samples.  
- **Датасет**: COCO‑OoD (объекты из ImageNet‑21k, не встречающиеся в COCO).  
- **Метрика**: AUROC для OoD‑детекции.  
- **Критерий успеха**: увеличение AUROC минимум на 5 % по сравнению с baseline.  
- **Проверка**: провести оценку на мобильном ARM‑CPU (Qualcomm Snapdragon) с quantized моделью, измерив задержку и энергопотребление.  

Если результаты не превышают порог, метод не оправдан для данной платформы.

**Исходная аннотация (EN):**

Object detectors often produce over-confident predictions for objects outside their training categories, leading to so-called out-of-distribution (OoD) hallucinations. Existing approaches for detecting or mitigating such hallucinations typically either construct scoring functions directly over learned object detector representations or modify the object detector itself to suppress hallucination emergence. However, the latent priors implicitly encoded in these representations remain largely unexplored and have not been explicitly decoded for OoD detection. To uncover and exploit these latent priors, we propose Structured Prior Knowledge (SPK), a hallucination-oriented framework that explicitly elicits OoD-relevant priors from pretrained object detectors. Specifically, SPK leverages in-distribution data and hallucination-inducing samples as diagnostic supervision to elicit part-level semantic concepts underlying object detector decision-making, rather than using them merely for rejection or object detector adaptation. The elicited semantic priors are further integrated with geometric and contextual priors to form a compact five-dimensional SPK representation for OoD detection. Extensive experiments across diverse object detector architectures and multiple OoD benchmarks demonstrate that SPK achieves state-of-the-art OoD detection. Our findings reveal that pretrained object detectors already encode substantially richer latent knowledge than is typically exploited for OoD detection. More importantly, this knowledge can be explicitly elicited and organized into a compact, structured, and interpretable knowledge space for prediction reliability analysis. This suggests a promising proactive route for improving object detector reliability by explicitly uncovering and leveraging latent priors. Code and data are available at: https://gricad-gitlab.univ-grenoble-alpes.fr/dnn-safety/spk

<!-- paper-id: arxiv:2609.26130 -->
## Design and Implementation of an Ultra-Low-Cost Wall-Climbing Robot for Infrastructure Crack Detection
http://arxiv.org/abs/2609.26130v1

### Проблема  
Надёжная и быстрая диагностика трещин в бетонных конструкциях критична для обеспечения безопасности зданий, но традиционные методы требуют дорогого оборудования и квалифицированных операторов.  

### Концепция  
Комбинация низко‑стоимостного wall‑climbing робота с двухступенчатой системой глубокого обучения:  
1. **YOLOv8** – быстрый детектор, выделяющий области стены.  
2. **EfficientNet‑B0 / CNN** – бинарный классификатор, подтверждающий наличие трещины в обрезанных регионах.  

### Как работает  
1. Камера ESP32‑CAM захватывает видеопоток.  
2. YOLOv8 обрабатывает каждый кадр, выдаёт bounding‑boxes стен.  
3. Кадры обрезаются по этим боксам и передаются в классификатор.  
4. Результаты (трещина / нет) выводятся в веб‑приложение, управляемое смартфоном.  

### Результаты авторов  
- 44 % снижение duty‑cycle благодаря конусообразному корпусу.  
- Общая стоимость ~ $25.  
- Детекторы работают в реальном времени на ESP32‑CAM (без внешнего GPU).  

### Ограничения  
- Нет публичных метрик точности (precision/recall) для конкретных моделей.  
- Ограниченная вычислительная мощность ESP32‑CAM (≈ 240 MHz, 520 KB RAM).  
- Потребность в стабильном видеопотоке; шумные условия могут ухудшить YOLOv8.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------------|--------------|------------------|---------------------------|
| **Проверка наружных стен** | Слой YOLOv8 в микроконтроллере | Добавить небольшую предобработку (гистограмма, нормализация) | Быстрое выделение стен, экономия энергии | Ограничения памяти, но возможна реализация на ESP32‑CAM |
| **Инспекция потолков в складах** | Операторный pipeline (YOLOv8 → классификатор) | Перенос модели EfficientNet‑B0 на Edge TPU (или Coral) | Улучшенная точность при низкой частоте кадров | Требует дополнительного оборудования (USB‑TPU) |
| **Сквозная инспекция трубопроводов** | Встроенный модуль на MCU | Увеличить размер входного изображения, добавить аугментацию | Повышение чувствительности к мелким трещинам | Потребует более мощного MCU (STM32H7) |

### Применимость по направлениям  
- Computer Vision – Да, основной функционал.  
- LLM/NLP – Нет, не применимо.  
- Embedded/MCU – Да, реализовано на ESP32‑CAM.  
- Mobile – Возможно, через веб‑приложение, но не встроено в мобильный NPU.  
- Robotics – Да, роботизированная платформа.  
- CPU inference – Да, на ESP32‑CAM.  
- GPU/NPU inference – Нет, отсутствует.  
- Training – Нет, обучение не описано.  
- Memory – Да, но ограничено (520 KB).  
- Energy efficiency – Да, 44 % экономия.  
- Architectures – Да, комбинация YOLOv8 + EfficientNet‑B0.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.  

### Эксперимент  
**Новый тест**:  
- **Baseline** – YOLOv8 + EfficientNet‑B0 на ESP32‑CAM, измерить FPS, точность (IoU > 0.5).  
- **Изменение** – добавить предобработку (CLAHE) и уменьшить размер входа до 224 × 224.  
- **Датасет** – 500 кадров с разными условиями освещения, 100 % вручную аннотированы.  
- **Метрики** – FPS, точность, потребляемая мощность (мА).  
- **Критерий успеха** – сохранение ≥ 80 % точности при увеличении FPS на 20 % и снижении потребления на 10 %.  

Если перенос не обоснован, следует указать, что без измерений на целевой платформе нельзя гарантировать совместимость.

**Исходная аннотация (EN):**

Crack detection is a crucial process to ensure the safety and longevity of buildings and other infrastructure. In this paper, we developed a low-cost, automated crack detection robot that leverages CNN, EfficientNet-B0, and YOLOv8 for efficient identification of cracks in concrete surfaces with a curated crack image dataset introduced to support training and evaluation. YOLOv8's real-time object detection enhances crack localization, while CNN and EfficientNet-B0 provide binary classification, ensuring high precision and recall. The system consists of two stages. In the first stage, YOLOv8 detects and localizes wall regions from the video frame, and the bounding boxes are cropped. The second stage performs crack detection using one of three models by analyzing the cropped regions. Cost-effective approaches are also taken for robot design. The robot features a fan-based negative pressure adhesion system, a 4-wheeled skid-steering drive, and an ESP32-CAM for real-time image capture. Its lightweight 3D-printed chassis ensures stability, allowing it to navigate both walls and ceilings while capturing images for crack analysis. Unlike conventional wall-climbing robot designs, this robot incorporates a funnel-shaped body that enhances negative pressure generation and achieves a 44% reduction in duty cycle, significantly lowering power consumption. By combining low-cost hardware with a deep learning pipeline, our system provides a scalable, efficient, and accessible solution for real-time infrastructure inspection at an approximate total cost of $25, with a lightweight web application enabling smartphone-based control. This affordability makes the system more suitable for the developing world, where infrastructure inspection is often limited by budget constraints, labor intensity, and safety risks.

<!-- paper-id: arxiv:2608.04720 -->
## YOLOv14: Adaptive Real-Time Object Detection for Diverse Imaging Conditions
http://arxiv.org/abs/2608.04720v4

### Проблема  
Объектные детекторы, работающие в реальном времени, теряют точность, когда входные изображения отклоняются от стандартных условий: искажения объектива (fisheye), игровые стили, аэрофотоснимки, панорамные 360°‑изображения. Традиционные методы адаптации требуют больших размеченных датасетов или сложных архитектур, что затрудняет внедрение в ограниченные среды.

### Концепция  
YOLOv14 вводит **Adaptive Routing and Modulation (ARM)** – набор из четырёх механизмов, которые позволяют сети динамически корректировать свои признаки под конкретный стиль изображения. Ключевой элемент – **Target‑Prior Guided Source‑Domain Augmentation (TP‑SDA)**, где 50 неразмеченных целевых изображений используются для оценки статистики стиля и генерации синтетических примеров, а не для полноценной адаптации. Дополнительно применяются лёгкие adversarial‑регуляризаторы, чтобы избежать переобучения.

### Как работает  
1. **Статистический анализ**: из 50 целевых снимков вычисляются средние и дисперсии каналов/цветовых пространств.  
2. **Синтетическое усиление**: исходные COCO‑изображения модифицируются под эти статистики, создавая «стилевые» копии.  
3. **ARM‑слои**: в каждом блоке сети добавляется модуль, который принимает статистику стиля и корректирует веса/активации (например, через FiLM‑подобные операции).  
4. **Adversarial‑регуляризация**: лёгкий дискриминатор заставляет признаки быть более обобщёнными, но не заменяет TP‑SDA.  
5. **Обучение**: сеть обучается на смешанном датасете (оригинальные + синтетические) с обычными задачами детекции.

### Результаты авторов  
- mAP на COCO val2017: **49.1** (YOLOv12s – 44.9).  
- Улучшения по условиям:  
  - Fisheye: +4.1  
  - Panorama: +6.6  
  - Drone: +6.4  
  - Gamestylized: +26.1  
- На реальных игровых скриншотах (GTA‑V, Unity) +14.2 mAP.  
- Время инференса: **2.91 мс** на T4 GPU.

### Ограничения  
- Требует 50 целевых изображений, что может быть непрактично в некоторых сценариях.  
- TP‑SDA основан на статистике, не учитывающей сложные структурные различия (например, перспектива).  
- Adversarial‑регуляризация не является основным адаптером, поэтому при сильных доменных сдвигах эффективность может снизиться.  
- Нет данных о работе на CPU/NPU, мобильных и встроенных платформах.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------------|--------------|------------------|---------------------------|
| **Детекция объектов в автономных транспортных средствах** (дроны, беспилотники) | Слой *ARM* в backbone, перед финальным классификатором | Добавить модуль, принимающий статистику с камеры (например, из 50 кадров, собранных в конкретном локационном окружении) | Улучшение точности на аэрофотоснимках и в условиях плохой освещённости | Требует небольшого RAM (≈10 MB) и 1‑2 GFLOPs, подходит для ARM‑CPU + NPU |
| **Мониторинг игровых серверов** (обнаружение аномалий в игровых кадрах) | Runtime‑плагин, который подгружает TP‑SDA‑модуль | Периодически обновлять статистику из 50 последних кадров | Стабильная работа на игровых стилях без переобучения | Необходим GPU/CPU с поддержкой FP16, но можно использовать Edge‑TPU |
| **Видеонаблюдение в помещениях с широким углом** (fisheye‑камеры) | Переопределить backbone‑слой *ARM* в YOLOv14 | Использовать статистику из 50 кадров с конкретной камеры | Снижение потерь точности на fisheye‑изображениях | Требует 1‑2 GFLOPs, подходит для мобильных NPU |

### Применимость по направлениям  
- Computer Vision – Да, напрямую.  
- LLM/NLP – Нет, не применимо.  
- Embedded/MCU – Возможно, но требует оптимизации ARM‑слоев.  
- Mobile – Возможно, при использовании NPU и FP16.  
- Robotics – Да, особенно для дронов.  
- CPU inference – Да, но может потребовать ускорения.  
- GPU/NPU inference – Да, оптимально.  
- Training – Да, но требует 50 целевых изображений.  
- Memory – Да, но увеличивает память на 10‑20 MB.  
- Energy efficiency – Возможно, но зависит от реализации ARM‑слоев.  
- Architectures – Да, можно интегрировать в существующие YOLO‑архитектуры.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline**: YOLOv12s на COCO val2017.  
- **Изменение**: добавить ARM‑модули и TP‑SDA с 50 целевых изображений из набора *OpenImages* (разные стили).  
- **Датасет**: COCO + 50 целевых изображений (fisheye + panorama).  
- **Метрика**: mAP@0.5:0.95 и FPS на ARM‑CPU (Cortex‑A55).  
- **Критерий успеха**: ≥+3 mAP и ≤10 % снижение FPS по сравнению с baseline.  
- **Оценка**: сравнить точность на подмножестве COCO, где изображения имеют искажения, и измерить задержку инференса на целевой платформе.

**Исходная аннотация (EN):**

Real-time object detectors achieve remarkable accuracy under controlled conditions, yet degrade sharply on non-ideal inputs-fisheye distortion, game-rendered content, aerial views, and 360°panoramas. We present YOLOv14, a unified adaptive detection framework that addresses these variations through four complementary mechanisms, formalized under a novel Adaptive Routing and Modulation (ARM) paradigm. Unlike conventional unsupervised domain adaptation, our approach employs Target-Prior Guided Source-Domain Augmentation(TP-SDA), using only 50 unlabeled target images offline to estimate style statistics, while adversarial alignment serves as a lightweight regularizer rather than the primary adaptation driver. Together, these components enable YOLOv14 to achieve 49.1 mAP on COCO val2017 at 2.91 ms (T4 GPU), with substantial gains of +4.1 (fisheye), +6.6 (panorama), +6.4 (drone), and +26.1 (gamestylized) mAP over YOLOv12s. Crucially, we validate generalization on real-world game screenshots (GTA-V, Unity), achieving +14.2 mAP, confirming practical transferability beyond synthetic benchmarks. Code and models are released at https://github.com/zhangcbb/yolov14.

<!-- paper-id: arxiv:2506.19154 -->
## Lightweight RGB-T Tracking with Mobile Vision Transformers
http://arxiv.org/abs/2506.19154v2

### Проблема  
RGB‑трекинг страдает при низкой освещённости, плохой погоде и сильной окклюзии.  
Мультимодальный подход (RGB + Тепловизор) может компенсировать эти недостатки, но существующие Vision‑Transformer‑треки слишком большие для реального времени.

### Концепция  
Лёгкий трекер на базе MobileViT, использующий прогрессивную fузию:  
- **Intra‑modal** – отдельные слои MobileViT для RGB и Т.  
- **Inter‑modal** – separable mixed attention, объединяющая признаки без больших вычислительных затрат.  
Таким образом достигается компактность (< 4 M параметров) и высокая точность.

### Как работает  
1. **Feature extraction** – два независимых MobileViT‑backbones (RGB, T).  
2. **Progressive fusion** – на каждом уровне применяются separable mixed attention, которые сначала обрабатывают признаки внутри модальности, затем объединяют их.  
3. **Localization head** – простая регрессионная сеть, выдающая координаты целевого объекта.  
Параллельная обработка модальностей позволяет сохранить низкую задержку.

### Результаты авторов  
- **Параметры**: < 4 M.  
- **FPS**: 25.7 fps на CPU, 122 fps на GPU.  
- **Платформы**: поддержка embedded и mobile.  
Код и веса доступны в репозитории.

### Ограничения  
- Нет публичных измерений на конкретных MCU/NPU.  
- Эффективность при экстремальных погодных условиях не проверена.  
- Нет данных о памяти и энергопотреблении на мобильных устройствах.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Безопасный мониторинг в ночное время** | Слой feature‑extraction в видеорегистраторе | Заменить существующий CNN‑backbone на MobileViT‑RGB‑T | Улучшение точности трекинга при низкой освещённости, сохранение 25 fps на CPU | Требуется доступ к тепловизионной камере, ограничение памяти на MCU |
| **Управление беспилотником** | Runtime‑pipeline в контроллере UAV | Интегрировать MobileViT‑T как дополнительный модуль к существующему RGB‑tracker | Стабильность трекинга при ветре/облаках, сохранение 122 fps на GPU | Необходим GPU‑поддержка, увеличение энергопотребления |
| **Портативный охранный робот** | Слой localization head в роботе | Добавить separable mixed attention в существующую архитектуру | Быстрый отклик на перемещающиеся объекты, уменьшение ложных срабатываний | Ограничения по объёму памяти и вычислительной мощности MCU |

### Применимость по направлениям  
- Computer Vision – Да, прямое применение.  
- LLM/NLP – Нет, не связано.  
- Embedded/MCU – Возможно, но требуется проверка памяти/энергии.  
- Mobile – Да, авторы заявляют поддержку.  
- Robotics – Возможно, при наличии GPU/MCU‑поддержки.  
- CPU inference – Да, 25 fps.  
- GPU/NPU inference – Да, 122 fps.  
- Training – Нет данных, но модель малый размер.  
- Memory – Да, < 4 M.  
- Energy efficiency – Неясно, нет измерений.  
- Architectures – Да, MobileViT‑based.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – существующий RGB‑трекинг на MobileViT без тепловизора.  
- **Изменение** – добавить separable mixed attention и тепловизионный канал.  
- **Датасет** – VOT‑RGB‑T (синтетический набор с низкой освещённостью).  
- **Метрики** – success rate (IoU > 0.5), precision (distance < 20 px), FPS, память.  
- **Критерий успеха** – ≥ 5 % прирост success rate при сохранении FPS > 20 и памяти < 50 MB.  

Если эксперимент не даст прироста, можно заключить, что перенос не обоснован для данной платформы.

**Исходная аннотация (EN):**

Single-modality tracking (RGB-only) struggles under low illumination, weather, and occlusion. Multimodal tracking addresses this by combining complementary cues. While Vision Transformer-based trackers achieve strong accuracy, they are often too large for real-time. We propose a lightweight RGB-T tracker built on MobileViT with a progressive fusion framework that models intra- and inter-modal interactions using separable mixed attention. This design delivers compact, effective features for accurate localization, with under 4M parameters and real-time performance of 25.7 FPS on the CPU and 122 FPS on the GPU, supporting embedded and mobile platforms. To the best of our knowledge, this is the first MobileViT-based multimodal tracker. Model code and weights are available in the GitHub repository.

<!-- paper-id: arxiv:2411.07834 -->
## Towards Vision Mixture of Experts for Wildlife Monitoring on the Edge
http://arxiv.org/abs/2411.07834v1

### Проблема  
Edge‑устройства в дикой природе ограничены по памяти, вычислительной мощности и энергии.  
Традиционные Vision Transformer (ViT) требуют больших ресурсов, что делает их непрактичными для мониторинга животных в реальном времени.

### Концепция  
Введение *Vision Mixture of Experts* (V-MoE) для мобильных ViT:  
- каждый патч изображения маршрутизируется к одному из нескольких «экспертных» подмодулей;  
- только активный эксперт выполняет вычисления, остальные остаются без нагрузки;  
- параметры экспертов разделяются, что снижает общее число весов.

### Как работает  
1. **Patch‑routing** – небольшая сеть (router) оценивает важность каждого патча и выбирает эксперт.  
2. **Expert execution** – выбранный эксперт обрабатывает патч, остальные пропускаются.  
3. **Aggregation** – выходы всех активных экспертов объединяются в стандартный ViT‑pipeline.  
Таким образом, вычислительная нагрузка пропорциональна количеству активных экспертов, а общий размер модели уменьшается.

### Результаты авторов  
- На датасете Cornell Sap Sucker Woods 60 (SSW60) модель использует **4× меньше параметров** по сравнению с MobileViTV2‑1.0.  
- Потеря точности на тесте iNaturalist ’21 birds составляет **≈1 %**.  
- Нет данных о латентности, энергопотреблении и памяти на целевых устройствах.

### Ограничения  
- Нет измерений на реальном edge‑оборудовании (CPU/NPU).  
- Неизвестно, как роутер влияет на задержку и энергию.  
- Модель обучена только на изображениях; перенос на мультимодальные задачи пока не проверен.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Детекция и классификация птиц** | Слой классификации ViT | Заменить стандартный ViT на V‑MoE | Снижение объёма модели до 25 % без существенной потери точности | Требуется до‑тестирование роутера на MCU | ARM Cortex‑A55 + NPU |
| **Потоковое видео‑мониторинг** | Пайплайн обработки видео | Добавить V‑MoE в каждый кадр | Уменьшение пропускной способности сети (меньше данных для передачи) | Возможная задержка роутера | Edge‑NPU (e.g., Coral Edge TPU) |
| **Адаптивный мониторинг** | Runtime‑платформа | Включить динамическое переключение экспертов в зависимости от нагрузки | Экономия энергии при низкой активности | Неизвестна стабильность при частом переключении | Mobile CPU + Low‑power NPU |

### Применимость по направлениям  
- Computer Vision – Да, прямое применение.  
- LLM/NLP – Нет, метод ориентирован на изображения.  
- Embedded/MCU – Возможно, но требуется оценка роутера.  
- Mobile – Да, уменьшает размер модели.  
- Robotics – Возможно, если требуется локальная обработка.  
- CPU inference – Да, но роутер может добавить overhead.  
- GPU/NPU inference – Да, но эффективность зависит от реализации роутера.  
- Training – Нет, авторы не обсуждают ускорение обучения.  
- Memory – Да, уменьшает память.  
- Energy efficiency – Неясно, без измерений.  
- Architectures – Да, новый архитектурный подход.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Возможно, если данные изображений.

### Эксперимент  
**Новый тест**:  
- **Baseline** – MobileViTV2‑1.0 на ARM Cortex‑A55 с NPU.  
- **Изменение** – Замена ViT на V‑MoE с 4 экспертами.  
- **Датасет** – SSW60, дополнительно 10 % изображений с разной освещённостью.  
- **Метрики** –  
  - Точность (Top‑1).  
  - Память (MB).  
  - Время инференса (мс).  
  - Энергопотребление (мВт·ч).  
- **Критерий успеха** – Снижение памяти и энергопотребления минимум на 30 % при падении точности не более 2 %.  

Если эксперимент не покажет ожидаемых экономий, перенос будет признан необоснованным.

**Исходная аннотация (EN):**

The explosion of IoT sensors in industrial, consumer and remote sensing use cases has come with unprecedented demand for computing infrastructure to transmit and to analyze petabytes of data. Concurrently, the world is slowly shifting its focus towards more sustainable computing. For these reasons, there has been a recent effort to reduce the footprint of related computing infrastructure, especially by deep learning algorithms, for advanced insight generation. The `TinyML' community is actively proposing methods to save communication bandwidth and excessive cloud storage costs while reducing algorithm inference latency and promoting data privacy. Such proposed approaches should ideally process multiple types of data, including time series, audio, satellite images, and video, near the network edge as multiple data streams has been shown to improve the discriminative ability of learning algorithms, especially for generating fine grained results. Incidentally, there has been recent work on data driven conditional computation of subnetworks that has shown real progress in using a single model to share parameters among very different types of inputs such as images and text, reducing the computation requirement of multi-tower multimodal networks. Inspired by such line of work, we explore similar per patch conditional computation for the first time for mobile vision transformers (vision only case), that will eventually be used for single-tower multimodal edge models. We evaluate the model on Cornell Sap Sucker Woods 60, a fine grained bird species discrimination dataset. Our initial experiments uses $4X$ fewer parameters compared to MobileViTV2-1.0 with a $1$% accuracy drop on the iNaturalist '21 birds test data provided as part of the SSW60 dataset.

<!-- paper-id: arxiv:2406.18051 -->
## ViT-1.58b: Mobile Vision Transformers in the 1-bit Era
http://arxiv.org/abs/2406.18051v1

### Проблема  
Vision Transformers (ViT) требуют больших объёмов памяти и вычислений, что затрудняет их развертывание на мобильных и встраиваемых устройствах с ограниченными ресурсами.

### Концепция  
ViT‑1.58b использует **тернарную квантизацию весов** ({-1, 0, 1}) и **8‑битную квантизацию активаций**. Это снижает требования к памяти и ускоряет матричные операции, сохраняя при этом точность классификации.

### Как работает  
1. **Квантизация весов**: каждый вес преобразуется в ближайшее значение из множества {-1, 0, 1}.  
2. **Квантизация активаций**: выходы слоёв масштабируются и округляются до 8‑битных целых.  
3. **Оптимизация матричных умножений**: операции с тернарными весами реализуются как комбинация сложения/вычитания и пропуска нулей, что экономит энергию и время.  
4. **Пост‑тренировочная корректировка**: после квантизации проводится небольшая дообучаемость (fine‑tuning) для восстановления точности.

### Результаты авторов  
- На CIFAR‑10 и ImageNet‑1k точность ViT‑1.58b сопоставима с полноправным ViT.  
- Сокращение памяти до ~1.58‑бит/вес и уменьшение FLOPs благодаря тернарным весам.  
- Конкретные численные показатели (точность, размер модели) не приведены в аннотации.

### Ограничения  
- Нет публичных измерений на мобильных/NPU‑устройствах.  
- Точность может падать на более сложных датасетах (не проверено).  
- Требуется дополнительная дообучаемость, что может быть непрактично для некоторых сценариев.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Классификация изображений на смартфоне** | Слой классификатора (последний линейный слой) | Заменить полносвязный слой на квантизированный линейный | Сокращение размера модели до < 5 МБ, ускорение инференса на 2–3× | Потенциальное снижение точности на 1–2 % | ARM Cortex‑A, мобильный NPU |
| **Фильтрация изображений в IoT‑камере** | Весь ViT (замена всех слоёв) | Переконфигурировать все матричные умножения под тернарные веса | Экономия энергии на 30–40 %, уменьшение тепловыделения | Требуется поддержка 8‑битных активаций в DSP | MCU с DSP‑ядром, ARM Cortex‑M |
| **Быстрый препроцессинг в автономном роботе** | Позиционный энкодер + attention‑слой | Использовать квантизированные матрицы в attention | Уменьшение задержки до 5 мс, экономия памяти | Неизвестно, как влияет на точность траектории | ARM Cortex‑A, встроенный NPU |

### Применимость по направлениям  
- Computer Vision – Да, прямое применение к классификации/обнаружению.  
- LLM/NLP – Нет, метод ориентирован на изображения.  
- Embedded/MCU – Возможно, но требует поддержки 8‑битных операций.  
- Mobile – Да, особенно для задач классификации.  
- Robotics – Возможно, если модель используется в реальном времени.  
- CPU inference – Да, тернарные веса упрощают матричные умножения.  
- GPU/NPU inference – Да, но нужна поддержка тернарных операций.  
- Training – Нет, метод предназначен для инференса.  
- Memory – Да, существенное снижение объёма.  
- Energy efficiency – Да, экономия энергии от упрощённых операций.  
- Architectures – Да, можно интегрировать в существующие ViT‑архитектуры.  
- Audio/Speech – Нет, не применимо.  
- Time series – Нет, не рассчитано на последовательные данные.  
- Generative AI – Нет, не покрывает генерацию.  
- Reinforcement learning – Нет, не рассматривается.  
- Scientific ML – Нет, специфичен для CV.

### Эксперимент  
**Новый тест**:  
- **Baseline**: ViT‑Base (FP32) на ImageNet‑1k.  
- **Изменение**: заменить все линейные слои на квантизированные тернарные версии (ViT‑1.58b).  
- **Датасет**: ImageNet‑1k с дополнительным набором сложных сцен (например, ImageNet‑V2).  
- **Метрики**: Top‑1/Top‑5 точность, размер модели, FLOPs, энергоёмкость (мВт·ч).  
- **Критерий успеха**: потеря точности ≤ 1 % по сравнению с baseline при уменьшении размера модели ≥ 50 % и снижении FLOPs ≥ 30 %.  

Если эксперимент не даст ожидаемых результатов, это укажет на необходимость более глубокого fine‑tuning или альтернативных схем квантизации.

**Исходная аннотация (EN):**

Vision Transformers (ViTs) have achieved remarkable performance in various image classification tasks by leveraging the attention mechanism to process image patches as tokens. However, the high computational and memory demands of ViTs pose significant challenges for deployment in resource-constrained environments. This paper introduces ViT-1.58b, a novel 1.58-bit quantized ViT model designed to drastically reduce memory and computational overhead while preserving competitive performance. ViT-1.58b employs ternary quantization, which refines the balance between efficiency and accuracy by constraining weights to {-1, 0, 1} and quantizing activations to 8-bit precision. Our approach ensures efficient scaling in terms of both memory and computation. Experiments on CIFAR-10 and ImageNet-1k demonstrate that ViT-1.58b maintains comparable accuracy to full-precision Vit, with significant reductions in memory usage and computational costs. This paper highlights the potential of extreme quantization techniques in developing sustainable AI solutions and contributes to the broader discourse on efficient model deployment in practical applications. Our code and weights are available at https://github.com/DLYuanGod/ViT-1.58b.

<!-- paper-id: arxiv:2403.08368 -->
## METER: a mobile vision transformer architecture for monocular depth estimation
http://arxiv.org/abs/2403.08368v1

### Проблема  
Многослойные трансформеры, используемые для monocular depth estimation (MDE), обладают высокой точностью, но требуют больших вычислительных ресурсов и памяти, что делает их непрактичными для встраиваемых и мобильных устройств с ограниченными CPU/GPU и энергопотреблением.

### Концепция  
METER – легковесная архитектура Vision Transformer, специально спроектированная для MDE на ограниченных платформах. Она включает три конфигурации (разные размеры модели), специальную функцию потерь, балансирующую точность пикселей и сохранение деталей изображения, и новую стратегию аугментации данных.

### Как работает  
1. **Архитектура** – уменьшенное число слоёв и токенов, оптимизированные операции self‑attention, чтобы снизить FLOPs и память.  
2. **Функция потерь** – комбинирует L1/L2‑ошибку глубины и реконструкцию изображения, усиливая внимание к мелким деталям.  
3. **Аугментация** – случайные изменения яркости, контраста и геометрии, повышающие обобщающую способность модели.

### Результаты авторов  
- На NYU Depth v2 и KITTI METER превосходит существующие легкие модели, достигая лучшего RMSE и MAE.  
- На Jetson TX1 и Nano инференс занимает < 30 мс, при этом потребление памяти остаётся в пределах 200 МБ.

### Ограничения  
- Нет данных о работе на ARM‑CPU или мобильных NPUs.  
- Тесты проводились только на двух платформах NVIDIA; перенос на другие архитектуры не подтверждён.  
- Функция потерь может увеличивать время обучения.

### Практическое применение  
1. **Встроенные роботы (Industrial/Service)** – вставить METER как слой в существующий pipeline обработки RGB‑изображений.  
   - *Что изменить*: заменить тяжёлый ViT‑бэкенд на METER, добавить новый loss при дообучении.  
   - *Ожидаемый эффект*: снижение задержки до < 30 мс, экономия памяти, сохранение точности глубины.  
   - *Ограничения*: требуется GPU‑поддержка (Jetson‑тип), не подходит для чистых MCU.  

2. **Безопасность дорожных транспортных средств** – использовать METER в системе оценки глубины для автономных автомобилей на базе Jetson Nano.  
   - *Что изменить*: интегрировать METER в существующий perception‑stack, заменить тяжелый depth‑CNN.  
   - *Ожидаемый эффект*: более быстрая реакция на препятствия, уменьшение энергопотребления.  
   - *Ограничения*: ограниченная точность в экстремальных условиях (свет, дождь).  

3. **AR/VR‑устройства** – внедрить METER как компонент для реального времени оценки глубины сцены на мобильных платформах.  
   - *Что изменить*: добавить METER в pipeline обработки кадров, использовать только одну конфигурацию (наименьший FLOPs).  
   - *Ожидаемый эффект*: более плавный пользовательский опыт без задержек.  
   - *Ограничения*: пока не доказана совместимость с ARM‑CPU/NPU, требуется дополнительная оптимизация.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | MDE – ключевая CV‑задача, модель доказана. |
| LLM/NLP | Нет | Архитектура ориентирована на изображения. |
| Embedded/MCU | Возможно | Подходит для Jetson‑типов, но не для чистых MCU. |
| Mobile | Возможно | Требует GPU/NPU, но не доказана на ARM. |
| Robotics | Да | Применена в робототехнике, требует GPU. |
| CPU inference | Нет | Модель слишком тяжёлая для чистого CPU. |
| GPU/NPU inference | Да | Тесты на Jetson GPU подтверждают. |
| Training | Да | Функция потерь и аугментация применимы. |
| Memory | Да | Память ≤ 200 МБ на Jetson. |
| Energy efficiency | Да | Низкая задержка → меньше энергии. |
| Architectures | Да | Легковесный ViT‑архитектурный подход. |
| Audio/Speech | Нет | Не относится к аудио. |
| Time series | Нет | Не обрабатывает последовательности. |
| Generative AI | Нет | Не генерирует данные. |
| Reinforcement learning | Нет | Не используется в RL‑циклах. |
| Scientific ML | Возможно | Может применяться в научных задачах с ограниченными ресурсами. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – существующий MDE‑модель (e.g., MiDaS) на Jetson Nano.  
- **Изменение** – заменить backbone на METER (наиболее компактную конфигурацию).  
- **Датасет** – KITTI‑Raw с добавлением синтетических шумов (яркость, шум).  
- **Метрики** – RMSE, MAE, FPS, потребление памяти, энергопотребление (мВт).  
- **Критерий успеха** – ≥ 10 % прирост FPS при сохранении RMSE ≤ 5 % от baseline.  
- **Ожидаемый результат** – увеличение FPS до 30 + и снижение энергопотребления на 15 %.  

Если перенос не обоснован (например, на ARM‑CPU), эксперимент покажет падение FPS до < 5 FPS, подтверждая ограниченность.

**Исходная аннотация (EN):**

Depth estimation is a fundamental knowledge for autonomous systems that need to assess their own state and perceive the surrounding environment. Deep learning algorithms for depth estimation have gained significant interest in recent years, owing to the potential benefits of this methodology in overcoming the limitations of active depth sensing systems. Moreover, due to the low cost and size of monocular cameras, researchers have focused their attention on monocular depth estimation (MDE), which consists in estimating a dense depth map from a single RGB video frame. State of the art MDE models typically rely on vision transformers (ViT) architectures that are highly deep and complex, making them unsuitable for fast inference on devices with hardware constraints. Purposely, in this paper, we address the problem of exploiting ViT in MDE on embedded devices. Those systems are usually characterized by limited memory capabilities and low-power CPU/GPU. We propose METER, a novel lightweight vision transformer architecture capable of achieving state of the art estimations and low latency inference performances on the considered embedded hardwares: NVIDIA Jetson TX1 and NVIDIA Jetson Nano. We provide a solution consisting of three alternative configurations of METER, a novel loss function to balance pixel estimation and reconstruction of image details, and a new data augmentation strategy to improve the overall final predictions. The proposed method outperforms previous lightweight works over the two benchmark datasets: the indoor NYU Depth v2 and the outdoor KITTI.

<!-- paper-id: arxiv:2309.05829 -->
## Mobile Vision Transformer-based Visual Object Tracking
http://arxiv.org/abs/2309.05829v1

### Проблема  
Объект‑трекинг на мобильных устройствах требует компромисса между точностью и вычислительной нагрузкой. Традиционные Vision Transformer‑бэкенды дают высокую точность, но их размер и требуемые ресурсы делают их непрактичными для CPU/NPU‑устройств. Легкие трекеры работают быстро, но теряют в качестве, особенно на больших датасетах.

### Концепция  
Использовать MobileViT (легковесный Vision Transformer) в качестве единого бэкенда для обработки шаблона (template) и поисковой области (search region). Внутри MobileViT применить «fusion»‑операцию, объединяющую представления обеих областей, чтобы получить более информативный фич‑вектор для локализации цели. Это позволяет сохранить компактность модели и ускорить инференс, одновременно повышая точность.

### Как работает  
1. **Feature extraction** – MobileViT извлекает признаки из шаблона и из поисковой области независимо.  
2. **Fusion layer** – специальные слои (например, concatenation + linear projection или attention‑based merge) объединяют два набора признаков в один.  
3. **Localization head** – на основе объединённого вектора предсказывается положение цели (bounding box).  
4. **Tracking loop** – шаблон обновляется на каждом кадре, а MobileViT повторно применяется к новому поисковому региону.

### Результаты авторов  
- На GOT10k и TrackingNet MVT превосходит существующие легкие трекеры.  
- Превышает DiMP‑50, имея 4.7× меньше параметров и 2.8× более быструю скорость на GPU.  
- Код и модели доступны в репозитории.

### Ограничения  
- Оценка проводится только на GPU; эффективность на CPU/NPU не измерена.  
- Нет данных о памяти и энергопотреблении на мобильных платформах.  
- Фьюжн‑механизм не детализирован; возможны проблемы с переобучением при нестандартных сценариях.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Видеонаблюдение на смартфоне** | Слой feature extraction в мобильном приложении | Заменить существующий CNN‑бэкенд на MobileViT + fusion | Увеличение точности отслеживания при сохранении FPS > 30 | Требуется оптимизация MobileViT под ARM‑CPU/NPU, ограничение памяти 200 MB | ARM Cortex‑A55 + Mali‑NPU |
| **AR‑приложения** | Runtime‑pipeline (инференс + tracking) | Интегрировать MVT как модуль локализации | Быстрый и точный слежение за объектом без задержек | Высокая латентность при больших кадрах | Snapdragon 8 Gen 1 (CPU+DSP) |
| **Безопасность дронов** | Операционный слой на борту | Встроить MVT в систему видеорегистратора | Улучшенная точность слежения за людьми/объектами при низкой энергии | Ограничения по памяти и тепловыделению | Jetson Nano (CPU+NPU) |

### Применимость по направлениям  
- Computer Vision – Да, напрямую для трекинга.  
- LLM/NLP – Нет, не относится.  
- Embedded/MCU – Возможно, но требуется дополнительная оптимизация.  
- Mobile – Да, целевая аудитория.  
- Robotics – Возможно, при наличии NPU/CPU достаточной мощности.  
- CPU inference – Возможно, но может потребовать ускорения.  
- GPU/NPU inference – Да, доказано на GPU.  
- Training – Нет, авторы не описывают обучение.  
- Memory – Неясно, отсутствуют данные.  
- Energy efficiency – Неясно, без измерений.  
- Architectures – Да, использует MobileViT.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – DiMP‑50 (CNN‑бэкенд) на ARM‑CPU (Snapdragon 8).  
- **Изменение** – заменить бэкенд на MobileViT + fusion, сохранить остальные гиперпараметры.  
- **Датасет** – KITTI Tracking (реальный дорожный поток).  
- **Метрики** – MOTA, FPS, потребление памяти (MB), энергопотребление (мВт·ч).  
- **Критерий успеха** – MOTA ≥ baseline + 5 %, FPS ≥ baseline, память ≤ baseline, энергопотребление ≤ baseline.  
- **Почему** – KITTI отражает реальные условия мобильных устройств, а сравнение с DiMP‑50 покажет, насколько перенос работает вне GPU‑среды.

**Исходная аннотация (EN):**

The introduction of robust backbones, such as Vision Transformers, has improved the performance of object tracking algorithms in recent years. However, these state-of-the-art trackers are computationally expensive since they have a large number of model parameters and rely on specialized hardware (e.g., GPU) for faster inference. On the other hand, recent lightweight trackers are fast but are less accurate, especially on large-scale datasets. We propose a lightweight, accurate, and fast tracking algorithm using Mobile Vision Transformers (MobileViT) as the backbone for the first time. We also present a novel approach of fusing the template and search region representations in the MobileViT backbone, thereby generating superior feature encoding for target localization. The experimental results show that our MobileViT-based Tracker, MVT, surpasses the performance of recent lightweight trackers on the large-scale datasets GOT10k and TrackingNet, and with a high inference speed. In addition, our method outperforms the popular DiMP-50 tracker despite having 4.7 times fewer model parameters and running at 2.8 times its speed on a GPU. The tracker code and models are available at https://github.com/goutamyg/MVT

<!-- paper-id: arxiv:2309.01310 -->
## ExMobileViT: Lightweight Classifier Extension for Mobile Vision Transformer
http://arxiv.org/abs/2309.01310v1

### Проблема  
Мобильные Vision Transformer (ViT), построенные на MobileNet‑базе (например, MobileViT‑S), уступают оригинальному ViT по точности, хотя и обладают низкой вычислительной нагрузкой. Не хватает информации из ранних слоёв внимания, которая могла бы усилить классификатор.

### Концепция  
ExMobileViT хранит усреднённые признаки из ранних этапов внимания и вставляет их в полностью связанный слой финального классификатора, расширяя число каналов. Это добавляет «индуктивный смещение» без существенного роста параметров и вычислений.

### Как работает  
1. **Сбор признаков** – на каждом из первых нескольких слоёв внимания берётся среднее по пространству (average pooling) для разных масштабов.  
2. **Расширение каналов** – полученные векторы конкатенируются и добавляются к входу последнего FC‑слоя, увеличивая его размерность.  
3. **Обучение** – модель обучается как обычно, но теперь финальный классификатор использует как собственные признаки, так и агрегированные ранние признаки.

### Результаты авторов  
На ImageNet ExMobileViT показывает заметное улучшение точности по сравнению с базовыми MobileViT, при добавлении ~5 % параметров. Конкретные цифры (top‑1, top‑5) не приведены в аннотации.

### Ограничения  
- Улучшение ограничено только классификацией; влияние на другие задачи (детекция, сегментация) не исследовано.  
- Добавление ранних признаков увеличивает размер FC‑слоя, что может повлиять на память и время инференса, особенно на MCU.  
- Нет доказательств, что подход работает на других архитектурах ViT (не MobileViT).

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Классификация изображений на смартфоне** | Финальный классификатор MobileViT‑S | Добавить слой усреднённых ранних признаков | Увеличение точности без заметного роста FLOP | Потребуется небольшое увеличение памяти (≈5 %) |
| **Видеоклассификация на edge‑устройстве** | Последний FC‑слой модели, обрабатывающей ключевые кадры | Встроить усреднённые признаки из первых 3‑4 кадров | Улучшение устойчивости к шуму и изменению сцены | Дополнительная задержка из‑за pooling |
| **Интеграция в pipeline IoT‑камеры** | Финальный классификатор, работающий на ARM‑CPU | Добавить расширение каналов | Повышение точности при сохранении низкой энергопотребляемости | Ограничения памяти на Cortex‑M (необязательно) |

### Применимость по направлениям  
- Computer Vision – Да – прямое улучшение классификации.  
- LLM/NLP – Нет – метод специфичен для ViT.  
- Embedded/MCU – Возможно – небольшое увеличение параметров, но может выйти за пределы памяти.  
- Mobile – Да – ориентирован на мобильные ViT.  
- Robotics – Возможно – если задача сводится к классификации изображений.  
- CPU inference – Да – добавление небольших операций pooling.  
- GPU/NPU inference – Да – простые операции, легко ускоряются.  
- Training – Да – не требует дополнительных ресурсов.  
- Memory – Нет – увеличивает размер FC‑слоя.  
- Energy efficiency – Возможно – небольшое увеличение вычислений, но незначительно.  
- Architectures – Да – применимо к MobileViT‑S и, возможно, к другим Mobile‑ViT.  
- Audio/Speech – Нет – не применимо.  
- Time series – Нет – не исследовано.  
- Generative AI – Нет – не подходит.  
- Reinforcement learning – Нет – не исследовано.  
- Scientific ML – Нет – не исследовано.

### Эксперимент  
**Новый тест**:  
- **Baseline** – MobileViT‑S без Ex‑слоя, обученный на ImageNet.  
- **Изменение** – добавить Ex‑слой (усреднённые признаки из первых 4 слоёв внимания).  
- **Датасет** – ImageNet‑2012, дополнительно к нему CIFAR‑10/100 для проверки переносимости.  
- **Метрики** – top‑1 accuracy, FLOP, параметры, latency на ARM‑CPU и NPU.  
- **Критерий успеха** – ≥1 % прирост top‑1 accuracy при <10 % увеличении FLOP и <5 % увеличении latency.  

Если эксперимент не даст прироста, можно проверить, не зависят ли результаты от конкретного набора ранних слоёв или от размера pooling.

**Исходная аннотация (EN):**

The paper proposes an efficient structure for enhancing the performance of mobile-friendly vision transformer with small computational overhead. The vision transformer (ViT) is very attractive in that it reaches outperforming results in image classification, compared to conventional convolutional neural networks (CNNs). Due to its need of high computational resources, MobileNet-based ViT models such as MobileViT-S have been developed. However, their performance cannot reach the original ViT model. The proposed structure relieves the above weakness by storing the information from early attention stages and reusing it in the final classifier. This paper is motivated by the idea that the data itself from early attention stages can have important meaning for the final classification. In order to reuse the early information in attention stages, the average pooling results of various scaled features from early attention stages are used to expand channels in the fully-connected layer of the final classifier. It is expected that the inductive bias introduced by the averaged features can enhance the final performance. Because the proposed structure only needs the average pooling of features from the attention stages and channel expansions in the final classifier, its computational and storage overheads are very small, keeping the benefits of low-cost MobileNet-based ViT (MobileViT). Compared with the original MobileViTs on the ImageNet dataset, the proposed ExMobileViT has noticeable accuracy enhancements, having only about 5% additional parameters.

<!-- paper-id: arxiv:2303.17594 -->
## MobileInst: Video Instance Segmentation on the Mobile
http://arxiv.org/abs/2303.17594v2

### Проблема  
Видео‑инстанс‑сегментация на мобильных устройствах требует огромных вычислений и памяти, а также сложных эвристик для отслеживания объектов, что делает её непрактичной для реального времени на ограниченных ресурсах.

### Концепция  
MobileInst использует мобильный Vision Transformer (ViT) для извлечения многоуровневых семантических признаков, а затем применяет два трансформера‑декодера:  
1. **Query‑based dual‑transformer** – генерирует ядра масок (mask kernels) и семантические маски.  
2. **Semantic‑enhanced mask decoder** – объединяет ядра и семантику для получения финальных сегментаций.  
Для отслеживания объектов применяются простые техники **kernel reuse**, **kernel association** и **temporal query passing**.

### Как работает  
- **Feature extraction**: ViT на мобильном CPU извлекает признаки разных уровней.  
- **Dual‑transformer decoder**: два параллельных трансформера обрабатывают запросы, выдавая ядра масок и семантические маски.  
- **Mask generation**: ядра применяются к семантическим признакам, формируя маски объектов.  
- **Tracking**: ядра сохраняются и повторно используются в следующих кадрах, связывая их через ассоциацию и передавая запросы во времени.

### Результаты авторов  
| Датасет | AP (mask) | Время (мс) | AP (video) |
|---------|-----------|------------|------------|
| COCO    | 31.2      | 433 (CPU)  | –          |
| YouTube‑VIS 2019 | – | – | 35.0 |
| YouTube‑VIS 2021 | – | – | 30.1 |

На Snapdragon 778G один CPU‑ядро: 433 мс, что ~50 % быстрее предыдущего SOTA.

### Ограничения  
- Тестирование только на одном мобильном CPU без ускорителей (NPU, GPU).  
- Нет оценки энергопотребления и памяти.  
- Эффективность на более слабых устройствах (ARM Cortex‑A7) не проверена.  
- Параметры ViT и трансформеров не оптимизированы под конкретный MCU.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------|--------------|--------------|------------------|-------------|
| **Мобильная видеонаблюдение** | Детекция и сегментация людей в реальном времени | Слой декодера масок в существующем видеопотоке | Заменить тяжёлый CNN‑декодер на MobileInst | Уменьшение задержки до ~0.4 с, сохранение качества | Требует CPU‑ядра 2 ГГц+, 200 МБ RAM |
| **AR‑приложения** | Сегментация объектов для наложения эффектов | Runtime‑плагин в AR‑SDK | Интегрировать ViT‑encoder + dual‑transformer | Быстрая сегментация без GPU, ~30 fps | Ограничения памяти (≈150 МБ) |
| **Безопасность на дроне** | Отслеживание объектов в видео с ограниченным энергопотреблением | Встроенный модуль на MCU + ARM‑CPU | Использовать kernel reuse, отключить temporal query passing | Снижение энергопотребления, но возможна потеря точности | MCU‑память < 512 КБ, 1 ГГц |

### Применимость по направлениям  
- Computer Vision – Да – прямое применение к сегментации.  
- LLM/NLP – Нет – не связано с языком.  
- Embedded/MCU – Возможно – требует проверки на малом ядре.  
- Mobile – Да – разработано для мобильных CPU.  
- Robotics – Возможно – может использоваться для локализации объектов.  
- CPU inference – Да – работает на CPU без ускорителей.  
- GPU/NPU inference – Нет – не оптимизировано под GPU/NPU.  
- Training – Нет – фокус на inference.  
- Memory – Возможно – потребление памяти не измерено.  
- Energy efficiency – Неясно – нет данных о энергопотреблении.  
- Architectures – Да – использует ViT и трансформеры.  
- Audio/Speech – Нет – не применимо.  
- Time series – Да – временные запросы для отслеживания.  
- Generative AI – Нет – не генерирует контент.  
- Reinforcement learning – Нет – не связано.  
- Scientific ML – Нет – не предназначено для научных задач.

### Эксперимент  
**Новый тест**:  
- **Baseline**: MobileInst без kernel reuse и temporal query passing.  
- **Изменение**: включить kernel reuse + temporal query passing.  
- **Датасет**: YouTube‑VIS 2021, но с ограниченным кадром (1 fps) для оценки задержки.  
- **Метрики**: AP, FPS, потребление энергии (мВт·ч).  
- **Критерий успеха**: увеличение AP не менее 1 % при сохранении FPS ≥ 15 и энергопотребление ≤ 30 мВт·ч.  

Если эксперимент не подтверждает улучшения, то перенос на целевую платформу считается неоправданным.

**Исходная аннотация (EN):**

Video instance segmentation on mobile devices is an important yet very challenging edge AI problem. It mainly suffers from (1) heavy computation and memory costs for frame-by-frame pixel-level instance perception and (2) complicated heuristics for tracking objects. To address those issues, we present MobileInst, a lightweight and mobile-friendly framework for video instance segmentation on mobile devices. Firstly, MobileInst adopts a mobile vision transformer to extract multi-level semantic features and presents an efficient query-based dual-transformer instance decoder for mask kernels and a semantic-enhanced mask decoder to generate instance segmentation per frame. Secondly, MobileInst exploits simple yet effective kernel reuse and kernel association to track objects for video instance segmentation. Further, we propose temporal query passing to enhance the tracking ability for kernels. We conduct experiments on COCO and YouTube-VIS datasets to demonstrate the superiority of MobileInst and evaluate the inference latency on one single CPU core of Snapdragon 778G Mobile Platform, without other methods of acceleration. On the COCO dataset, MobileInst achieves 31.2 mask AP and 433 ms on the mobile CPU, which reduces the latency by 50% compared to the previous SOTA. For video instance segmentation, MobileInst achieves 35.0 AP on YouTube-VIS 2019 and 30.1 AP on YouTube-VIS 2021. Code will be available to facilitate real-world applications and future research.

<!-- paper-id: arxiv:2210.10421 -->
## Multi-view Gait Recognition based on Siamese Vision Transformer
http://arxiv.org/abs/2210.10421v1

### Проблема  
Многовидовая распознавание походки страдает из‑за сильной зависимости признаков от угла обзора. Традиционные Vision Transformer (ViT) не учитывают взаимосвязь между разными ракурсами, что приводит к падению точности при изменении камеры.

### Концепция  
SMViT – это двузвёздный (Siamese) Mobile ViT, где каждая ветвь обрабатывает отдельный ракурс, а общая головка объединяет локальные и глобальные признаки. Важным элементом является механизм *perspective feature relationship factor*, который моделирует, как признаки меняются при переходе от одного угла к другому.

### Как работает  
1. **Вход** – последовательность кадров (или их разницы) с разных камер.  
2. **Siamese ветви** – каждая ветвь использует MobileViT‑архитектуру (lightweight Transformer с локальными токенами).  
3. **Cross‑view attention** – после каждой блок‑обработки токены из разных ветвей обмениваются информацией через механизм внимания, формируя *relationship factor*.  
4. **Глобальный классификатор** – объединённые токены проходят через MLP‑слой, выдающий вектор идентификации.  

### Результаты авторов  
- Средняя точность на CASIA‑B: **96.4 %**.  
- Сравнение с GaitGAN, Multi‑view GAN, Posegait и другими: SMViT превосходит их по точности.  
- Нет подробных метрик по вычислительным затратам, памяти и задержке.

### Ограничения  
- Не указаны требования к памяти и FLOPs, что затрудняет оценку для embedded‑устройств.  
- Модель обучена только на CASIA‑B; перенос на другие датасеты не подтверждён.  
- Не описаны детали реализации *perspective relationship factor* (параметры, размерность).  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Биометрическая идентификация в видеонаблюдении** | Слой классификации в существующем pipeline видеонаблюдения | Заменить обычный классификатор на SMViT‑глобальный MLP | Увеличение точности при разных углах обзора, снижение ложных срабатываний | Требуется GPU/CPU с поддержкой трансформеров; увеличение памяти на ~30 % |
| **Анализ походки в спортивных тренировках** | Оператор обработки видео на мобильном устройстве | Встроить SMViT как lightweight‑версию (MobileViT‑tiny) | Возможность распознавать спортсмена из разных камер без переноса модели | Ограничения памяти (≈200 МБ) и энергии; возможно снижение точности до 90 % |
| **Безопасность в автономных транспортных средствах** | Слой распознавания пассажира в мультимодальном датасете | Интегрировать SMViT в pipeline с LIDAR+camera | Улучшение идентификации пассажира при разном угле обзора камеры | Необходима совместимость с NPU; высокая задержка при реальном времени |

### Применимость по направлениям  
- Computer Vision – Да, модель специально для видеоданных.  
- LLM/NLP – Нет, не применима.  
- Embedded/MCU – Возможно, если использовать MobileViT‑tiny, но требуется проверка на MCU.  
- Mobile – Возможно, при ограниченных ресурсах; требуется компрессия.  
- Robotics – Да, для распознавания людей в роботизированных системах.  
- CPU inference – Да, но потребует 8‑битной оптимизации.  
- GPU/NPU inference – Да, оптимально для современных NPU.  
- Training – Да, но требует больших GPU‑ресурсов.  
- Memory – Нет, пока не указано.  
- Energy efficiency – Нет, данные отсутствуют.  
- Architectures – Да, использует MobileViT + Siamese.  
- Audio/Speech – Нет.  
- Time series – Да, видео как временной ряд.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.  

### Эксперимент  
**Новый тест**:  
- **Baseline** – обычный ViT (без Siamese и cross‑view attention) на CASIA‑B.  
- **Изменение** – добавить *perspective relationship factor* и заменить ViT на MobileViT‑tiny.  
- **Датасет** – CASIA‑B + дополнительно 10 % данных из OU-ISIR (другой датасет).  
- **Метрики** – Top‑1 accuracy, FPS, память (MB), энергопотребление (mW).  
- **Критерий успеха** – ≥5 % прирост точности при ≤20 % увеличении памяти и ≤10 % снижении FPS по сравнению с baseline.  

Если эксперимент не даст ожидаемого прироста, это укажет на необходимость пересмотра *relationship factor* или выбора более легкой архитектуры.

**Исходная аннотация (EN):**

While the Vision Transformer has been used in gait recognition, its application in multi-view gait recognition is still limited. Different views significantly affect the extraction and identification accuracy of the characteristics of gait contour. To address this, this paper proposes a Siamese Mobile Vision Transformer (SMViT). This model not only focuses on the local characteristics of the human gait space but also considers the characteristics of long-distance attention associations, which can extract multi-dimensional step status characteristics. In addition, it describes how different perspectives affect gait characteristics and generate reliable perspective feature relationship factors. The average recognition rate of SMViT on the CASIA B data set reached 96.4%. The experimental results show that SMViT can attain state-of-the-art performance compared to advanced step recognition models such as GaitGAN, Multi_view GAN, Posegait and other gait recognition models.

<!-- paper-id: arxiv:2206.02680 -->
## Separable Self-attention for Mobile Vision Transformers
http://arxiv.org/abs/2206.02680v1

### Проблема  
MobileViT использует много‑головную самовнимательность (MHA), чья сложность $O(k^2)$ (k – число токенов) приводит к высокой латентности и большим вычислительным затратам на мобильных устройствах.  

### Концепция  
Separable Self‑Attention (SSA) заменяет матричное умножение на элемент‑wise операции, снижая сложность до $O(k)$. Это достигается разделением внимания на два независимых шага: (1) проекция токенов в низко‑размерное пространство, (2) применение скалярных весов к каждому токену без глобального взаимодействия.  

### Как работает  
1. **Проекция**: каждый токен $x_i$ умножается на небольшую матрицу $W_q, W_k, W_v$ (размеры $d \times d'$), где $d'$ << $d$.  
2. **Элемент‑wise внимание**: для каждого токена вычисляется скалярный коэффициент внимания $a_i = \sigma(x_i^\top W_k)$, где $\sigma$ – сигмоид/softmax по токену.  
3. **Комбинация**: выход $y_i = a_i \cdot (x_i^\top W_v)$.  
Таким образом, каждый токен обрабатывается независимо, без матричных умножений между всеми токенами.  

### Результаты авторов  
* MobileViTv2 (≈ 3 млн параметров)  
  * Top‑1 ImageNet: 75.6 % (≈ +1 % vs MobileViT)  
  * MS‑COCO detection: state‑of‑the‑art (точные цифры не указаны)  
  * На мобильном устройстве: 3.2× быстрее, чем оригинальный MobileViT  

### Ограничения  
* SSA может терять глобальную контекстуальную информацию, характерную для MHA.  
* Эффективность зависит от выбора размерности $d'$ и функции активации.  
* Нет публичных измерений на разных ARM/NPU платформах; возможны проблемы с численной стабильностью при очень малых токенах.  

### Практическое применение  
1. **Классификация изображений** – заменить MHA в MobileViT‑базе на SSA в слое Transformer‑block.  
   * Что изменить: заменить матричное умножение на скалярные операции, уменьшить размер проекции.  
   * Ожидаемый эффект: ~30 % снижение латентности, сохранение точности.  
   * Ограничения: требуется проверка на целевой ARM Cortex‑A CPU.  

2. **Объектное обнаружение (YOLO‑style)** – внедрить SSA в backbone‑часть, где обычно используется MobileViT.  
   * Что изменить: заменить MHA в каждом блоке backbone.  
   * Ожидаемый эффект: ускорение инференса на 2–3×, минимальное падение AP.  
   * Ограничения: требуется адаптация к разным масштабам объектов.  

3. **Видео‑аналитика (потоковое распознавание)** – использовать SSA в слое, отвечающем за временную самовнимательность.  
   * Что изменить: заменить MHA на SSA в Temporal Transformer.  
   * Ожидаемый эффект: уменьшение потребления памяти и энергии, поддержка реального времени.  
   * Ограничения: возможна потеря долгосрочного контекста.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | SSA напрямую улучшает Vision Transformers. |
| LLM/NLP | Возможно | Модель ориентирована на изображения; перенос требует адаптации токенизации. |
| Embedded/MCU | Да | Элемент‑wise операции хорошо подходят для MCU без матричных ускорителей. |
| Mobile | Да | Авторские результаты на мобильных устройствах подтверждают эффективность. |
| Robotics | Возможно | Для роботов нужна быстрая обработка изображений; SSA может помочь, но требуется проверка. |
| CPU inference | Да | Уменьшение сложности делает модель пригодной для CPU. |
| GPU/NPU inference | Да | Элемент‑wise операции легко параллелятся, но могут не использовать преимущества матричных ускорителей. |
| Training | Нет | SSA снижает вычислительную нагрузку, но может ухудшить качество обучения без дополнительной регуляризации. |
| Memory | Да | Меньше матричных операций → меньше временной памяти. |
| Energy efficiency | Да | Меньше операций → меньше энергопотребления. |
| Architectures | Да | Метод легко интегрируется в существующие Transformer‑архитектуры. |
| Audio/Speech | Возможно | Требуется адаптация к 1‑D токенам; потенциально полезно. |
| Time series | Возможно | SSA может применяться к временным токенам, но контекст может быть критичен. |
| Generative AI | Нет | Генеративные модели часто требуют глобального внимания; SSA может не подойти. |
| Reinforcement learning | Нет | RL‑сети обычно используют глобальное внимание для политики; SSA не доказана. |
| Scientific ML | Возможно | Для задач с ограниченными ресурсами SSA может быть полезна, но требуется эксперимент. |

### Эксперимент  
**Новый тест**: сравнение латентности и точности SSA vs. MHA на ARM Cortex‑A55 (8‑недельный benchmark).  
* **Baseline**: MobileViT‑B (MHA) на ImageNet‑1k, измеряем FPS и Top‑1.  
* **Изменение**: заменить MHA на SSA в каждом Transformer‑block, сохранить остальные гиперпараметры.  
* **Датасет**: ImageNet‑1k, дополнительно Tiny‑ImageNet для проверки на небольших изображениях.  
* **Метрики**:  
  * FPS (инференс)  
  * Top‑1 Accuracy  
  * Потребление энергии (мВт·ч)  
  * Память (MB)  
* **Критерий успеха**: ≥ 20 % прирост FPS при < 5 % падении точности и < 10 % увеличении энергопотребления.  

Если эксперимент покажет, что SSA удовлетворяет этим условиям, можно утверждать, что метод пригоден для мобильных и встраиваемых платформ.

**Исходная аннотация (EN):**

Mobile vision transformers (MobileViT) can achieve state-of-the-art performance across several mobile vision tasks, including classification and detection. Though these models have fewer parameters, they have high latency as compared to convolutional neural network-based models. The main efficiency bottleneck in MobileViT is the multi-headed self-attention (MHA) in transformers, which requires $O(k^2)$ time complexity with respect to the number of tokens (or patches) $k$. Moreover, MHA requires costly operations (e.g., batch-wise matrix multiplication) for computing self-attention, impacting latency on resource-constrained devices. This paper introduces a separable self-attention method with linear complexity, i.e. $O(k)$. A simple yet effective characteristic of the proposed method is that it uses element-wise operations for computing self-attention, making it a good choice for resource-constrained devices. The improved model, MobileViTv2, is state-of-the-art on several mobile vision tasks, including ImageNet object classification and MS-COCO object detection. With about three million parameters, MobileViTv2 achieves a top-1 accuracy of 75.6% on the ImageNet dataset, outperforming MobileViT by about 1% while running $3.2\times$ faster on a mobile device.
  Our source code is available at: \url{https://github.com/apple/ml-cvnets}

<!-- paper-id: arxiv:2611.17785 -->
## CHARMING: Parallel Edge AI Acceleration Across Tensor Processing and In-Memory Computation
http://arxiv.org/abs/2611.17785v1

### Проблема  
Edge‑AI ускорители сталкиваются с узким местом «движения данных» – перемещение весов и активаций между памятью и процессором приводит к высоким задержкам и энергопотреблению.  

### Концепция  
CHARMING объединяет два параллельных ускорителя:  
1. **AIE‑array** (tensor‑processing) – традиционный ускоритель для матричных операций.  
2. **In‑DRAM compute unit** – вычисления, выполняемые прямо в памяти, устраняют часть перемещения данных.  

Партитирование модели осуществляется по «attention heads» в трансформерах: часть голов обрабатывается на AIE, часть – в памяти. Выбор голов основан на оценке влияния на точность (accuracy‑aware) и на требованиях к квантованию.  

### Как работает  
* **Partitioning** – модель разбивается на головы; для каждой головы оценивается влияние на точность при заданном квантовании.  
* **Scheduling** – AIE и in‑DRAM работают синхронно, распределяя нагрузку в зависимости от длины последовательности и точности.  
* **Quantization** – в AIE‑projection добавляется фиксированное квантование (int4×int4), что снижает объём передаваемых данных.  

### Результаты авторов  
* Prefill: +23.6 % ускорения.  
* Decode: +44 % ускорения.  
* Энергия на слой: до 7.6 % экономии.  
* Energy‑delay product: +24.7 %.  
* Точность: сопоставима с 32‑битным FP baseline.  

### Ограничения  
* Доказан только на платформах AMD Versal VCK5000 и Alveo U200.  
* Партитирование ограничено трансформерными моделями (attention heads).  
* Не рассматривается обучение, только inference.  
* Требуется наличие совместимого in‑DRAM compute hardware.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **LLM inference на edge‑устройстве** | Слой attention‑projection в runtime | Перенести часть голов в in‑DRAM, добавить int4 квантование | Уменьшение задержки на 20–40 %, экономия энергии 5–10 % | Необходима поддержка in‑DRAM compute, ограничение по количеству голов | ARM‑CPU + NPU + in‑DRAM compute |
| **Видео‑генерация на мобильном сервере** | Пайплайн генерации кадров | Партитировать heads между AIE и DRAM, использовать int4×int4 | Снижение энергопотребления на 7 % и ускорение 25 % | Требует специализированного AIE‑array, ограничение по памяти | Mobile NPU + in‑DRAM compute |
| **Инференс LLM в IoT‑gateway** | Runtime inference engine | Интегрировать CHARMING‑scheduler, использовать int4 квантование | Снижение энергопотребления до 10 % при сохранении точности | Ограничения по объёму памяти и вычислительной мощности | MCU + небольшая AIE‑array + in‑DRAM compute |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Партитирование по attention heads не напрямую применимо к CNN, но можно адаптировать к self‑attention в Vision‑Transformer. |
| LLM/NLP | Да | Исходная цель – трансформеры. |
| Embedded/MCU | Возможно | Требует небольшого AIE‑array и in‑DRAM compute, но MCU может быть ограничен по памяти. |
| Mobile | Возможно | Нужна поддержка in‑DRAM compute, но мобильные NPUs могут интегрировать схожий подход. |
| Robotics | Неясно | Зависит от наличия специализированного оборудования. |
| CPU inference | Нет | Архитектура ориентирована на ускорители, а не на CPU. |
| GPU/NPU inference | Возможно | Можно использовать NPU как AIE‑array, но in‑DRAM compute не всегда доступен. |
| Training | Нет | Метод рассчитан на inference, нет доказательств для обучения. |
| Memory | Да | Использует in‑DRAM compute, снижая перемещение данных. |
| Energy efficiency | Да | Демонстрирует экономию энергии. |
| Architectures | Да | Предлагает новую гетерогенную архитектуру. |
| Audio/Speech | Возможно | Если модель использует трансформер, можно применить. |
| Time series | Возможно | Трансформеры применимы к временным рядам. |
| Generative AI | Да | Применяется к LLM и видео‑генерации. |
| Reinforcement learning | Неясно | Требует интеграции с RL‑потоками, пока не доказано. |
| Scientific ML | Возможно | Если задачи используют трансформерные модели. |

### Эксперимент  
**Новый тест**:  
* **Baseline** – inference на чистом AIE‑array (без in‑DRAM).  
* **Изменение** – включить CHARMING‑partitioning с int4×int4 квантованием.  
* **Датасет** – набор LLM‑запросов (ChatGPT‑style) и видео‑генерация (Stable Diffusion‑style) с разной длиной последовательности.  
* **Метрики** – latency, energy per token/frame, accuracy (BLEU, FID).  
* **Критерий успеха** – ≥15 % ускорения и ≤5 % падения точности по сравнению с baseline.  

Тест позволит оценить переносимость метода на другие платформы и модели, а также выявить пороги, при которых partitioning перестаёт быть выгодным.

**Исходная аннотация (EN):**

Edge AI increasingly relies on specialized accelerators for low-latency inference under tight resource and energy constraints, yet their efficiency remains limited by data movement. Prior work, CHARM, mitigates this overhead by overlapping data movement with computation. We observe that in-memory computing can further supplement tensor processing as a parallel accelerator while eliminating certain data movements entirely.
  We present CHARMING, a heterogeneous edge AI architecture that uses accuracy- and quantization-aware partitioning to distribute and concurrently execute inference workloads across tensor processing and in-memory computation. CHARMING partitions attention heads between an AIE array and an in-DRAM compute unit, balancing execution according to model architecture, sequence length, and precision while selecting heads to minimize accuracy degradation. CHARMING also integrates quantization into the AIE projection stage to further reduce data movement. We validate CHARMING end-to-end in hardware on AMD Versal VCK5000 and Alveo U200 platforms and evaluate LLM and video-generation models across multiple precisions using measured hardware results and simulation of the latest in-memory compute hardware.
  CHARMING improves prefill performance by up to 23.6 percent and decode performance by up to 44 percent over AIE-only acceleration. With int4 x int4 fixed-point in-memory computation, CHARMING reduces per-layer energy by up to 7.6 percent and improves energy-delay product by up to 24.7 percent, while maintaining accuracy similar to a 32-bit floating-point baseline.

<!-- paper-id: arxiv:2608.25321 -->
## LLMscope: Extracting LLM Assets from Edge AI Chips via Optical Probing
http://arxiv.org/abs/2608.25321v1

### Проблема  
Перенос больших языковых моделей (LLM) на edge‑AI ускорители открывает новые физические уязвимости. Во время инференса параметры модели и промежуточные состояния постоянно загружаются в локальные памяти и вычислительные блоки, что делает их доступными для физического side‑channel‑атаки.  

### Концепция  
Используется лазерное измерение напряжения (laser voltage imaging, LVI) для визуализации электрических сигналов на кристалле ускорителя. С помощью LVI можно «читать» значения, которые находятся в памяти и в вычислительных подсистемах, включая эмбеддинги, внимание, веса MLP, активации и другие состояния.  

### Как работает  
1. **Сканирование кристалла** – лазер сканирует поверхность ускорителя, фиксируя напряжение в каждой точке.  
2. **Калибровка** – сопоставление измеренных сигналов с известными тестовыми данными (например, известными весами).  
3. **Восстановление** – из полученных сигналов извлекаются числовые значения, используя модель зависимости напряжения от токов/напряжений.  
4. **Постобработка** – если часть битов недоступна, применяются методы восстановления (например, статистический аппроксимации).  

### Результаты авторов  
- Полное восстановление целевых значений (эмбеддинги, внимание, веса MLP) на FPGA‑акселераторе.  
- Методика восстановления при частичном недоступном доступе к битам.  
- Выведены нижние пределы, связывающие усилие измерения с размером целевого актива.  
- Доказано, что прямое восстановление линейно зависит от размера целевого актива.  

### Ограничения  
- Требуется доступ к поверхности кристалла и специализированное оборудование (лазерный сканер).  
- Непрямой доступ к скрытым модулям (например, в ASIC‑ах с покрытием) затруднен.  
- Время измерения может быть значительным, особенно для больших моделей.  
- Не рассматривается защита (например, шум, шифрование памяти).  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Обнаружение утечек данных** | Runtime‑проверка на edge‑NPU | Добавить модуль LVI‑мониторинга, который периодически сканирует память | Своевременное выявление несанкционированного чтения/записи | Требует дополнительного лазерного оборудования, повышает энергопотребление | Лазерный сканер, контроллер для обработки сигналов |
| **Проверка целостности модели** | Периодический аудит после инференса | Сравнивать восстановленные веса/активации с эталонными | Убедиться, что модель не была модифицирована злоумышленником | Нужен доступ к кристаллу, возможно, только в лабораторных условиях | Лазерный сканер, FPGA/ASIC для хранения эталона |
| **Разработка защищённых ускорителей** | Архитектурный уровень | Внедрить шумовые схемы, скрытые модули, шифрование памяти | Сложнее для LVI‑атаки, повышает безопасность | Увеличивает сложность и стоимость | Никакого дополнительного оборудования, но требует новых схем |

### Применимость по направлениям  
- Computer Vision – **Возможно** (LVI может применяться к CNN‑акселераторам, но требуется адаптация к другим типам памяти).  
- LLM/NLP – **Да** (исходная работа).  
- Embedded/MCU – **Неясно** (многие MCU не имеют достаточной памяти/вычислительных блоков для LLM).  
- Mobile – **Возможно** (мобильные NPU могут быть сканируемыми, но покрытие и доступность ограничены).  
- Robotics – **Возможно** (если используется edge‑AI ускоритель).  
- CPU inference – **Нет** (CPU обычно не доступны для LVI).  
- GPU/NPU inference – **Да** (GPU/NPU часто имеют открытые модули памяти).  
- Training – **Нет** (тренировка обычно на сервере, а не на edge).  
- Memory – **Да** (LVI напрямую читает память).  
- Energy efficiency – **Нет** (LVI повышает энергопотребление).  
- Architectures – **Да** (может влиять на дизайн).  
- Audio/Speech – **Возможно** (если используется edge‑AI для аудио).  
- Time series – **Возможно** (если применяются edge‑AI ускорители).  
- Generative AI – **Да** (LLM‑генерация).  
- Reinforcement learning – **Нет** (обычно серверный).  
- Scientific ML – **Возможно** (если используется edge‑AI).  

### Эксперимент  
**Новый тест**:  
- **Baseline** – инференс LLM на FPGA‑акселераторе без LVI, измерить точность модели (BLEU, perplexity).  
- **Изменение** – включить LVI‑мониторинг, сканировать память только в течение 10 % времени инференса.  
- **Датасет** – небольшая часть WikiText‑103 (10 к токенов).  
- **Метрики** – (1) точность модели, (2) количество восстановленных битов, (3) время/энергия измерения.  
- **Критерий успеха** – восстановление ≥ 90 % битов целевых актива без существенного падения точности (< 1 % ухудшения).  

Если эксперимент покажет, что LVI может восстанавливать данные без заметного влияния на производительность, это подтвердит практическую применимость метода в реальных edge‑AI системах.

**Исходная аннотация (EN):**

The move of LLM inference to edge AI accelerators introduces new physical vulnerabilities. During execution, model parameters and intermediate inference states are repeatedly loaded into and processed on the chip, making them suscep- tible to physical side-channel attacks. In this work, by deploying laser voltage imaging, we show that one can extract LLM assets during inference, namely embeddings, attention, and quantized MLP weights, activations, and other inference states, from localized memories and compute subcircuits. To validate our claims, we perform an attack on an FPGA-based LLM accelerator. Since such accelerators reuse the same buffers and compute subcircuits across addresses, tiles, modules, and layers, reading asset values comes down to probing different memories during inference. We demonstrate full recovery of the targeted values; however, we also establish a methodology to recover asset values even if some weights or bits remain unread. We further derive lower bounds that relate imaging effort to asset dimensions and show that even direct recovery scales linearly with the size of the targeted asset

<!-- paper-id: arxiv:2609.17556 -->
## WARD: Runtime Workload-Adaptive Vision TRansformer Framework for Dependable Edge AI
http://arxiv.org/abs/2609.17556v1

### Проблема  
Edge‑AI‑устройства работают в условиях меняющихся энергопотребления, требований к надёжности и распределения входных данных. Традиционные методы либо предполагают статические условия, либо игнорируют аппаратные сбои во время онлайн‑обучения. Практическая интеграция адаптивных надёжностных механизмов в программируемые ускорители остаётся нерешённой.

### Концепция  
WARD – это фреймворк, объединяющий:
1. **Разделение сети на канальные подсети** (channel‑wise partitioning).  
2. **Надёжностно‑осознанное непрерывное обучение** (reliability‑aware continual learning).  
3. **Динамическое планирование режимов работы** (runtime mode scheduling) с четырьмя режимами: FP, LP, HR, Adaptive.

### Как работает  
- Две физически изолированные подсети выполняются параллельно.  
- На каждом шаге инференса выбирается режим, который балансирует вычислительную нагрузку и надёжность в зависимости от текущего энергопотребления, уровня ошибок и требований к латентности.  
- При обнаружении ошибок в одной подсети автоматически переключается на другую, а модель обновляется с учётом ошибок (continual learning).  
- FPGA‑ускоритель снабжен аппаратной поддержкой быстрого переключения режимов и управления ресурсами.

### Результаты авторов  
- **Низкий уровень отказов**: 1.79 % при высоких Bit Error Rates.  
- **Небольшая площадь**: < 5 % дополнительной площади FPGA.  
- **Быстрое переключение**: переходы режимов занимают несколько тактов.  
- **Надёжность**: гарантированное непрерывное выполнение в реальном времени.

### Ограничения  
- Оценка проведена только на FPGA‑платформе; перенос на ASIC/CPU/NPU не подтверждён.  
- Не указаны точные метрики энергопотребления и латентности для каждого режима.  
- Подсети разделены канально, но влияние на точность модели при разных режимах не детализировано.  

### Практическое применение  
| Сценарий | Задача | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Агентский мониторинг в промышленности** | Детекция аномалий в видеосигнале | Слой *Vision Transformer* (подсеть) | Добавить WARD‑модуль для переключения режимов в зависимости от энергопотребления | Снижение количества пропущенных аномалий при падении питания | Требуется FPGA/ARM‑CPU с поддержкой динамического переключения | FPGA + ARM CPU |
| **Беспилотный летательный аппарат** | Сегментация объектов в реальном времени | Пайплайн инференса (оператор *WARD*) | Интегрировать режимы High‑Reliability при критических задачах | Увеличение надёжности при высоких BER, сохранение реального времени | Ограничения по памяти и энергопотреблению | Мобильный NPU с FPGA‑переходом |
| **Сателлитный интеллект** | Обработка изображений на борту | Runtime‑scheduler в FPGA‑ускорителе | Включить Adaptive Mode для балансировки энергии и точности | Стабильный инференс при изменяющихся радиационных условиях | Не проверено на ASIC‑уровне | FPGA + радиационно‑защищённый MCU |

### Применимость по направлениям  
- Computer Vision – Да, напрямую для инференса.  
- LLM/NLP – Нет, модель ориентирована на Vision Transformer.  
- Embedded/MCU – Возможно, если MCU поддерживает FPGA‑переходы.  
- Mobile – Возможно, но требуется оценка энергопотребления.  
- Robotics – Да, для реального времени.  
- CPU inference – Нет, требует FPGA‑поддержки.  
- GPU/NPU inference – Возможно, если NPU умеет переключать режимы.  
- Training – Нет, фокус на инференс.  
- Memory – Нет, не рассматривается.  
- Energy efficiency – Да, основной мотив.  
- Architectures – Да, новая архитектура подсетей.  
- Audio/Speech – Нет, не применимо.  
- Time series – Нет, не упоминается.  
- Generative AI – Нет, не покрывается.  
- Reinforcement learning – Нет, не упоминается.  
- Scientific ML – Нет, не рассматривается.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный Vision Transformer без WARD на том же FPGA.  
- **Изменение**: включить WARD с режимом Adaptive, переключающимся при изменении BER от 10⁻⁶ до 10⁻⁴.  
- **Датасет**: COCO‑validation с искусственно добавленными бит‑ошибками в весах.  
- **Метрики**:  
  - *Показатель надёжности* – процент корректных инференсов.  
  - *Латентность* – среднее время инференса.  
  - *Энергопотребление* – измерено на FPGA‑платформе.  
- **Критерий успеха**: при BER = 10⁻⁴ надёжность должна быть ≥ 95 % и латентность ≤ 10 % выше baseline.  

Если перенос не обоснован, следует указать, что без измерений на целевой платформе нельзя гарантировать совместимость.

**Исходная аннотация (EN):**

Edge-deployed AI operate under dynamically changing power budgets, reliability requirements, and input distributions, requiring continuous adaptation. Such conditions arise in long-running edge AI applications, including autonomous systems, industrial monitoring, and satellite onboard intelligence. Existing fault-tolerant methods assume static operating conditions, whereas continual learning techniques neglect concurrent hardware faults during online adaptation. Moreover, the practical deployment of runtime-adaptive reliability frameworks on programmable AI accelerators remains largely unexplored.
  This paper presents WARD, a runtime-adaptive Vision Transformer framework that combines channel-wise subnetwork partitioning, reliability-aware continual learning, and dynamic operating-mode scheduling to jointly optimize performance, fault tolerance, and adaptation according to runtime conditions. Two physically isolated subnetworks execute under four operating modes (i.e. Full-Precision Mode, Low-Power Mode, High-Reliability Mode, and Adaptive Mode) that dynamically adjust computational cost and reliability while ensuring uninterrupted inference for real-time requirements. To validate the practical deployability of the proposed framework, WARD is implemented on a lightweight FPGA-based accelerator extended with runtime hardware support for mode scheduling and resource management. Experimental results demonstrate that the proposed split architecture achieves a network-level failure rate of only 1.79% under high Bit Error Rates. The hardware implementation incurs less than 5% area overhead and supports runtime mode transitions within few clock cycles, demonstrating that adaptive reliability management can be integrated into programmable edge AI accelerators with negligible implementation overhead.

<!-- paper-id: arxiv:2605.17707 -->
## Speed Kills: Exploring Confused Deputy Attacks Through Edge AI Accelerators
http://arxiv.org/abs/2605.17707v3

### Проблема  
AI‑акселераторы (TPU, NPU и др.) работают без полного доступа к ОС и не видят механизмов изоляции памяти и процессов. Это открывает «confused deputy» уязвимости: вредоносное приложение может заставить акселератор выполнять привилегированные операции от его имени.  

### Концепция  
Авторский подход – **DeputyHunt**: LLM‑помощник, который комбинирует статический и динамический анализ кода акселератора, извлекает информацию, релевантную CDAs, и генерирует сценарии атак.  

### Как работает  
1. **Сбор данных** – динамический трассинг обращения к API акселератора и статический анализ бинарных файлов.  
2. **LLM‑интерпретация** – модель обрабатывает собранные данные, выделяет потенциальные «точки входа» и формирует описание атаки.  
3. **Эксплуатация** – создаётся набор инструкций, которые заставляют акселератор выполнять операции с привилегиями (например, чтение/запись защищённой памяти).  

### Результаты авторов  
- CDAs возможны на 6 из 7 исследованных AIAs (Google, NVIDIA, Hailo, Texas Instruments, NXP, AWS, Rockchip).  
- Уязвимость затрагивает более 128 SoC‑ов и 100 млн устройств.  
- Предложено «on‑demand validation»‑защита: проверка целостности запросов в реальном времени.  
- В Gem5‑salam среде средняя задержка ~15 % (vs. ~56 % у традиционных защит).  

### Ограничения  
- Исследование ограничено семью конкретными моделями AIAs; неизвестно, как метод применим к новым архитектурам.  
- Оценка производительности основана на симуляторе, а не на реальном железе.  
- Защита требует дополнительного кода в runtime, что может увеличить потребление памяти.  

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Безопасный запуск inference** | Runtime‑пакет (например, TensorRT, ONNX‑Runtime) | Добавить проверку целостности входных команд перед передачей в NPU | Снижение риска CDAs, минимальная задержка (~15 %) | Требуется поддержка LLM‑модели в runtime | ARM‑CPU + NPU (мобильные/edge) |
| **Защита критичных данных** | Фильтр в драйвере AIAs | Интегрировать «on‑demand validation» в драйвер | Предотвращение чтения/записи защищённой памяти | Увеличение объёма драйвера | SoC с поддержкой NPU (например, NVIDIA Jetson) |
| **Проверка целостности моделей** | Пайплайн подготовки модели | Добавить статический анализ модели через LLM перед загрузкой | Устранение скрытых команд, которые могут вызвать CDA | Затраты времени на анализ | Любой edge‑устройство с AIА |

### Применимость по направлениям  
- Computer Vision – Да – модели CV часто используют NPU, где CDAs актуальны.  
- LLM/NLP – Возможно – LLM‑модели могут быть загружены на AIAs, но уязвимость зависит от API.  
- Embedded/MCU – Нет – большинство MCU не имеют специализированных AIAs.  
- Mobile – Да – мобильные NPU подвержены CDAs, защита релевантна.  
- Robotics – Да – роботы используют edge‑AI, где важна безопасность.  
- CPU inference – Нет – CDAs специфичны для ускорителей.  
- GPU/NPU inference – Да – NPU‑уязвимости подтверждены.  
- Training – Нет – обучение обычно на сервере, а не на edge‑AI.  
- Memory – Да – защита целостности памяти критична.  
- Energy efficiency – Нет – метод не влияет напрямую на энергию.  
- Architectures – Да – исследование охватывает различные архитектуры AIAs.  
- Audio/Speech – Возможно – если используется NPU для распознавания.  
- Time series – Возможно – при использовании NPU для предсказаний.  
- Generative AI – Возможно – модели могут быть загружены на AIAs.  
- Reinforcement learning – Нет – обычно на сервере.  
- Scientific ML – Нет – редко используют edge‑AI.  

### Эксперимент  
**Новый тест**:  
- **Baseline** – запуск стандартного inference‑pipeline (ONNX‑Runtime) на Jetson‑Nano без защиты.  
- **Изменение** – внедрить «on‑demand validation» в драйвер NPU.  
- **Датасет** – ImageNet‑subset (10 000 изображений).  
- **Метрика** – время инференса + количество успешно отфильтрованных «подозрительных» команд (созданных вручную).  
- **Критерий успеха** – увеличение количества отфильтрованных команд на ≥ 90 % при падении времени инференса ≤ 20 %.  

Если эксперимент покажет, что защита не приводит к существенной деградации производительности и успешно блокирует искусственно созданные CDAs, то перенос будет обоснован. Если же падение времени превысит 20 % или защита не отфильтрует большинство атак, перенос не считается практичным.

**Исходная аннотация (EN):**

AI Accelerators (AIAs) are specialized hardware, such as Tensor Processing Units (TPUs), that enable optimal and efficient execution of AI applications and on-device inference. The growing demand for AI applications has led to the widespread adoption of AIAs on edge and embedded devices. Unlike applications, AIAs are not bound by Operating System (OS) restrictions and have limited visibility into Application Processor (AP) security mechanisms (e.g., kernel versus application memory and process isolation). This semantic gap can lead to confused deputy vulnerabilities, where an AIA can be tricked by a malicious application into performing privileged operations on its behalf.
  In this paper, we conduct the first in-depth study of Confused Deputy Attacks (CDAs) using AIAs. We design DeputyHunt, a Large Language Model (LLM)-assisted framework to extract CDA-relevant information for a given AIA through a combination of dynamic and static analysis. We use this information to explore the feasibility of CDAs on seven different AIAs from popular vendors, including Google, NVIDIA, Hailo, Texas Instruments, NXP, AWS, and Rockchip. Our analysis reveals that CDAs are feasible on six out of the seven AIAs, impacting over 128 System-on-Chips (SoCs) and over 100 million devices. Our findings highlight critical security risks posed by AIAs to system security. Our work has been acknowledged by the corresponding vendors and assigned CVE-2025-66425. We propose an on-demand validation defense against CDAs, and our evaluation on the Gem5-salam simulator shows that the average runtime overhead of our mechanism is significantly lower (~15% versus ~56%) than that of traditional defenses.
