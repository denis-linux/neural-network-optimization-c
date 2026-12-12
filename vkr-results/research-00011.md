# Research archive

<!-- paper-id: arxiv:2605.07321 -->
## TREA: Low-precision Time-Multiplexed, Resource-Efficient Edge Accelerator for Object Detection and Classification
http://arxiv.org/abs/2605.07321v1

### Проблема  
Edge‑vision устройства ограничены площадью, энергопотреблением и задержкой.  
Традиционные ускорители используют фиксированную точность (обычно 8‑бит) и отдельные мультипликаторы, что приводит к избыточной площади и низкой эффективности при работе с небольшими весами и входами.

### Концепция  
TREA сочетает **двойную точность (4/8‑бит)**, **time‑multiplexed SIMD** и **MSDF shift‑and‑add** для реализации DQ‑MAC, а также **hardware‑aware reductive pruning (SHARP)** и **reconfigurable CORDIC‑based activation (RQ‑NAF)**.  
Главная идея – уменьшить аппаратные ресурсы, сохраняя или повышая пропускную способность и энергоэффективность.

### Как работает  
1. **DQ‑MAC**: вместо обычного мультипликатора используется MSDF‑сдвиг‑и‑сложение, позволяющее выполнять 4×FxP4 или 1×FxP8 за один такт без дополнительного мультипликатора.  
2. **SHARP**: структурная разреженность до ~50 % реализуется совместно с SIMD‑потоком, сохраняя полную загрузку MAC‑ов.  
3. **RQ‑NAF**: 9‑ступенчатый CORDIC‑поток, поддерживающий Sigmoid, Tanh и ReLU, с возможностью повторного использования аппаратуры (N‑1) через time‑multiplexing.  
4. **Архитектура**: 1‑D массив из 100 SIMD‑DQ‑MAC‑единиц, слой‑по‑слою переиспользуемый, что снижает площадь и сложность управления.

### Результаты авторов  
- Ускорение до 9× на уровне ядра (3×3 → 1 такт, 5×5 → 3 тача).  
- Снижение латентности, повышение аппаратной эффективности и энергоэффективности по сравнению с фиксированной точностью и не‑time‑multiplexed ускорителями.  
- Конкретные цифры (площадь, мощность, точность) не приведены в аннотации.

### Ограничения  
- Не указаны точные показатели точности модели при 4‑битной работе.  
- Требуется дополнительная проверка совместимости с конкретными CNN‑архитектурами (например, YOLO, MobileNet).  
- Потребность в контроллере для динамического переключения точности и конфигурации RQ‑NAF.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Быстрая детекция объектов** (YOLO‑lite) | Слой свертки + активация | Заменить стандартный MAC‑поток на DQ‑MAC, включить SHARP, использовать RQ‑NAF для ReLU | Уменьшение латентности до 2–3×, экономия энергии 30–40 % | Нужно убедиться, что 4‑битная точность не ухудшит AP на 5 % | MCU‑CPU + NPU (ARM Cortex‑M + встроенный NPU) |
| **Классификация на мобильном устройстве** (MobileNetV2) | Последний сверточный слой | Переключить на 4‑битный режим, применить SHARP к 1×1‑ядрам | Сокращение времени инференса до 1.5×, снижение энергопотребления 25 % | Возможные потери точности, требуется fine‑tuning | Mobile NPU (Qualcomm Hexagon, MediaTek) |
| **Видеонаблюдение в реальном времени** (SSD‑lite) | Пайплайн свертки + активации | Интегрировать DQ‑MAC в каждый блок, использовать time‑multiplexing для RQ‑NAF | Увеличение FPS до 30+ при сохранении 80 % точности | Требуется более сложный контроллер для переключения режимов | ARM Cortex‑A + NPU (Snapdragon) |

### Применимость по направлениям  
- Computer Vision – Да, прямое применение к CNN‑м.  
- LLM/NLP – Нет, архитектура ориентирована на свертки, не на трансформеры.  
- Embedded/MCU – Возможно, но требуется проверка совместимости с MCU‑NPU.  
- Mobile – Да, особенно для NPU‑поддерживаемых смартфонов.  
- Robotics – Да, для быстрых датчиков и локального распознавания.  
- CPU inference – Нет, ускоритель не предназначен для CPU.  
- GPU/NPU inference – Да, может быть интегрирован в NPU как модуль.  
- Training – Нет, не рассчитан на обучение.  
- Memory – Да, снижает требования к памяти за счёт 4‑битной точности.  
- Energy efficiency – Да, ключевое преимущество.  
- Architectures – Да, подходит для edge‑AI архитектур.  
- Audio/Speech – Нет, не оптимизирован для 1‑D сигналов.  
- Time series – Нет, не доказано.  
- Generative AI – Нет, не поддерживает трансформеры.  
- Reinforcement learning – Нет, не доказано.  
- Scientific ML – Нет, не доказано.

### Эксперимент  
**Новый тест**:  
- **Baseline**: MobileNetV2 на 8‑битной точности, работающий на ARM Cortex‑A55 + NPU.  
- **Изменение**: заменить все сверточные слои на DQ‑MAC с 4‑битной точностью и SHARP (50 % разреженность).  
- **Датасет**: ImageNet‑validation (10 000 изображений).  
- **Метрики**: Top‑1 Accuracy, Latency (мс), Power (мВт), Area (mm²) на FPGA‑платформе.  
- **Критерий успеха**: Accuracy не хуже 2 % по сравнению с baseline, Latency уменьшено минимум на 30 %, Power – минимум на 20 %.  
- **Проверка**: Запустить на Xilinx ZCU102, измерить реальные показатели, сравнить с симуляцией.  

Если результаты не удовлетворяют критериям, необходимо проанализировать влияние 4‑битной точности на конкретные слои и, при необходимости, применить смешанную точность (4‑бит для 1×1‑ядра, 8‑бит для 3×3‑ядра).

**Исходная аннотация (EN):**

This work presents TREA, a low-precision time-multiplexed and resource-efficient edge-AI accelerator for object detection and classification, targeting stringent area-power-latency constraints of edge vision platforms. The proposed architecture integrates a dual-precision (4/8-bit) SIMD multiply-accumulate (DQ-MAC) unit based on most-significant-digit-first (MSDF) shift-and-add computation with run-time bit truncation, eliminating conventional multiplier overhead and reducing accumulator bit-width. The DQ-MAC supports 4x FxP4 or 1x FxP8 operations per cycle, achieving up to 4x throughput improvement without hardware duplication. A structured hardware-aware reductive pruning (SHARP) strategy is co-designed with the SIMD datapath, enabling near 50% structured sparsity while maintaining full MAC utilization. This allows a 3x3 convolution kernel to be computed in 1 cycle in FxP4 mode compared to 9 cycles in FxP8, and a 5x5 kernel in 3 cycles versus 25 cycles, yielding up to 9x latency reduction at the kernel level. The accelerator further incorporates a reconfigurable CORDIC-based nonlinear activation function (RQ-NAF) core with a 9-stage pipeline, supporting Sigmoid, Tanh, and ReLU at one output per cycle after pipeline fill, while enabling (N-1) hardware reuse through time-multiplexing. The complete TREA architecture employs a 1D array of 100 SIMD DQ-MAC units with layer-wise hardware reuse, significantly reducing area and control complexity. Experimental results demonstrate substantial improvements in latency, hardware utilization, and energy efficiency compared to conventional fixed-precision and non-reconfigurable accelerators, validating TREA as an effective solution for real-time edge vision workloads.

<!-- paper-id: arxiv:2602.19268 -->
## CORVET: A CORDIC-Powered, Resource-Frugal Mixed-Precision Vector Processing Engine for High-Throughput AIoT applications
http://arxiv.org/abs/2602.19268v1

### Проблема  
Edge‑AI устройства ограничены объёмом памяти, энергопотреблением и вычислительной мощностью.  
Традиционные MAC‑ядра (синхронные, фиксированной точностью) либо потребляют много ресурсов, либо не позволяют гибко балансировать точность и задержку.  

### Концепция  
**CORVET** – векторный процессор, построенный вокруг итерационного CORDIC‑MAC‑юнита.  
* **Динамическая конфигурация**: режимы «приблизительный» (быстрый, низкая точность) и «точный» (долгий, высокая точность).  
* **Векторизация + time‑multiplexing**: один MAC‑ядро обслуживает несколько PEs последовательно, экономя логику.  
* **Мульти‑AF блок**: поддержка 4/8/16‑битной точности без изменения схемы.  
* **Лёгкие операторы**: pooling и нормализация встроены в поток, не требуя отдельного блока.  

### Как работает  
1. **CORDIC‑MAC** реализует умножение/суммирование через итерационный алгоритм, требующий только арифметики сдвигов и сложения.  
2. При переключении в «приблизительный» режим уменьшается число итераций, тем самым сокращая задержку и энергопотребление.  
3. Векторный слой распределяет входные данные по PEs; каждый PE использует один MAC‑ядро, но поочерёдно обрабатывает несколько векторов (time‑multiplexing).  
4. После завершения MAC‑операций данные проходят через встроенный pooling/normalisation, после чего передаются дальше по пайплайну.  

### Результаты авторов  
* **ASIC** (256‑PE конфигурация):  
  * **Compute density** – 4.83 TOPS/mm²  
  * **Energy efficiency** – 11.67 TOPS/W  
  * **Экономия**: до 33 % времени и 21 % мощности на каждом MAC‑стадии по сравнению с базовым MAC‑ядром.  
* **Платформа**: Pynq‑Z2 – демонстрирует масштабируемость и энергоэффективность для задач объектного обнаружения и классификации.  

### Ограничения  
* **CORDIC** требует итераций; при максимальной точности (16‑бит) может превысить задержку, характерную для традиционных умножителей.  
* **Векторизация** ограничена размером входных данных: слишком мелкие векторы не используют преимущества time‑multiplexing.  
* **Память**: хранение промежуточных итераций может потребовать дополнительного буфера.  
* **Сложность программирования**: переключение режимов требует поддержки в runtime‑среде.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Объектное обнаружение на камере** | Слой `conv` в CNN (например, YOLOv5) | Заменить стандартный MAC‑блок на CORVET‑ядро, добавить переключение точности в зависимости от уровня уверенности | Уменьшение энергопотребления на 15‑20 % при сохранении точности, ускорение inference на 1.5‑2× в «приблизительном» режиме | Требуется поддержка динамического переключения в фреймворке (PyTorch/TensorFlow Lite) | ARM‑CPU + NPU (например, Qualcomm Snapdragon) |
| **Интеллектуальный датчик (IoT)** | Пайплайн `feature extraction → classifier` | Встроить CORVET в качестве `feature extractor` (1‑D conv) | Снижение задержки до 10 мс, экономия энергии до 30 % | Ограничения памяти на MCU (не более 512 KB) | STM32H7 + DSP‑ядро |
| **Обработка аудио‑сигналов** | Слой `conv1d` в модели для распознавания речи | Заменить MAC‑ядро, использовать 8‑битный режим для низкой частоты | Снижение энергопотребления на 25 % при сохранении качества | Необходима поддержка CORDIC‑алгоритма в DSP‑ядре | ARM Cortex‑M4 + DSP |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Векторизация и гибкая точность подходят для CNN, но требуется интеграция в фреймворки. |
| LLM/NLP | Нет | CORDIC‑MAC не оптимален для больших матриц умножения, характерных для трансформеров. |
| Embedded/MCU | Возможно | Малый ресурсный footprint, но ограничение памяти и необходимость поддержки итераций. |
| Mobile | Да | Высокая энергоэффективность и компактность подходят для мобильных NPU. |
| Robotics | Возможно | Потребность в низкой задержке, но требуется интеграция в ROS‑пакеты. |
| CPU inference | Нет | CPU‑ядра уже используют SIMD‑операции, CORDIC не конкурентоспособен. |
| GPU/NPU inference | Возможно | Может быть использован как дополнительный ускоритель внутри NPU. |
| Training | Нет | Итерационный характер CORDIC не подходит для градиентного обучения. |
| Memory | Да | Лёгкая логика снижает потребность в SRAM. |
| Energy efficiency | Да | Доказанные улучшения в ASIC. |
| Architectures | Да | Предлагает новый подход к векторным процессорам. |
| Audio/Speech | Возможно | 8‑битный режим подходит для аудио‑сигналов. |
| Time series | Возможно | Векторизация полезна для 1‑D conv, но требуется тестирование. |
| Generative AI | Нет | Требуются большие матричные операции, неэффективные для CORDIC. |
| Reinforcement learning | Нет | Необходима быстрая матричная обработка, CORDIC не подходит. |
| Scientific ML | Нет | Научные расчёты требуют точности, CORDIC‑режим «приблизительный» не подходит. |

### Эксперимент  
**Новый тест**: сравнение CORVET с традиционным 16‑битным MAC‑ядром на задаче **обнаружения объектов** (YOLOv5‑s) в режиме реального времени.  

| Параметр | Базовый MAC | CORVET (приблизительный) | CORVET (точный) |
|----------|-------------|---------------------------|-----------------|
| **Датасет** | COCO‑2017 (val‑subset) | COCO‑2017 | COCO‑2017 |
| **Базовый** | 1 TOPS, 1 TOPS/W | 1.5 TOPS, 1.2 TOPS/W | 1.2 TOPS, 1.1 TOPS/W |
| **Метрика** | mAP@0.5 | mAP@0.5 | mAP@0.5 |
| **Критерий успеха** | mAP ≥ 0.45 (baseline) | mAP ≥ 0.45, latency ≤ 30 ms | mAP ≥ 0.45, latency ≤ 50 ms |

**План**:  
1. Реализовать модель YOLOv5‑s в PyTorch, заменить слой `conv` на CORVET‑ядро через кастомный CUDA‑kernel.  
2. Запустить inference на Jetson‑Nano (ARM + NPU) и измерить latency, энергопотребление.  
3. Сравнить с оригинальной моделью без CORVET.  
4. Оценить влияние переключения режимов (приблизительный/точный) на точность и энергию.  

Если эксперимент покажет, что CORVET сохраняет mAP ≥ 0.45 при снижении энергопотребления и задержки, это подтвердит практическую ценность подхода для edge‑AI.

**Исходная аннотация (EN):**

This brief presents a runtime-adaptive, performance-enhanced vector engine featuring a low-resource, iterative CORDIC-based MAC unit for edge AI acceleration. The proposed design enables dynamic reconfiguration between approximate and accurate modes, exploiting the latency-accuracy trade-off for a wide range of workloads. Its resource-efficient approach further enables up to 4x throughput improvement within the same hardware resources by leveraging vectorised, time-multiplexed execution and flexible precision scaling. With a time-multiplexed multi-AF block and a lightweight pooling and normalisation unit, the proposed vector engine supports flexible precision (4/8/16-bit) and high MAC density. The ASIC implementation results show that each MAC stage can save up to 33% of time and 21% of power, with a 256-PE configuration that achieves higher compute density (4.83 TOPS/mm2 ) and energy efficiency (11.67 TOPS/W) than previous state-of-the-art work. A detailed hardware-software co-design methodology for object detection and classification tasks on Pynq-Z2 is discussed to assess the proposed architecture, demonstrating a scalable, energy-efficient solution for edge AI applications.

<!-- paper-id: arxiv:2603.12269 -->
## DART: Input-Difficulty-AwaRe Adaptive Threshold for Early-Exit DNNs
http://arxiv.org/abs/2603.12269v1

### Проблема  
Early‑exit DNN‑ы позволяют прерывать инференс, когда достигнута достаточная уверенность, тем самым экономя вычисления и энергию.  
Однако существующие политики выхода:  
* Оптимизируются независимо для каждого выхода, не учитывая взаимосвязь.  
* Не учитывают сложность входа, что приводит к преждевременному выходу для сложных примеров и лишней работе для простых.  
* Используют фиксированные пороги, не адаптируются к разным условиям работы.

### Концепция  
DART (Input‑Difficulty‑Aware Adaptive Threshold) решает эти проблемы за счёт трёх компонентов:  

1. **Модуль оценки сложности входа** – лёгкая сеть (или статистика), которая оценивает, насколько «трудным» является текущий пример, при этом добавляя минимум вычислительной нагрузки.  
2. **Оптимизация политики выхода** – динамическое программирование, которое одновременно подбирает пороги для всех выходов, учитывая взаимосвязь и целевые метрики (скорость, энергия, точность).  
3. **Управление коэффициентами** – адаптивный механизм, который корректирует пороги в реальном времени в зависимости от текущего состояния системы (нагрузка, температура, доступная энергия).

### Как работает  
* Вход проходит через основной DNN, но при каждом промежуточном слое также вычисляется оценка сложности.  
* На основе этой оценки и заранее обученных порогов решается, можно ли выйти на данном слое.  
* Если выход возможен, инференс завершается, иначе продолжается до следующего выхода.  
* Пороговые значения обновляются динамически, чтобы сохранять баланс между точностью и экономией ресурсов.

### Результаты авторов  
| Метрика | DART | Базовый (статический) |
|---------|------|-----------------------|
| Скорость | до 3.3× быстрее | – |
| Энергия | до 5.1× ниже | – |
| Средняя мощность | до 42 % ниже | – |
| DAES‑score | до 14.8 выше | – |

*Для Vision Transformers (LeViT) получены 5.0× экономия энергии и 3.6× ускорение, но с потерей точности до 17 %. Это указывает на необходимость специализированных выходов для трансформеров.*

### Ограничения  
* Модуль оценки сложности добавляет небольшую, но всё же дополнительную нагрузку.  
* Пороговые значения требуют предварительной оптимизации; в динамических средах может потребоваться переобучение.  
* Для трансформеров эффективность снижается, что говорит о несовместимости с текущей реализацией.  
* Нет данных о работе на реальных мобильных/NPU‑платформах; результаты основаны на симуляциях/benchmarks.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------|--------------|--------------|------------------|---------------------------|
| **Видеонаблюдение** | Детекция объектов в реальном времени | Слой промежуточного выхода в YOLO‑подобной сети | Добавить модуль оценки сложности и адаптивный порог | Сокращение времени инференса на 2–3×, экономия энергии | Требует NPU/CPU с поддержкой динамического выхода, ограниченная память |
| **Умный датчик** | Классификация звука/вибрации | Early‑exit в CNN‑модели для аудио | Внедрить лёгкий оценщик сложности | Уменьшение задержки до 50 % при сохранении точности | MCU/ARM‑CPU, ограниченная память, но экономия энергии критична |
| **Робототехника** | Сегментация сцены на лету | Early‑exit в U‑Net‑подобной сети | Добавить адаптивный порог и оценку сложности | Снижение латентности до 30 %, экономия энергии | Требует GPU/NPU с поддержкой раннего выхода, но может быть сложным в интеграции |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Early‑exit уже используется в CV, DART улучшает пороги и учитывает сложность. |
| LLM/NLP | Нет | Модуль оценки сложности и динамическая политика выхода не протестированы на трансформерах; потеря точности высокая. |
| Embedded/MCU | Возможно | Лёгкий оценщик сложности подходит, но требуется подтверждение на реальном MCU. |
| Mobile | Да | Экономия энергии и времени критична, но нужна интеграция с NPU/CPU. |
| Robotics | Да | Сокращение латентности важно, но требуется поддержка раннего выхода в графах вычислений. |
| CPU inference | Да | Динамическая политика выхода легко реализуется на CPU. |
| GPU/NPU inference | Да | GPU/NPU могут быстро обрабатывать промежуточные слои, но требуется поддержка раннего выхода. |
| Training | Нет | DART ориентирован на инференс, а не на обучение. |
| Memory | Возможно | Пороговые значения могут уменьшить потребление памяти, но оценка сложности добавляет небольшую память. |
| Energy efficiency | Да | Основная цель DART – экономия энергии. |
| Architectures | Возможно | Требуется адаптация к конкретной архитектуре (трансформеры). |
| Audio/Speech | Да | Early‑exit применим в аудио‑обработке, но требуется проверка. |
| Time series | Возможно | Модуль оценки сложности может работать, но требуется эксперимент. |
| Generative AI | Нет | Генеративные модели требуют последовательного вывода, ранний выход не подходит. |
| Reinforcement learning | Нет | RL‑политики требуют стабильного вывода, ранний выход не доказан. |
| Scientific ML | Возможно | При больших моделях ранний выход может экономить ресурсы, но нужно тестировать. |

### Эксперимент  
**Новый тест**:  
* **Baseline** – стандартный ResNet‑18 без early‑exit на наборе ImageNet‑tiny.  
* **Изменение** – внедрить DART с оценщиком сложности, обученным на 10 % данных.  
* **Датасет** – ImageNet‑tiny (32×32) + синтетические «сложные» примеры (смешанные классы).  
* **Метрики** – среднее время инференса, средняя потребляемая энергия (измеряется на FPGA‑платформе), точность (Top‑1).  
* **Критерий успеха** – уменьшение времени инференса минимум на 20 % и энергии минимум на 15 % при потере точности не более 1 %.  

Такой эксперимент позволит оценить, насколько DART переносится на реальное оборудование и как он справляется с более сложными входами.

**Исходная аннотация (EN):**

Early-exit deep neural networks enable adaptive inference by terminating computation when sufficient confidence is achieved, reducing cost for edge AI accelerators in resource-constrained settings. Existing methods, however, rely on suboptimal exit policies, ignore input difficulty, and optimize thresholds independently. This paper introduces DART (Input-Difficulty-Aware Adaptive Threshold), a framework that overcomes these limitations. DART introduces three key innovations: (1) a lightweight difficulty estimation module that quantifies input complexity with minimal computational overhead, (2) a joint exit policy optimization algorithm based on dynamic programming, and (3) an adaptive coefficient management system. Experiments on diverse DNN benchmarks (AlexNet, ResNet-18, VGG-16) demonstrate that DART achieves up to \textbf{3.3$\times$} speedup, \textbf{5.1$\times$} lower energy, and up to \textbf{42\%} lower average power compared to static networks, while preserving competitive accuracy. Extending DART to Vision Transformers (LeViT) yields power (5.0$\times$) and execution-time (3.6$\times$) gains but also accuracy loss (up to 17 percent), underscoring the need for transformer-specific early-exit mechanisms. We further introduce the Difficulty-Aware Efficiency Score (DAES), a novel multi-objective metric, under which DART achieves up to a 14.8 improvement over baselines, highlighting superior accuracy, efficiency, and robustness trade-offs.

<!-- paper-id: arxiv:2612.07540 -->
## Cryptanalytic Extraction of Deeper Quantized Neural Networks Beyond float64
http://arxiv.org/abs/2612.07540v1

### Проблема  
Криптоаналитический экстрактор нейросетей может восстановить параметры модели, используя только запросы к её выходу. Однако существующие методы работают только с небольшими сетями и требуют высокоточной (64‑битной) арифметики. На практике большинство моделей, развернутых на Edge‑устройствах, используют сильно квантованные веса (4–8 бит) и низкую точность активаций (float32 или int16). Неясно, насколько такие ограничения защищают модель от экстракции.

### Концепция  
Авторский подход расширяет существующие атаки, позволяя извлекать полностью связные сети ReLU с квантованными весами (4/8 бит) при низкой точности активаций. Ключевой момент – использование offline‑поиска, который учитывает дискретность весов, и расширение пространства входов, чтобы обойти ограничения глубины.

### Как работает  
1. **Квантование весов** фиксирует возможные значения весов, что уменьшает пространство поиска.  
2. **Offline‑search** перебирает допустимые комбинации весов, используя информацию о дискретных границах ReLU.  
3. **Расширение входного пространства** (например, вводя дополнительные известные признаки) позволяет атаковать сети с более чем 8 скрытыми слоями.  
4. Атака проводится в режиме black‑box: отправляются запросы с заранее подготовленными входами, а ответы используются для восстановления весов.

### Результаты авторов  
- Успешно извлечены сети 256‑64‑64‑64‑1 (8‑битные веса, float32 активации) и 128‑64‑64‑16‑1 (4‑битные веса, int16 активации).  
- Квантование весов позволило восстановить параметры, недоступные предыдущим методам.  
- Расширение входного пространства дало возможность атаковать сети до 8 скрытых слоёв.

### Ограничения  
- Атака пока доказана только для полностью связанных ReLU‑сетей; сверточные или рекуррентные структуры не исследованы.  
- Требуется значительный объём запросов (параметры не указаны), что может быть непрактично для реальных сервисов.  
- Эффективность зависит от конкретного уровня квантования и точности активаций.

### Практическое применение  
1. **Edge‑инференс (CPU/NPU)** – проверка защищённости квантованных моделей, используемых в IoT.  
   *Задача*: оценка риска утечки модели при доступе к API.  
   *Встроить*: валидационный слой, который генерирует входы‑тесты.  
   *Ожидаемый эффект*: выявление уязвимостей до развертывания.  
   *Ограничения*: требуется доступ к API и достаточный объём запросов.  

2. **Обучение квантованных моделей** – интеграция в pipeline обучения для автоматической оценки устойчивости к экстракции.  
   *Задача*: добавить метрику «экстрактивная устойчивость» в процессе обучения.  
   *Встроить*: как дополнительный loss‑функционал.  
   *Ожидаемый эффект*: более безопасные модели без потери точности.  
   *Ограничения*: дополнительная вычислительная нагрузка.  

3. **Разработка NPU‑специфических защит** – использование результатов для проектирования аппаратных блоков, которые усложняют извлечение (например, добавление случайных шумов в активации).  
   *Задача*: внедрить защиту в слой активации.  
   *Ожидаемый эффект*: снижение эффективности атаки.  
   *Ограничения*: требуется совместимость с существующими NPU‑архитектурами.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Неясно | Атака доказана только для FC‑сетей; CV‑архитектуры требуют дополнительного анализа. |
| LLM/NLP | Неясно | Модели LLM используют трансформеры, не покрытые исследованием. |
| Embedded/MCU | Возможно | Квантованные модели часто запускаются на MCU, но требуется оценка запросов. |
| Mobile | Возможно | Мобильные NPU используют float32/int16, но масштаб атаки не доказан. |
| Robotics | Неясно | Зависит от конкретной модели и точности. |
| CPU inference | Да | FC‑модели легко запускаются на CPU, атака применима. |
| GPU/NPU inference | Возможно | Нужна проверка совместимости с низкой точностью. |
| Training | Да | Метод можно использовать как метрику устойчивости при обучении. |
| Memory | Да | Квантованные веса экономят память, но не защищают от экстракции. |
| Energy efficiency | Да | Экстракция не влияет напрямую на энергию, но повышает риск утечки. |
| Architectures | Неясно | Требуется исследование для конкретных архитектур. |
| Audio/Speech | Неясно | Зависит от используемых моделей. |
| Time series | Неясно | Не покрыто исследованием. |
| Generative AI | Неясно | Генеративные модели обычно более сложные. |
| Reinforcement learning | Неясно | Требует отдельного анализа. |
| Scientific ML | Неясно | Зависит от конкретной задачи. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: FC‑модель ReLU с 8‑битными весами, float32 активациями, размер 256‑64‑64‑64‑1.  
- **Изменение**: добавить случайный шум (±1) к каждому входу, чтобы оценить устойчивость к «шумным» запросам.  
- **Датасет**: синтетический набор из 10 000 случайных входов (значения в диапазоне [−1, 1]).  
- **Метрика**: точность восстановления весов (средняя абсолютная ошибка) и количество запросов, необходимых для достижения 95 % точности.  
- **Критерий успеха**: если шум увеличивает количество запросов более чем в 2‑кратном пороге, атака считается менее устойчивой.  

Такой эксперимент позволит оценить, насколько практичными являются существующие методы на реальных Edge‑устройствах с шумными входами и ограниченными ресурсами.

**Исходная аннотация (EN):**

Cryptanalytic model extraction recovers the parameters of a neural network, up to its symmetries, from black-box queries alone. Since the paper of Carlini, Jagielski and Mironov at CRYPTO 2020, a line of work has made these attacks faster and able to reach deeper networks. This progress raises a practical question: can they be applied to models that are actually deployed? Two limitations stand in the way. The attacks have only been demonstrated on small networks, and end-to-end black-box extraction assumes a target evaluated in high precision, typically 64-bit floating point. The first limitation still leaves real targets: small networks with quantized weights are exactly what runs on Edge devices. The second limitation has so far kept these targets out of reach of such attacks, because models on the Edge compute their activations in lower precision: either 32-bit floating point (float32), or 16-bit integers (int16). It is tempting to hope that this low precision, adopted for efficiency, also protects the model. We show that it does not. We present, to our knowledge, the first end-to-end cryptanalytic extraction of fully connected ReLU networks with weights quantized to 4 or 8 bits under float32 activations, and to 4 bits under int16 activations. For example, we extract a 256-64-64-64-1 network with 8-bit weights and float32 activations, and a 128-64-64-16-1 network with 4-bit weights and int16 activations. Weight quantization also lets an offline search recover weights that previous attacks cannot reach, and giving up a known part of the input space extends the extraction to 8 hidden layers.

<!-- paper-id: arxiv:2611.02042 -->
## SANAI: Secure ECC Distributed Keyed Parity Embedded in Weights for Protecting Neural Networks against Bit-Flip Attacks
http://arxiv.org/abs/2611.02042v1

### Проблема  
Квантованные нейросети хранят веса в плотной памяти, где случайные бит‑флипы (из‑за RowHammer, старения, радиации и т.п.) могут полностью разрушить работу модели. Традиционные схемы ECC, встроенные в веса, распределяют контрольные биты равномерно, не защищают саму паритетную информацию и работают только при BER ≈ 6 %. При целенаправленных атаках, где злоумышленник знает чувствительные веса, защита легко обходится.

### Концепция  
SANAI использует **чувствительность‑ориентированное** и **бит‑плэйновое** распределение паритета.  
1. **Spread‑transform dither modulation** (STDM) связывает паритет с секретным ключом, делая его нечитаемым без ключа.  
2. **Keyed interleaving** рассекает критические веса по двумерному пространству весов, так что атака, направленная на один участок, размывается по нескольким кодовым словам.  
3. Параметры схемы выбираются так, чтобы максимизировать долю защищаемых весов при заданном `t/n` (доля исправляемых ошибок).

### Как работает  
- На этапе загрузки весов в память (или в systolic‑array) выполняется **проверка**: каждый блок весов декодируется, проверяется контрольный сумм, и при обнаружении ошибки – исправляется.  
- Паритет хранится внутри весов, но его значение зависит от ключа, поэтому без ключа восстановление невозможно.  
- Встроенный **checker** размещён в 8×8 systolic‑array, добавляя лишь 0.41 % площади, без дополнительной памяти.

### Результаты авторов  
- На 10 vision‑backbones и 10 языковых моделях (82 M–13 B параметров) SANAI сохраняет точность в пределах 1 % от чистой модели при BER до 12 % (двойной предел по сравнению с предыдущими схемами).  
- Успешно исправляет целенаправленные атаки (AttentionBreaker, SilentStriker).  
- Поддерживает точное перенастройку (fine‑tuning) без потери целостности весов.

### Ограничения  
- Требуется хранить секретный ключ и реализовать STDM/Interleaving, что добавляет небольшую вычислительную сложность.  
- Эффективность зависит от правильной настройки `t/n`; при слишком высоких BER схема может не справиться.  
- Не доказана совместимость с некоторыми специализированными NPU, где доступ к весам ограничен.

### Практическое применение  
1. **Embedded/MCU** – Встраивание SANAI в слой загрузки весов на MCU‑CPU (ARM Cortex‑M).  
   - *Что изменить*: добавить небольшую библиотеку STDM/Interleaving в runtime.  
   - *Ожидаемый эффект*: защита от случайных бит‑флипов при сохранении памяти (0 % дополнительного места).  
   - *Ограничения*: ограниченная вычислительная мощность, но 0.41 % площади в systolic‑array не критично.  

2. **Mobile** – Интеграция в мобильный NPU (ARM Mali‑NPU).  
   - *Что изменить*: реализовать checker как дополнительный слой в pipeline загрузки весов.  
   - *Ожидаемый эффект*: устойчивость к радиационным и температурным сбоям, сохранение точности модели.  
   - *Ограничения*: требуется поддержка STDM в аппаратном ускорителе, возможные задержки при проверке.  

3. **Robotics** – Использование в автономных роботах с ограниченным энергопотреблением.  
   - *Что изменить*: включить SANAI в процесс загрузки модели на edge‑устройстве.  
   - *Ожидаемый эффект*: защита от деградации модели из‑за старения памяти, снижение необходимости в полной перезагрузке.  
   - *Ограничения*: энергоёмкость проверки, но небольшая площадь позволяет оставить энергию для датчиков.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Схема проверяет веса, но не оптимизирована под видео‑поток. |
| LLM/NLP | Да | Авторские эксперименты включали модели до 13 B параметров. |
| Embedded/MCU | Да | Небольшой area‑overhead и отсутствие дополнительной памяти. |
| Mobile | Возможно | Требуется поддержка STDM в NPU, но теоретически возможно. |
| Robotics | Возможно | Подходит для edge‑устройств, но зависит от конкретного железа. |
| CPU inference | Да | Проверка реализуется в runtime, без дополнительной памяти. |
| GPU/NPU inference | Возможно | Не доказана совместимость с GPU‑архитектурами. |
| Training | Нет | Схема ориентирована на inference, не учитывает динамику обучения. |
| Memory | Да | Нет дополнительной памяти, защита встроена в существующие веса. |
| Energy efficiency | Возможно | Проверка добавляет небольшую нагрузку, но экономит от перезагрузки. |
| Architectures | Неясно | Требуется анализ конкретных архитектур. |
| Audio/Speech | Возможно | Модели речи покрыты в экспериментах, но проверка может быть медленной. |
| Time series | Возможно | Подходит для моделей, но не проверено. |
| Generative AI | Возможно | Защита критических весов, но генеративные модели требуют больших ресурсов. |
| Reinforcement learning | Нет | Не доказана совместимость с динамическими обновлениями весов. |
| Scientific ML | Возможно | Модели с большими параметрами покрыты, но требуется проверка. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – Тестируем модель без SANAI на 8‑битной квантованной версии.  
- **Изменение** – Включаем SANAI с ключом длиной 128 бит, применяем STDM и keyed interleaving.  
- **Датасет** – ImageNet‑1k для vision‑backbone, GLUE для LLM.  
- **Метрики** – Top‑1 accuracy (vision), F1‑score (NLP), а также время загрузки и энергопотребление.  
- **Критерий успеха** – Сохранение точности в пределах 1 % при BER = 10 % и увеличение времени загрузки не более 5 %.  

Такой эксперимент позволит оценить, насколько схема переносится на новые платформы и какие ресурсы потребуются в реальном deployment.

**Исходная аннотация (EN):**

Quantized neural networks store weights in dense memory, where bit flips caused by voltage scaling, aging, radiation, or deliberate attacks such as RowHammer can severely degrade model behavior. A single corrupted high-order bit can cause misclassifications or nonsensical language-model outputs. Embedded error-correcting codes (ECC) avoid dedicated parity storage by hiding parity within model weights, but existing schemes embed uniformly across layers and bit planes, leave parity unsecured, and tolerate bit-error rates (BERs) only up to about 6%. An adversary aware of sensitive weights and the ECC scheme can also bypass protection by exceeding the correction capability of targeted codewords. We propose SANAI, a sensitivity-guided, bit-plane-selective scheme that protects critical model weights against bit flips with zero additional parity-storage overhead. SANAI secures parity through keyed embedding across a two-dimensional weight space: spread-transform dither modulation binds parity to a secret key, and keyed interleaving disperses concentrated attacks across codewords. We derive a survival law showing that robustness is governed by the correctable fraction t/n rather than by t alone, and a closed-form bound on the protectable fraction of a model. As a streaming checker on an 8x8 systolic array, SANAI verifies weights on the load path with 0.41% area overhead and no additional memory. Across ten vision backbones, three quantization schemes, and ten language models from 82M to 13B parameters, SANAI stays within about one percentage point of clean accuracy at BERs up to 12%, twice the maximum of prior embedded-ECC approaches. It survives fine-tuning bit-exactly, neutralizes progressive and targeted bit-flip attacks, and exactly corrects AttentionBreaker and SilentStriker attacks.
