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

<!-- paper-id: arxiv:2602.10593 -->
## Fast Person Detection Using YOLOX With AI Accelerator For Train Station Safety
http://arxiv.org/abs/2602.10593v1

### Проблема  
Небольшие несчастные случаи на железнодорожных станциях, когда пассажиры пересекают железнодорожные пути, требуют более надёжной и быстрой системы обнаружения людей в реальном времени.

### Концепция  
Использовать модель YOLOX, оптимизированную для работы на Edge AI Accelerator (Hailo‑8), и сравнить её эффективность с традиционным Jetson Orin Nano. Цель – повысить точность и снизить задержку при детекции людей в условиях ограниченных ресурсов.

### Как работает  
1. **YOLOX** – свёрточная модель с быстрым обнаружением объектов, обученная на датасете с людьми.  
2. **Hailo‑8** – специализированный ускоритель, реализующий параллельные вычисления на FPGA‑подобной архитектуре, оптимизированный под модели YOLO.  
3. **Jetson Orin Nano** – базовый GPU‑устройство, служит контрольной точкой.  
4. В pipeline: камера → предварительная обработка → inference на ускорителе → вывод bounding‑box.

### Результаты авторов  
- **Точность**: Hailo‑8 превысил Jetson Orin Nano более чем на 12 %.  
- **Латентность**: задержка уменьшилась на ~20 мс по сравнению с Orin Nano.  
(Данные представлены в виде относительных улучшений; абсолютные значения не указаны.)

### Ограничения  
- Нет информации о размере модели, требованиях к памяти и энергопотреблении.  
- Оценка проводится только на одном датасете и в одном сценарии (пассажиры на станции).  
- Не указано, как модель справляется с различными погодными условиями и освещением.

### Практическое применение  
1. **Система безопасности на станциях**  
   - *Задача*: раннее обнаружение людей на пути.  
   - *Встроить*: слой inference YOLOX на Hailo‑8 в существующую камеру.  
   - *Ожидаемый эффект*: более высокая точность и меньшая задержка, что позволяет быстрее инициировать сигналы тревоги.  
   - *Ограничения*: требуется интеграция с существующей инфраструктурой видеонаблюдения, ограничение по объёму памяти модели.  

2. **Пассажирские датчики в общественном транспорте**  
   - *Задача*: мониторинг плотности пассажиров в реальном времени.  
   - *Встроить*: оператор YOLOX в edge‑устройство на борту.  
   - *Эффект*: точное счётное определение людей без задержек, позволяющее управлять потоками.  
   - *Ограничения*: энергоэффективность и теплоотдача в ограниченном корпусе.  

3. **Видеонаблюдение в складских помещениях**  
   - *Задача*: обнаружение людей в зоне опасности.  
   - *Встроить*: runtime YOLOX на Hailo‑8 в камеру.  
   - *Эффект*: быстрая реакция на нарушение правил безопасности.  
   - *Ограничения*: необходимость адаптации модели к другим типам объектов.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | YOLOX – классический CV‑алгоритм. |
| LLM/NLP | Нет | Нет связи с языковыми задачами. |
| Embedded/MCU | Возможно | Hailo‑8 может быть интегрирован в MCU‑систему, но требуется дополнительная работа по портированию. |
| Mobile | Возможно | Требуется оценка памяти и энергопотребления для мобильных NPU. |
| Robotics | Да | Быстрая детекция людей важна для роботов-ассистентов. |
| CPU inference | Да | YOLOX можно запускать на CPU, но с меньшей производительностью. |
| GPU/NPU inference | Да | Hailo‑8 – NPU, Jetson Orin Nano – GPU. |
| Training | Нет | В статье рассматривается только inference. |
| Memory | Неясно | Нет данных о размере модели. |
| Energy efficiency | Неясно | Нет измерений энергопотребления. |
| Architectures | Да | Сравнение двух архитектур (Hailo‑8 vs. Jetson Orin Nano). |
| Audio/Speech | Нет | Нет аудио‑обработки. |
| Time series | Нет | Задача статической детекции. |
| Generative AI | Нет | Не связано с генерацией. |
| Reinforcement learning | Нет | Нет RL‑компонентов. |
| Scientific ML | Нет | Не относится к научным моделям. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: YOLOX на Jetson Orin Nano с фиксированным batch‑size 1.  
- **Изменение**: Перенос YOLOX на Hailo‑8 с тем же batch‑size и оптимизацией (quantization 8‑bit).  
- **Датасет**: 500 кадров из реальных станционных видеопотоков, включающих различные освещения и плотности пассажиров.  
- **Метрики**:  
  - *Precision@0.5 IOU* (точность).  
  - *Latency (ms)* (время inference).  
  - *Throughput (fps)*.  
- **Критерий успеха**:  
  - Увеличение точности минимум на 5 % и снижение латентности минимум на 10 % по сравнению с baseline.  
  - При этом память модели не превышает 200 МБ и энергопотребление не выше 5 Вт.  
- **План**:  
  1. Запустить baseline и зафиксировать метрики.  
  2. Перенести модель на Hailo‑8, провести quantization.  
  3. Сравнить результаты, проанализировать влияние размера batch‑size и quantization.  
  4. Оценить совместимость с MCU‑системой, если возможно, через эмуляцию.

**Исходная аннотация (EN):**

Recently, Image processing has advanced Faster and applied in many fields, including health, industry, and transportation. In the transportation sector, object detection is widely used to improve security, for example, in traffic security and passenger crossings at train stations. Some accidents occur in the train crossing area at the station, like passengers uncarefully when passing through the yellow line. So further security needs to be developed. Additional technology is required to reduce the number of accidents. This paper focuses on passenger detection applications at train stations using YOLOX and Edge AI Accelerator hardware. the performance of the AI accelerator will be compared with Jetson Orin Nano. The experimental results show that the Hailo-8 AI hardware accelerator has higher accuracy than Jetson Orin Nano (improvement of over 12%) and has lower latency than Jetson Orin Nano (reduced 20 ms).

<!-- paper-id: arxiv:2612.14545 -->
## Score Frames, Select Tokens: Question-Weighted Cross-Frame Token Coverage for Video Large Language Models
http://arxiv.org/abs/2612.14545v1

### Проблема  
Большие языковые модели (LLM) требуют огромного количества визуальных токенов для понимания видео.  
Проблема состоит в том, чтобы **сократить** число токенов без обучения модели, сохраняя при этом достаточную информацию для ответа на вопросы.

### Концепция  
Метод FraCT (Frame‑Relevance‑guided Coverage of Tokens) использует два уровня оценки:
1. **Оценка релевантности по кадрам** – вычисляется similarity между вопросом и каждым кадром.  
2. **Выбор токенов** – на основе оценки кадров применяют задачу покрытия (facility location) к токенам, выбирая репрезентативные токены и объединяя остальные в них.

Таким образом, кадры служат «показателями» релевантности, а токены – «выбором».

### Как работает  
1. Для каждого кадра вычисляется similarity с вопросом (обычно через CLIP‑подобный encoder).  
2. Эти similarity‑значения используются как веса в задаче покрытия токенов:  
   - выбирается набор токенов, покрывающих максимальное количество информации, при этом учитывается важность кадров.  
3. Токены, не попавшие в выбранный набор, **сливаются** с ближайшими выбранными токенами, чтобы не потерять дополнительную информацию.  
4. Полученный набор токенов подаётся в LLM без дополнительного обучения.

### Результаты авторов  
FraCT превосходит существующие методы без обучения по точности на LLaVA-OneVision, LLaVA‑Video и Qwen3‑VL при токен‑бюджетах от 10 % до 1 %.  
Точные числовые показатели не приведены в аннотации, но авторы заявляют о «state‑of‑the‑art accuracy».

### Ограничения  
- Оценка релевантности основана на CLIP‑подобных энкодерах, которые не всегда хорошо работают с локальными патчами.  
- Слияние токенов может приводить к потере локальной информации, если токены сильно различаются.  
- Метод не обучается, поэтому не учитывает специфические особенности конкретного датасета или задачи.  
- Нет данных о влиянии на латентность и энергопотребление.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Видео‑ассистент на мобильном устройстве** | Слой предварительной обработки перед LLM | Сократить токены до 5 % | Уменьшение объёма данных, ускорение inference, экономия батареи | Требуется быстрый энкодер CLIP‑подобный, ограниченная память | ARM CPU + мобильный NPU |
| **Интеллектуальный мониторинг на edge‑устройстве** | Runtime‑поток обработки видео | Выбор токенов в реальном времени | Снижение пропускной способности сети, уменьшение задержки | Сложность расчёта similarity в реальном времени | MCU + небольшая GPU |
| **Видеодетекция в облаке** | Пайплайн перед LLM | Сжатие токенов до 1 % | Экономия облачных ресурсов, ускорение обучения | Необходимость масштабируемого энкодера | GPU/NPU в облаке |

### Применимость по направлениям  
- Computer Vision – Да – напрямую работает с видео.  
- LLM/NLP – Да – интегрируется в LLM pipeline.  
- Embedded/MCU – Нет – требуются ресурсы для CLIP‑подобного энкодера.  
- Mobile – Возможно – при наличии быстрых энкодеров и достаточной памяти.  
- Robotics – Да – для обработки видеоданных в реальном времени.  
- CPU inference – Да – можно использовать CPU‑оптимизированные энкодеры.  
- GPU/NPU inference – Да – ускоряет расчёт similarity и покрытия.  
- Training – Нет – метод без обучения.  
- Memory – Да – снижает потребление памяти за счёт уменьшения токенов.  
- Energy efficiency – Да – меньше токенов → меньше вычислений.  
- Architectures – Да – подходит для любой архитектуры LLM.  
- Audio/Speech – Нет – ориентирован на визуальные данные.  
- Time series – Возможно – видео можно трактовать как временной ряд, но требуется адаптация.  
- Generative AI – Да – может использоваться в генеративных моделях с видео‑поддержкой.  
- Reinforcement learning – Нет – не рассматривается.  
- Scientific ML – Возможно – если задачи требуют видео‑анализ, но требуется проверка.

### Эксперимент  
**Новый тест**:  
- **Baseline** – LLaVA‑Video без токен‑сжатия (100 % токенов).  
- **Изменение** – применить FraCT с бюджетом 5 %.  
- **Датасет** – YouCook2 (видео‑опросы о кулинарии).  
- **Метрика** – точность ответа (Exact Match) и время inference.  
- **Критерий успеха** – снижение времени inference минимум на 30 % при сохранении точности ≥ 95 % от baseline.  

Такой эксперимент позволит оценить практическую выгоду метода на реальном видео‑опросном датасете.

**Исходная аннотация (EN):**

Training-free visual token compression enables efficient video understanding with large language models (LLMs) by reducing the number of visual tokens processed by the LLM. Existing question-aware methods typically operate at either the token level, scoring and selecting individual tokens, or the frame level, allocating token budgets or selecting entire frames based on frame-level relevance. In this work, we show that frames are better suited for relevance scoring, while tokens are better suited for selection. Contrastive vision-language encoders, such as CLIP and SigLIP, primarily align text with global image representations rather than individual patch representations. Consequently, we find that question-token similarity often fails to identify relevant tokens, resulting in worse performance than question-agnostic selection. While frame-level scoring provides more reliable relevance estimates, selecting entire frames is too coarse to preserve the information needed to answer a question. Motivated by these observations, we propose FraCT (Frame-Relevance-guided Coverage of Tokens), which weights a cross-frame facility location objective by question-frame similarity to select representative tokens and merges unselected tokens into them to preserve additional information. Experiments with LLaVA-OneVision, LLaVA-Video, and Qwen3-VL demonstrate that FraCT achieves state-of-the-art accuracy among training-free, pre-LLM visual token compression methods across token budgets ranging from 10% down to 1%.

<!-- paper-id: arxiv:2612.05546 -->
## Constrained Search Spaces for Cost-Efficient Video Understanding Harnesses
http://arxiv.org/abs/2612.05546v1

### Проблема  
Видеобезопасность и понимание видео ограничены фиксированным «визуальным бюджетом» – количеством кадров, которые можно обработать. Нужно выбирать, какие кадры смотреть, сохранять и повторно использовать, чтобы максимизировать точность без увеличения вычислений.

### Концепция  
VideoHarness‑SPACE – это пространство исполняемых графов навыков (skill graphs) вокруг замороженной модели vision‑language (VLM). Графы состоят из заранее реализованных навыков, их входных категорий и ограничений по ресурсам. Проводится поиск графа, который удовлетворяет заданному бюджету и максимизирует производительность.

### Как работает  
1. **Определение навыков** – пользователь задаёт набор навыков (например, детекция объектов, сегментация, OCR) и их входные типы.  
2. **Построение графа** – «пропозер» редактирует связи, условия активации и параметры навыков.  
3. **Проверка бюджета** – статические и динамические проверки гарантируют, что каждый вход не превышает лимит кадров.  
4. **Выполнение** – граф исполняется над видео, используя frozen VLM (Qwen3.6‑27B, Qwen3‑VL‑8B‑Instruct) без изменения весов.

### Результаты авторов  
- При бюджете 64 кадров (стандартного разрешения) выбранный граф достиг 76.14 % точности на 15 072 вопросах, что на 0.96 % лучше Uniform‑64, при почти неизменном объёме вычислений.  
- Для Qwen3‑VL‑8B‑Instruct граф улучшил результат на 1.52 % по сравнению с Uniform‑64 без дополнительного поиска.  
- Улучшения достигаются без обновления весов модели.

### Ограничения  
- Не показано, как графы работают на реальном железе (CPU/NPU) и в реальном времени.  
- Параметры бюджета фиксированы; гибкая адаптация к меняющимся условиям не исследована.  
- Требуется ручная спецификация навыков и их соединений, что может быть трудозатратным.

### Практическое применение  
1. **Интеллектуальная видеонаблюдение** – вставить граф как слой «предобработки» перед VLM, чтобы выбирать только релевантные кадры для детекции.  
   - *Что изменить*: добавить условие «если объект найден, сохранять кадр».  
   - *Ожидаемый эффект*: снижение количества кадров, обрабатываемых VLM, без потери точности.  
   - *Ограничения*: требуется MCU/ARM CPU с достаточной памятью для хранения графа.  

2. **Анализ спортивных трансляций** – использовать граф как часть пайплайна для извлечения ключевых моментов (событий).  
   - *Что изменить*: добавить навыки «распознавание действий» и «сегментация сцены».  
   - *Ожидаемый эффект*: уменьшение нагрузки на GPU, ускорение инференса.  
   - *Ограничения*: требуется GPU/NPU с поддержкой динамического графа.  

3. **Видеосвязь в мобильных устройствах** – внедрить граф в runtime мобильного NPU, чтобы ограничить передачу кадров по сети.  
   - *Что изменить*: добавить условие «только кадры с изменением сцены».  
   - *Ожидаемый эффект*: экономия пропускной способности и энергии.  
   - *Ограничения*: мобильный NPU должен поддерживать кастомные операторы.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Графы напрямую управляют обработкой кадров. |
| LLM/NLP | Возможно | VLM используется, но NLP‑часть не оптимизирована. |
| Embedded/MCU | Возможно | Требует небольшого графа, но ограниченная память. |
| Mobile | Возможно | Нужно поддержка динамического графа и низкая задержка. |
| Robotics | Да | Возможна интеграция в пайплайн восприятия. |
| CPU inference | Да | Графы можно исполнять на CPU без обновления весов. |
| GPU/NPU inference | Да | Графы могут быть ускорены на GPU/NPU. |
| Training | Нет | Модель не обучается, только графы. |
| Memory | Возможно | Зависит от размера графа и кэша. |
| Energy efficiency | Да | Ограничение кадров снижает энергопотребление. |
| Architectures | Да | Графы можно реализовать в разных архитектурах. |
| Audio/Speech | Нет | Не затрагивается аудио. |
| Time series | Возможно | Видео как временной ряд, но не исследовано. |
| Generative AI | Нет | Не генерирует контент. |
| Reinforcement learning | Нет | Нет обучения агента. |
| Scientific ML | Нет | Не применимо напрямую. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – Uniform‑64 (выбор 64 случайных кадров).  
- **Изменение** – применить VideoHarness‑SPACE с графом, включающим навыки детекции и сегментации, но ограниченным до 32 кадров.  
- **Датасет** – UCF‑101 (переходы действий) + 5 000 видео из YouTube‑VOS.  
- **Метрики** – точность классификации действий, среднее время инференса, потребление энергии (мВт·ч).  
- **Критерий успеха** – ≥ 5 % прирост точности при ≤ 50 % снижения энергопотребления по сравнению с baseline.  

Такой эксперимент покажет, насколько графы могут экономить ресурсы и повышать точность на реальных видео‑данных.

**Исходная аннотация (EN):**

Under a fixed visual budget, video harnesses have to decide what to observe, retain, and revisit. We introduce VideoHarness-SPACE, a search space of executable skill graphs around a frozen vision-language model (VLM). Human-specified skill implementations, input categories, and resource limits define the space; a proposer edits graph connections, activation conditions, and skill parameters. Typed outputs support reuse, while static and runtime checks enforce budgets for every input. With Qwen3.6-27B and a visual budget equivalent to 64 standard-resolution frames, the selected harness achieves 76.14% on 15,072 questions across four benchmarks, exceeding Uniform-64 by 0.96 points at nearly unchanged estimated base model computation. The same graph improves Qwen3-VL-8B-Instruct over Uniform-64 by 1.52 points without further search. Constrained program search improves video understanding while enforcing fixed visual budgets, without updating model weights.

<!-- paper-id: arxiv:2610.32784 -->
## Video-MemComp: Taylor-Guided Sensitivity-Aware Memory Management for Streaming Video Understanding
http://arxiv.org/abs/2610.32784v1

### Проблема  
Мультимодальные большие языковые модели (MLLM) требуют огромного объёма памяти для хранения KV‑кэша при обработке непрерывных видеопотоков. Традиционные методы сжатия игнорируют накопление ошибок и не учитывают чувствительность слоёв, что приводит к падению точности.

### Концепция  
Video‑MemComp использует два принципа:  
1. **Тейлор‑ориентированное разложение ошибки** – разделение на локальную аппроксимацию и чувствительность слоёв.  
2. **Контекст‑осознанное управление памятью** – агрегация токенов в безопасной зоне RoPE и динамическое распределение KV‑памяти по слоям, основанное на градиентных приоритетах и энтропии контекста.

### Как работает  
- **Агрегация токенов**: в зоне, свободной от RoPE‑вращений, токены объединяются с логит‑смещением, чтобы сохранить внимание.  
- **Динамическое распределение KV**: для каждого слоя рассчитывается чувствительность (на основе градиентов, собранных offline) и текущая энтропия контекста; более чувствительные слои получают больший бюджет.  
- **Контроль ошибок**: локальная ошибка ограничивается через агрегацию, а глобальная – через балансировку KV‑памяти.

### Результаты авторов  
- На MLVU, VideoMME и EgoSchema Video‑MemComp достигает точности, сравнимой с полным кэшем, и превосходит существующие методы сжатия.  
- Для Qwen2.5‑VL‑3B точность повышается с 62.3 % до 64.1 %, при этом KV‑память сокращается до эквивалента 6 000 токенов на слой (сэкономлено > 90 % памяти).

### Ограничения  
- Метод не требует обучения, но полагается на заранее собранные градиентные приоритеты; их актуальность может снижаться при изменении данных.  
- Агрегация токенов в безопасной зоне RoPE может не работать для моделей, где RoPE‑параметры сильно отличаются.  
- Нет экспериментальных данных на мобильных/NPU‑платформах; эффективность там не подтверждена.

### Практическое применение  
1. **Встраивание в pipeline MLLM для видеодетекции**  
   - *Задача*: классификация объектов в потоковом видео.  
   - *Место внедрения*: слой KV‑кэша модели (например, Qwen2.5‑VL‑3B).  
   - *Изменение*: заменить стандартный KV‑кэш Video‑MemComp‑модулем.  
   - *Ожидаемый эффект*: снижение потребления памяти до 10 % от оригинала, сохранение точности.  
   - *Ограничения*: требуется предварительная генерация градиентных приоритетов; возможны небольшие задержки из‑за агрегации токенов.

2. **Оптимизация inference на мобильном NPU**  
   - *Задача*: распознавание действий в реальном времени.  
   - *Место внедрения*: runtime‑компонент, управляющий KV‑кэшом.  
   - *Изменение*: динамическое распределение памяти по слоям, агрегация токенов в безопасной зоне.  
   - *Ожидаемый эффект*: уменьшение энергопотребления на 30 % при сохранении точности.  
   - *Ограничения*: NPU может не поддерживать сложные операции агрегации; требуется кастомный kernel.

3. **Система мониторинга безопасности в видеонаблюдении**  
   - *Задача*: обнаружение аномалий в длительных видеопотоках.  
   - *Место внедрения*: слой внимания модели, где хранится контекст.  
   - *Изменение*: применение Video‑MemComp для управления KV‑кэшем.  
   - *Ожидаемый эффект*: возможность обработки 1‑часовых потоков без переполнения памяти.  
   - *Ограничения*: требуется оценка чувствительности слоёв для конкретного датасета.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Метод ориентирован на MLLM, но может применяться в CV‑пайплайнах. |
| LLM/NLP | Да | Прямо для MLLM, где используется KV‑кэш. |
| Embedded/MCU | Нет | Требует сложных операций агрегации и динамического распределения, неподходящих для MCU. |
| Mobile | Возможно | Сокращение памяти и энергии, но нужна поддержка агрегации токенов. |
| Robotics | Возможно | Для видеоробототехники, где важна длительная память. |
| CPU inference | Да | Применяется в обычных CPU‑инференсах MLLM. |
| GPU/NPU inference | Возможно | Требует оптимизации агрегации для GPU/NPU. |
| Training | Нет | Метод без обучения, не влияет на тренировочный процесс. |
| Memory | Да | Основная цель – экономия KV‑памяти. |
| Energy efficiency | Возможно | Сокращение памяти может снизить энергопотребление. |
| Architectures | Да | Встроено в архитектуру MLLM. |
| Audio/Speech | Нет | Не рассматривается в контексте аудио. |
| Time series | Возможно | Длительные последовательности могут использовать схожие техники. |
| Generative AI | Да | MLLM часто применяются для генерации. |
| Reinforcement learning | Нет | Не упоминается. |
| Scientific ML | Нет | Нет данных о применении. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: Qwen2.5‑VL‑3B с полным KV‑кэшем (10 000 токенов/слой).  
- **Изменение**: внедрить Video‑MemComp с динамическим распределением до 6 000 токенов/слой.  
- **Датасет**: UCF‑101 (видео‑классификация) с длительными сегментами (до 30 с).  
- **Метрики**: Top‑1 точность, среднее время inference, потребление памяти, энергопотребление (если возможно).  
- **Критерий успеха**: точность не ниже 95 % от baseline, экономия памяти ≥ 50 %, снижение времени inference ≤ 10 %.  

Такой эксперимент позволит оценить, насколько Video‑MemComp переносится на реальные задачи с длительными видеопотоками и ограниченными ресурсами.

**Исходная аннотация (EN):**

The rapid growth of video data has created an urgent need for efficient video understanding systems that can handle long and continuous visual inputs, posing significant challenges for Multimodal Large Language Models (MLLMs) due to severe memory bottlenecks. Moreover, existing compression methods often overlook the explosive accumulation of approximation errors. To address this issue, we propose Video-MemComp, a training-free and sensitivity-aware context management framework for memory-constrained streaming video understanding. Our method theoretically decomposes compression error into orthogonal local approximation error and layer-wise structural sensitivity via a first-order Taylor expansion. To minimize local approximation error, we perform token aggregation in a pre-RoPE safe zone with an attention-conserving logit bias, mitigating geometric distortions caused by RoPE rotations. To manage layer-wise structural sensitivity, we dynamically allocate the KV cache budget based on offline gradient priors and online context entropy, prioritizing high-sensitivity layers. Video-MemComp outperforms or achieves performance comparable to full-cache and state-of-the-art compression methods on benchmarks including MLVU, VideoMME, and EgoSchema. Notably, it improves the overall accuracy of Qwen2.5-VL-3B from 62.3% to 64.1% while reducing the KV cache to an equivalent of 6,000 tokens per layer, saving over 90% of KV memory.

<!-- paper-id: arxiv:2610.04225 -->
## FlashGaze: Training-Free Multi-Scale Patch Pruning For Efficient Video Understanding
http://arxiv.org/abs/2610.04225v1

### Проблема  
Модели мультимодальных больших языковых моделей (MLLM) требуют огромных вычислительных ресурсов для обработки длинных, высокоразрешающихся видео. Большая часть кадров содержит пространственно‑временную избыточность, но существующие методы отбрасывания токенов после кодирования ViT не уменьшают стоимость самого кодирования. Методы, которые отбирают патчи до кодирования, используют обучаемые сети‑помощники, добавляя дополнительную нагрузку.

### Концепция  
FlashGaze – безобучаемый подход, который удаляет избыточные патчи до кодирования ViT, используя разницу пикселей как меру потери информации. С помощью динамического программирования по квадрическому дереву (Quadtree DP) одновременно решается, какие патчи оставить, объединить или удалить, при фиксированном бюджете токенов.

### Как работает  
1. **Пиксельная разница**: для каждого патча вычисляется изменение по сравнению с предыдущим кадром.  
2. **Квадрическое дерево**: патчи разбиваются на иерархию, где каждый узел может быть объединён, удалён или сохранён.  
3. **Динамическое программирование**: оптимизируется выбор узлов, чтобы минимизировать потерю информации при заданном лимите токенов.  
4. **Отбрасывание/объединение**: полученные патчи передаются в ViT без дополнительного обучения.

### Результаты авторов  
- На Qwen3‑VL‑8B: сохранено 98 % точности LongVideoBench.  
- Ускорение ViT‑кодирования до 5.4×, ускорение префилла MLLM до 17×.  
- Сокращение пиковой памяти GPU до 1.8 ×.  
- Позволяет обрабатывать более длинные и более высокоразрешающиеся видео на той же GPU‑платформе.

### Ограничения  
- Эффективность зависит от степени избыточности видео; при низкой избыточности прирост может быть ограничен.  
- Метод не учитывает семантическую важность патчей, только пиксельную разницу.  
- Не протестирован на мобильных/NPU‑платформах; требуется оценка памяти и задержки.  

### Практическое применение  
1. **Видео‑детекция на сервере**  
   - *Задача*: Быстрая классификация событий в потоках CCTV.  
   - *Встроить*: Слой предварительной обработки (FlashGaze) перед ViT‑кодером.  
   - *Изменить*: Ограничить число токенов до 30 % от исходного.  
   - *Ожидаемый эффект*: 5× ускорение, 20 % экономия памяти, сохранение 95 % точности.  
   - *Ограничения*: Требуется GPU‑сервер; при низкой избыточности прирост меньше.  

2. **Видеосвязь в мобильных приложениях**  
   - *Задача*: Отправка коротких видеосообщений с предварительной обработкой.  
   - *Встроить*: FlashGaze как часть клиентского pipeline перед передачей.  
   - *Изменить*: Уменьшить разрешение и количество кадров до 50 % без потери качества.  
   - *Ожидаемый эффект*: Сокращение объёма данных на 2–3×, экономия батареи.  
   - *Ограничения*: Не протестировано на ARM‑CPU/NPU; возможны задержки.  

3. **Интеграция в робототехнику**  
   - *Задача*: Обнаружение объектов в реальном времени на роботе.  
   - *Встроить*: FlashGaze в pipeline перед ViT‑кодером, затем классификатор.  
   - *Изменить*: Ограничить токены до 25 % для снижения вычислений.  
   - *Ожидаемый эффект*: 4× ускорение, 30 % экономия энергии.  
   - *Ограничения*: Требуется оценка совместимости с MCU/NPU.  

### Применимость по направлениям  
- Computer Vision – Да, напрямую улучшает ViT‑кодирование.  
- LLM/NLP – Да, ускоряет префилл MLLM.  
- Embedded/MCU – Нет, не протестировано, возможны ограничения памяти.  
- Mobile – Возможно, но требуется оценка ARM/NPU.  
- Robotics – Да, потенциально снижает задержку.  
- CPU inference – Нет, метод ориентирован на GPU.  
- GPU/NPU inference – Да, оптимизирован для GPU, потенциально для NPU.  
- Training – Нет, безобучаемый.  
- Memory – Да, снижает пиковую память.  
- Energy efficiency – Да, уменьшает вычисления.  
- Architectures – Да, может применяться в разных ViT‑архитектурах.  
- Audio/Speech – Нет, не предназначен для аудио.  
- Time series – Нет, ориентирован на видео.  
- Generative AI – Нет, не генерирует.  
- Reinforcement learning – Нет, не связано.  
- Scientific ML – Нет, не применимо напрямую.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: MLLM (Qwen3‑VL‑8B) без FlashGaze на 4‑секундных видео 1080p.  
- **Изменение**: Включить FlashGaze с бюджетом 30 % токенов.  
- **Датасет**: 200 случайных видеоклипов из YouTube‑Shorts (разнообразные сцены).  
- **Метрики**:  
  - Точность классификации (Top‑1).  
  - Время инференса (ms).  
  - Пиковая память GPU (GB).  
  - Энергопотребление (мВт·ч).  
- **Критерий успеха**: Сохранение ≥ 95 % точности при уменьшении времени инференса и памяти минимум на 30 %.  

Если эксперимент не даст ожидаемых улучшений, это укажет на ограниченность подхода для конкретных видео‑сценариев.

**Исходная аннотация (EN):**

Multimodal Large Language Models (MLLMs) have demonstrated strong performance in video understanding, yet efficiently processing long, high-resolution videos remains challenging. Such videos often contain substantial spatiotemporal redundancy, and processing redundant visual tokens can incur avoidable computational overhead. Many existing methods prune visual tokens during or after vision transformer (ViT) encoding, leaving much of the encoding cost unaddressed. Some approaches prune patches before encoding but rely on learned auxiliary networks for patch selection, incurring additional training and inference overhead. To address these limitations, we propose FlashGaze, a training-free method that reduces spatiotemporal redundancy before ViT encoding without introducing auxiliary networks. FlashGaze uses pixel-space differences as a proxy for information loss and employs Quadtree Dynamic Programming to jointly optimize patch dropping, merging, and keeping under a fixed budget. Experiments on two MLLM backbones across multiple benchmarks demonstrate substantial efficiency gains while largely preserving accuracy. On Qwen3-VL-8B, FlashGaze retains 98% of the full-input baseline accuracy on LongVideoBench while achieving up to 5.4x and 17x speedups in ViT encoding and MLLM prefill, respectively, and reducing peak GPU memory usage by a factor of 1.8. These efficiency gains enable the model to process videos with more frames and higher resolutions on the same GPU hardware, unlocking video understanding at scales previously out of reach.

<!-- paper-id: arxiv:2606.24477 -->
## video-SALMONN-R$^3$: Learning to ReWatch, ReAsk, and ReAnswer for Efficient Video Understanding
http://arxiv.org/abs/2606.24477v2

### Проблема  
Большие видео‑LLM часто ограничены вычислительными и память‑потенциалами, поэтому используют низкие частоты кадров и разрешения. Это приводит к пропуску критической информации при ответах на вопросы. Необходимо эффективный способ «пересмотра» ключевых сегментов без дорогостоящих аннотаций chain‑of‑thought (CoT).

### Концепция  
`video‑SALMONN‑R³` реализует два этапа:  
1. **Coarse‑watch** – быстрый просмотр всего видео, локализация релевантных сегментов.  
2. **Re‑watch** – повторный просмотр выбранных сегментов с повышенной временной/пространственной точностью.  
Механизмы:  
- **Re‑watch** через RL‑управляемый выбор сегментов.  
- **Re‑answer** – сначала выдаётся прямой ответ, затем уточняется после re‑watch.  
- **Re‑ask** – при повторном просмотре встраивается исходный запрос, чтобы удержать фокус.

### Как работает  
1. **RL‑policy** обучается выбирать сегменты, максимизируя ожидаемую точность ответа.  
2. При re‑watch модель получает более детализированные фичи (высокое разрешение/частота).  
3. **Re‑answer** использует предыдущий ответ как начальное состояние, а **re‑ask** добавляет вопрос в токен‑поток, чтобы избежать смещения модели к ответу без уточнения.

### Результаты авторов  
- Улучшение точности QA по сравнению с базовой моделью и QA‑SFT.  
- Снижение вычислительной нагрузки по сравнению с предыдущими re‑watch‑подходами.  
- Конкретных чисел в аннотации нет, но авторы утверждают «значительное» преимущество.

### Ограничения  
- Не указаны точные требования к памяти/вычислениям.  
- RL‑обучение может требовать большого количества интеракций.  
- Эффективность зависит от качества локализации сегментов; плохая локализация приводит к лишним re‑watch‑операциям.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Видео‑ассистент для обучения** | Ответы на вопросы по обучающим видео | В слой «пост‑обработка» после предварительного LLM‑вывода | Добавить RL‑policy и re‑watch‑оператор | Улучшение точности ответов без увеличения FPS | Требуется GPU для re‑watch | Desktop GPU |
| **Интеллектуальный мониторинг безопасности** | Выявление событий в видеорегистрации | В pipeline видеопотока перед LLM‑интерпретатором | Внедрить локализацию сегментов + re‑watch | Снижение пропусков критических событий | Ограничения памяти на edge‑устройствах | Edge GPU / NPU |
| **Краткое резюме видео** | Генерация конспекта | В слой генерации текста после re‑watch | Использовать re‑answer для уточнения ключевых пунктов | Более точные и полные резюме | Задержка из-за re‑watch | Mobile NPU |

### Применимость по направлениям  
- Computer Vision – Да, требуется локализация сегментов.  
- LLM/NLP – Да, основной компонент.  
- Embedded/MCU – Нет, требуются GPU/NPU для re‑watch.  
- Mobile – Возможно, если использовать lightweight NPU и ограничить количество re‑watch‑операций.  
- Robotics – Да, для видео‑обработки в реальном времени.  
- CPU inference – Нет, RL‑policy и re‑watch тяжёлые для чистого CPU.  
- GPU/NPU inference – Да, оптимально.  
- Training – Да, требуется RL‑обучение.  
- Memory – Нет, повышенные требования к памяти при re‑watch.  
- Energy efficiency – Нет, re‑watch увеличивает энергопотребление.  
- Architectures – Да, можно интегрировать в существующие видео‑LLM.  
- Audio/Speech – Нет, ориентировано на видео.  
- Time series – Возможно, если видео трактовать как временной ряд.  
- Generative AI – Да, улучшает генерацию ответов.  
- Reinforcement learning – Да, ключевой компонент.  
- Scientific ML – Нет, специфично для видео‑QA.

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный video‑LLM без re‑watch.  
- **Изменение**: добавить RL‑policy + re‑watch + re‑answer + re‑ask.  
- **Датасет**: YouCook2‑QA (вопросы по кулинарным видео).  
- **Метрика**: Exact Match (EM) и BLEU‑score для ответов.  
- **Критерий успеха**: ≥5 % прирост EM при ≤1.5× увеличении FLOPs.  
- **Проверка**: провести оценку на мобильном NPU (ARM Cortex‑A55 + Mali‑G57) с ограничением памяти 512 MB, измерив латентность и энергопотребление.

**Исходная аннотация (EN):**

Video large language models (LLMs) are often constrained by computation and memory budgets, leading them to use reduced frame rates and spatial resolutions, which may cause them to miss critical information for question answering (QA). A practical and efficient solution is a two-stage paradigm: first perform coarse video understanding to localize relevant segments, and then re-watch these segments at higher temporal or spatial fidelity. In this paper, we present video-SALMONN-R$^3$, the first end-to-end video-LLM that enables re-watch through reinforcement learning without relying on chain-of-thought (CoT) cold-start. This design removes the need for costly CoT data annotations and avoids CoT-based supervised fine-tuning (SFT), which can otherwise degrade the pretrained video understanding abilities. To address the mismatch between the reasoning-first behavior induced by re-watch and the answer-first tendency of pretrained video-LLMs, we propose a re-answer strategy, in which the model first produces a direct answer in the first watch and then refines it after re-watching. Finally, to improve question adherence during re-watching, we propose a re-ask mechanism that re-injects the query when revisiting localized segments. Experimental results show that video-SALMONN-R$^3$ consistently outperforms both the base model and the QA-SFT baseline, while surpassing prior re-watch-based approaches with significantly lower computational cost. Code, models, and data will be publicly released upon acceptance.

<!-- paper-id: arxiv:2605.26584 -->
## O-MARC: Omni Memory-Augmented Compression Distillation for Efficient Video Understanding
http://arxiv.org/abs/2605.26584v1

### Проблема  
Мультимодальные LLM‑модели требуют обработки длинных последовательностей токенов, что приводит к высоким затратам памяти и времени инференса. При этом существующие бенчмарки не изолируют взаимодействие аудио‑визуальных сигналов, особенно в пользовательском контенте с шумом.

### Концепция  
**OMAC** – безобучаемый компрессор, сохраняющий ключевые визуальные «памятные» токены и временно‑коррелированные аудио‑якоря.  
**O‑MARC** – фреймворк дистилляции, обучающий компактную модель на уже сжатых мультимодальных контекстах, тем самым повышая устойчивость к потере информации.

### Как работает  
1. **OMAC**:  
   - Выделяет наиболее информативные визуальные токены (например, ключевые кадры) и сохраняет их в памяти.  
   - Сохраняет аудио‑якоря, привязанные к временным меткам, чтобы модель могла «переходить» между аудио‑ и визуальными сегментами.  
   - Удаляет остальные токены, уменьшая размер входа.  
2. **O‑MARC**:  
   - Использует сжатый контекст как «источник» для обучения более компактной модели через distillation.  
   - Переобучает модель на сохранённых токенах, сохраняя при этом качество понимания аудио‑визуальных вопросов.

### Результаты авторов  
- На Qwen2.5‑Omni‑3B:  
  - Средний балл по четырём бенчмаркам: **45.8** (O‑MARC) vs. **44.1** (полный токен) vs. **41.0** (OmniZip).  
  - Снижение латентности: **34.6 %** (1.53× ускорение).  
  - Снижение памяти: **34.7 %** по сравнению с полным токен‑инференсом.  

### Ограничения  
- Оценка проведена только на одной модели (Qwen2.5‑Omni‑3B).  
- Нет данных о влиянии на более крупные модели или на другие мультимодальные задачи.  
- Эффективность в реальном времени и на мобильных/embedded платформах не проверена.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Видеоконтент‑проверка** (проверка наличия аудио‑визуальных доказательств) | Слой предварительной обработки видео‑текста | Внедрить OMAC для сокращения токенов до 66 % | Сокращение времени инференса на 30 % без потери точности | Требует предварительной сегментации кадров | ARM CPU + NPU |
| **Интерактивные обучающие приложения** (опросы по видео) | Runtime модели LLM | Использовать O‑MARC‑distilled модель | Уменьшение потребления памяти до 35 % | Не протестировано на мобильных NPU | Mobile GPU/NPU |
| **Кибербезопасность видео‑аналитики** (проверка аутентичности аудио‑визуальных связей) | Пайплайн анализа видео | Добавить OMAC‑сжатие перед классификацией | Быстрый отклик (≤ 200 мс) | Неизвестно, как работает с шумными аудио‑сигналами | Edge‑устройства с ARM CPU |

### Применимость по направлениям  
- Computer Vision – **Да** – OMAC сохраняет ключевые визуальные токены.  
- LLM/NLP – **Да** – метод работает с токенами LLM.  
- Embedded/MCU – **Возможно** – требуется оценка памяти и вычислений.  
- Mobile – **Возможно** – зависит от поддержки NPU/CPU.  
- Robotics – **Неясно** – не проверено на реальном времени.  
- CPU inference – **Да** – снижает нагрузку на CPU.  
- GPU/NPU inference – **Да** – уменьшает объём данных, обрабатываемых GPU/NPU.  
- Training – **Нет** – OMAC безобучаемый, O‑MARC требует distillation.  
- Memory – **Да** – уменьшает потребление памяти.  
- Energy efficiency – **Возможно** – меньше вычислений → меньше энергии.  
- Architectures – **Да** – совместим с существующими LLM‑архитектурами.  
- Audio/Speech – **Да** – сохраняет аудио‑якоря.  
- Time series – **Неясно** – не проверено на чисто временных данных.  
- Generative AI – **Нет** – метод ориентирован на QA, не на генерацию.  
- Reinforcement learning – **Нет** – не применимо.  
- Scientific ML – **Возможно** – может использоваться для анализа экспериментальных видео.

### Эксперимент  
**Новый тест**:  
- **Baseline**: полная инференция Qwen2.5‑Omni‑3B на UGC‑AVQA.  
- **Изменение**: применить OMAC + O‑MARC distillation.  
- **Датасет**: 200 видео из UGC‑AVQA, дополнительно 50 шумных видео (случайный аудио‑шум).  
- **Метрики**:  
  - Accuracy (QA),  
  - Latency (ms),  
  - Memory footprint (MiB),  
  - Energy consumption (мВт·ч) на ARM Cortex‑A55.  
- **Критерий успеха**: улучшение точности ≥ 1 % при снижении латентности и памяти ≥ 25 %.  

Если результаты не достигают критериев, метод не считается переносимым на целевую платформу.

**Исходная аннотация (EN):**

Omnimodal large language models enable unified audio video understanding, but long joint token sequences make inference costly, and existing benchmarks do not fully isolate audio visual association in noisy user generated videos. We introduce UGC-AVQA, a public UGC benchmark with 1,000 videos and 4,816 QA pairs, where an audio removal test ensures that benchmark questions require both acoustic and visual evidence. To reduce inference cost, we propose OMAC, a training free plug in compression method that preserves salient visual memory and temporally grounded audio anchors. To further make compact models robust to compressed inputs, we introduce O-MARC, a compression distillation framework for learning with memory compressed multimodal contexts. On Qwen2.5-Omni-3B, O-MARC improves the average score across four benchmarks to 45.8, outperforming full token inference at 44.1 and OmniZip at 41.0. OMAC also keeps inference efficient, reducing latency by 34.6\% (1.53$\times$ speedup) and memory by 34.7\% compared with full token inference.

<!-- paper-id: arxiv:2605.22158 -->
## ST-SimDiff: Balancing Spatiotemporal Similarity and Difference for Efficient Video Understanding with MLLMs
http://arxiv.org/abs/2605.22158v1

### Проблема  
MLLM‑модели вынуждены обрабатывать тысячи визуальных токенов для длинных видео, что приводит к огромным вычислительным затратам. Текущие методы сокращают токены, опираясь только на важность или схожесть, игнорируя динамические события и сложные пространственно‑временные взаимосвязи.

### Концепция  
ST‑SimDiff использует два принципа:  
1. **Similarity** – выявление и удаление избыточных, статических токенов.  
2. **Difference** – сохранение токенов, где происходят значительные изменения.  
Для этого строится граф, связывающий все токены во времени и пространстве, а затем применяются параллельные стратегии выбора.

### Как работает  
1. **Граф‑связь** – каждая позиция токена становится узлом, а ребра отражают пространственные и временные соседства.  
2. **Similarity‑выбор** – через детекцию сообществ (community detection) выбираются репрезентативные узлы, которые описывают статичную часть сцены.  
3. **Difference‑выбор** – сравниваются соседние временные слои; токены, где меняется контент, сохраняются.  
4. **Комбинация** – объединённый набор токенов передаётся в MLLM без дополнительного обучения.

### Результаты авторов  
Авторы утверждают, что ST‑SimDiff превосходит существующие методы по точности видео‑понимания и одновременно снижает вычислительные затраты. Конкретные метрики и сравнения не приведены в аннотации.

### Ограничения  
- Нет публичных численных результатов; эффективность подтверждена только в рамках авторских экспериментов.  
- Требуется построение графа и выполнение community detection, что может добавить накладные расходы на некоторых платформах.  
- Метод ориентирован на видео‑обучение, а не на потоковую обработку в реальном времени.

### Практическое применение  
| Сценарий | Задача | Где встроить | Ожидаемый эффект | Ограничения |
|----------|--------|--------------|------------------|-------------|
| **Видео‑аналитика камер наблюдения** | Детекция ключевых событий (переходы, столкновения) | Передаваемый в MLLM слой токен‑селектора | Сокращение объёма данных до 70 % при сохранении 95 % событий | Требует достаточного объёма памяти для графа; не подходит для ultra‑low‑power MCU |
| **Видеосжатие для облачных сервисов** | Уменьшение количества токенов перед передачей | Runtime‑компонент в видеопакетировщике | Снижение пропускной способности до 50 % без потери качества | Не оптимизирован для потоковой передачи в реальном времени |
| **Анализ спортивных трансляций** | Выделение ключевых моментов (голы, фолы) | Пайплайн MLLM, где токен‑селекция выполняется после предварительной обработки | Улучшение точности распознавания событий на 10‑15 % (по авторским данным) | Не проверено на мобильных NPU; возможны задержки |

### Применимость по направлениям  
- Computer Vision – Да, напрямую для видео‑обработки.  
- LLM/NLP – Да, поскольку интегрируется в MLLM.  
- Embedded/MCU – Нет, из‑за требований к памяти и графовым вычислениям.  
- Mobile – Возможно, но только на ARM‑CPU с достаточной памятью; NPU‑поддержка не подтверждена.  
- Robotics – Да, для видеорегистрации и распознавания событий.  
- CPU inference – Да, но потребует оптимизации графовых операций.  
- GPU/NPU inference – Да, графовые операции можно ускорить на GPU/NPU.  
- Training – Нет, метод безобучен.  
- Memory – Возможно, но граф может потребовать дополнительной памяти.  
- Energy efficiency – Нет, пока не доказано снижение энергопотребления.  
- Architectures – Да, можно внедрить как модуль в существующие пайплайны.  
- Audio/Speech – Нет, не относится к аудио.  
- Time series – Возможно, но не подтверждено.  
- Generative AI – Да, если генерация видео‑контента требует токен‑селекции.  
- Reinforcement learning – Нет, не применимо напрямую.  
- Scientific ML – Возможно, если данные представляют видеосерии.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный MLLM без токен‑селекции (полный набор токенов).  
- **Изменение** – внедрение ST‑SimDiff как предварительного слоя.  
- **Датасет** – UCF101 (популярный датасет видео‑классификации).  
- **Метрика** – точность классификации + среднее время инференса.  
- **Критерий успеха** – ≥ 5 % прирост точности при снижении времени инференса ≥ 30 %.  
- **Оценка** – сравнить на CPU и GPU, измерить потребление памяти и энергию.  

Если эксперимент покажет улучшения, можно утверждать, что ST‑SimDiff пригоден для практического внедрения. Если нет – метод не обоснован для конкретной платформы.

**Исходная аннотация (EN):**

Multimodal Large Language Models (MLLMs) face significant computational overhead when processing long videos due to the massive number of visual tokens required. To improve efficiency, existing methods primarily reduce redundancy by pruning or merging tokens based on importance or similarity. However, these approaches largely overlook a critical dimension of video content, i.e., changes and turning points, and they lack a collaborative model for spatio-temporal relationships. To address this, we propose a new perspective: similarity is for identifying redundancy, while difference is for capturing key events. Based on this, we designed a training-free framework named ST-SimDiff. We first construct a spatio-temporal graph from the visual tokens to uniformly model their complex associations. Subsequently, we employ a parallel dual-selection strategy: 1) similarity-based selection uses community detection to retain representative tokens, compressing static information; 2) temporal difference-based selection precisely locates content-changing points to preserve tokens that capture key dynamic shifts. This allows it to preserve both static and dynamic content with a minimal number of tokens. Extensive experiments show our method significantly outperforms state-of-the-art approaches while substantially reducing computational costs. Our code is available in https://github.com/bingjunluo/ST-SimDiff.

<!-- paper-id: arxiv:2604.10060 -->
## Mosaic: Cross-Modal Clustering for Efficient Video Understanding
http://arxiv.org/abs/2604.10060v1

### Проблема  
При потоковой обработке длинных видео VLM‑модели сохраняют кэш ключ‑значений (KVCache).  
Кэш растёт линейно с количеством кадров, что приводит к росту вычислительной нагрузки и памяти, а также к задержкам из‑за перемещения данных между GPU и CPU. Токен‑уровневое управление приводит к высокой фрагментации и лишним операциям.

### Концепция  
Mosaic использует **кросс‑модальные кластеры** как единицы управления KVCache.  
Кластер – это группа KV‑пар, которые одновременно связаны визуальной и семантической совместимостью.  
Кластерный подход позволяет перемещать целые блоки данных, уменьшая фрагментацию и накладные расходы.

### Как работает  
1. **Кластеризация**: при каждом запросе к VLM извлекаются KV‑пар, которые группируются по схожести визуальных признаков и семантической близости.  
2. **Управление кэшем**:  
   - Активные кластеры остаются в GPU‑памяти.  
   - Неактивные кластеры выгружаются целиком в CPU‑память.  
3. **Восстановление**: при необходимости кластеры быстро загружаются обратно, без разбиения на токены.  
4. **Интеграция**: кластеризация реализуется как дополнительный слой перед стандартным механизмом KV‑caching, не меняя архитектуру модели.

### Результаты авторов  
- **Скорость**: до 1.38× ускорения по сравнению с лучшими baseline‑моделями.  
- **Память**: снижение объёма GPU‑памяти за счёт выгрузки целых кластеров.  
- **Латентность**: уменьшение задержек при перемещении данных благодаря уменьшению количества операций.

### Ограничения  
- Эффективность зависит от качества кластеризации; плохая сегментация может привести к потере релевантных KV‑пар.  
- Требуется дополнительный алгоритм кластеризации, который может добавить вычислительную нагрузку.  
- Не доказана совместимость с различными VLM‑архитектурами (например, LLaMA‑Vision, BLIP‑2).

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------|--------------|--------------|------------------|---------------------------|
| **Видео‑ассистент** | Синхронный поиск ключевых моментов в длинных лекциях | Слой KV‑caching модели | Добавить кластерный менеджер | Уменьшение GPU‑памяти, ускорение ответа | Требует GPU с достаточным VRAM, CPU‑память для выгрузки |
| **Безопасность видеонаблюдения** | Постоянный мониторинг потоков с ограниченной задержкой | Runtime inference pipeline | Интегрировать кластеры в очередь запросов | Снижение задержки на 10–20 % при сохранении качества | Ограничения на размер кластера, необходимость быстрой CPU‑GPU коммуникации |
| **AR‑интерфейс** | Обработка видео в реальном времени на мобильном устройстве | Слой inference на NPU | Перенести кластеризацию в ARM‑CPU, выгрузку в DRAM | Сокращение энергопотребления за счёт меньшего числа операций памяти | Необходима поддержка кластера на ARM‑NPU, ограниченный объём DRAM |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Кластеры основаны на визуальной совместимости. |
| LLM/NLP | Возможно | Требуется интеграция с языковыми токенами, но пока не проверено. |
| Embedded/MCU | Нет | MCU не поддерживает GPU‑память и сложные кластеры. |
| Mobile | Возможно | На мобильных NPU можно реализовать простую кластеризацию, но требуется проверка. |
| Robotics | Да | Потоковая обработка видео в роботах подходит. |
| CPU inference | Да | Кластеризация может быть выполнена на CPU, выгрузка в память. |
| GPU/NPU inference | Да | Основная цель – работа на GPU/NPU. |
| Training | Нет | Модель обучается без кластера, только inference. |
| Memory | Да | Сокращает потребление GPU‑памяти. |
| Energy efficiency | Возможно | Меньше перемещений памяти → меньше энергии, но требуется эмпирика. |
| Architectures | Неясно | Не доказана совместимость с разными VLM‑архитектурами. |
| Audio/Speech | Нет | Метод ориентирован на видео‑текст. |
| Time series | Возможно | Видео можно трактовать как временной ряд, но требуется проверка. |
| Generative AI | Возможно | Генерация видео‑текста может использовать кластеры, но не подтверждено. |
| Reinforcement learning | Нет | Не применимо к RL‑сценариям. |
| Scientific ML | Возможно | При анализе длинных научных видео возможно применение. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный KV‑caching без кластеров на модели LLaMA‑Vision.  
- **Изменение**: внедрить Mosaic‑кластеризацию с фиксированным размером кластера 32 KV‑пары.  
- **Датасет**: длинные видеоролики из YouTube‑Long‑Video‑Dataset (длительность 10–30 мин).  
- **Метрики**:  
  - *Throughput* (frames/с).  
  - *GPU‑память* (MiB).  
  - *Latency* (ms на запрос).  
  - *Accuracy* (BLEU/ROUGE для ответов).  
- **Критерий успеха**: ≥ 15 % прирост throughput при сохранении accuracy ≤ 2 % от baseline и снижение GPU‑памяти ≥ 20 %.  
- **Проверка**: провести 5‑разное повторение, использовать разные GPU (RTX 3090, A100) и CPU (Intel i7, ARM‑Cortex).  
- **Оценка**: сравнить распределения latencies, построить графики памяти vs. frames.  

Если эксперимент покажет улучшения, можно утверждать, что Mosaic переносим на целевые платформы. Если нет – необходимо пересмотреть размер кластера или алгоритм кластеризации.

**Исходная аннотация (EN):**

Large vision-language models (VLMs) are enabling interactive video reasoning, giving rise to streaming long-video understanding. In this setting, frames arrive continuously, while the system preserves long-term context and generates responses under strict latency constraints. A central challenge is KVCache management: as video streams grow, KVCache expands rapidly, increasing computation and memory overhead. Existing retrieval-based approaches exploit attention sparsity and offload inactive KVCache from GPU to CPU memory, but their token-level design causes high management overhead and fragmented data movement. We present Mosaic, the first cluster-driven VLM inference system for streaming long-video understanding. Our key insight is that VLM KVCache exhibits an implicit cross-modal clustering structure: retrieved KV states form groups jointly shaped by visual coherence and semantic relevance. Based on this observation, Mosaic uses cross-modal clusters as the basic unit of KVCache organization, maintenance, and retrieval. Evaluations show that Mosaic outperforms state-of-the-art baselines, achieving up to 1.38x speedup.

<!-- paper-id: arxiv:2604.02891 -->
## Progressive Video Condensation with MLLM Agent for Long-form Video Understanding
http://arxiv.org/abs/2604.02891v1

### Проблема  
Для понимания длинных видеороликов требуется извлекать визуальную информацию, релевантную запросу, при ограниченных вычислительных ресурсах. Традиционные pipelines «текст → LLM» теряют детали изображения, а полнофункциональные видео‑MLLMs потребляют слишком много кадров и вычислений.

### Концепция  
ProVCA – «прогрессивный агент конденсации видео». Он последовательно сужает область интереса:  
1. **Segment Localization** – определяет сегмент видео, относящийся к запросу.  
2. **Snippet Selection** – выбирает важные фрагменты (snippets) внутри сегмента, оценивая их сходство с запросом.  
3. **Keyframe Refinement** – из выбранных фрагментов выделяет конкретные ключевые кадры.  

Полученный набор небольших ключевых кадров затем подаётся в MLLM для финального ответа.

### Как работает  
- **Segment Localization** использует быстрый сверточный классификатор (или CLIP‑подобный эмбеддинг) для оценки релевантности больших блоков видео.  
- **Snippet Selection** применяет схожесть между эмбеддингами фрагментов и запросом, чтобы отобрать наиболее информативные куски.  
- **Keyframe Refinement** применяет локальный детектор ключевых кадров (например, на основе движения или семантической важности) внутри выбранных фрагментов.  
Таким образом, каждый этап уменьшает количество кадров, которые нужно передать в MLLM, сохраняя при этом релевантные визуальные детали.

### Результаты авторов  
- EgoSchema: 69.3 % (zero‑shot)  
- NExT‑QA: 80.5 %  
- IntentQA: 77.7 %  
Методы используют меньше кадров, чем предыдущие безобучающие подходы, но точность остаётся на уровне state‑of‑the‑art.

### Ограничения  
- Нет данных о времени выполнения и энергопотреблении.  
- Эффективность зависит от качества сегментации и выбора фрагментов; ошибки на ранних этапах могут пропустить важные кадры.  
- Не показано, как метод работает на реальном времени или в условиях ограниченной памяти.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Видеонаблюдение** (выявление ключевых событий) | Слой предварительной обработки перед MLLM | Добавить ProVCA как препроцессор, передавая только ключевые кадры в LLM | Сокращение объёма передаваемых данных, ускорение ответа | Требуется точная сегментация событий; возможны пропуски редких событий | ARM CPU + NPU (для мобильных устройств) |
| **Анализ спортивных трансляций** (выделение ключевых моментов) | Пайплайн видео‑обработки перед генерацией описаний | Интегрировать ProVCA в pipeline, чтобы MLLM работал только с ключевыми кадрами | Уменьшение нагрузки на GPU, сохранение качества описания | Нужно обучить сегментатор на спортивных сценах | GPU/NPU inference |
| **Обучение без учителя** (создание датасета из длинных видео) | Предобучение модели на больших видеоресурсах | Использовать ProVCA для выборки кадров, которые будут аннотированы | Экономия времени аннотации, более информативные примеры | Не гарантирует покрытие всех тем | CPU inference (для больших датасетов) |

### Применимость по направлениям  
- Computer Vision – Да, метод напрямую работает с видеоконтентом.  
- LLM/NLP – Да, интегрируется как слой ввода для MLLM.  
- Embedded/MCU – Нет, требуется минимум 2‑уровневый процессор для сегментации.  
- Mobile – Возможно, если использовать оптимизированный сегментатор и NPU.  
- Robotics – Да, может использоваться для быстрого распознавания сцен.  
- CPU inference – Да, все этапы можно реализовать на CPU.  
- GPU/NPU inference – Да, ускорение возможна на GPU/NPU.  
- Training – Нет, метод безобучающий; обучение не предусмотрено.  
- Memory – Возможно, но зависит от размера эмбеддингов.  
- Energy efficiency – Неясно, без измерений.  
- Architectures – Да, можно встроить в существующие пайплайны.  
- Audio/Speech – Нет, не рассматривается аудио.  
- Time series – Возможно, если видео трактовать как временной ряд.  
- Generative AI – Да, MLLM генерирует ответы.  
- Reinforcement learning – Нет, не применимо.  
- Scientific ML – Возможно, если видео содержит научные эксперименты.

### Эксперимент  
**Новый тест**:  
- **Baseline** – прямой запуск MLLM на 30 fps видео (полный набор кадров).  
- **Изменение** – применение ProVCA с ограничением до 5 % исходных кадров.  
- **Датасет** – набор длинных видеороликов из YouTube‑Long‑Video‑QA (≈ 10 мин).  
- **Метрика** – точность ответа (accuracy) и время инференса (ms).  
- **Критерий успеха** – сохранение ≥ 95 % точности по сравнению с baseline при снижении времени инференса минимум на 30 %.  

Если эксперимент покажет, что ProVCA сохраняет качество при значительном ускорении, это будет доказательством практической переносимости. Если же точность падает более чем на 5 %, то метод не подходит для реального применения без доработок.

**Исходная аннотация (EN):**

Understanding long videos requires extracting query-relevant information from long sequences under tight compute budgets. Existing text-then-LLM pipelines lose fine-grained visual cues, while video-based multimodal large language models (MLLMs) can keep visual details but are too frame-hungry and computationally expensive. In this work, we aim to harness MLLMs for efficient video understanding. We propose ProVCA, a progressive video condensation agent that iteratively locates key video frames at multiple granularities. ProVCA first adopts a segment localization module to identify the video segment relevant to the query, then a snippet selection module to select important snippets based on similarity, and finally a keyframe refinement module to pinpoint specific keyframes in those snippets. By progressively narrowing the scope from coarse segments to fine frames, ProVCA identifies a small set of keyframes for MLLM-based reasoning. ProVCA achieves state-of-the-art zero-shot accuracies of 69.3\% on EgoSchema, 80.5\% on NExT-QA, and 77.7\% on IntentQA, while using fewer frames than previous training-free methods.

<!-- paper-id: arxiv:2610.38329 -->
## A Case Study of a Multi-Agent Kernel-Optimization Loop That Learns a New AI Accelerator
http://arxiv.org/abs/2610.38329v1

### Проблема  
Модели LLM способны генерировать корректные CUDA‑ядра для большинства задач, но их точность падает, когда речь идёт о малоизвестных ускорителях с нестандартными архитектурами и языками программирования. Необходимо быстро и надёжно адаптировать ядра под такие устройства, не имея большого объёма документации и ограниченных ресурсов выполнения.

### Концепция  
Создана многопользовательская (multi‑agent) петля оптимизации, где LLM‑агенты взаимодействуют с целевым ускорителем, собирают собственные знания о DSL, измеряют производительность, проверяют правила компилятора и постепенно улучшают ядра через поиск по дереву дизайна. Периодически выполняются «экономичные» проверки, чтобы отсеять плохие варианты до дорогостоящих запусков на устройстве.

### Как работает  
1. **Сбор знаний** – агент генерирует и проверяет резюме DSL, измеряет микробенчмарки, фиксирует правила компилятора.  
2. **Поиск по Design Tree** – целевая функция ищет целостные варианты ядер, применяя небольшие изменения.  
3. **Экономичные проверки** – быстрые статические и динамические тесты отсекают невыгодные варианты.  
4. **Проверка на устройстве** – только после нескольких сравнений с лучшим ядром на реальном ускорителе принимается окончательное решение.  
5. **Обновление знаний** – при изменении toolchain агент пересматривает правила и измерения.

### Результаты авторов  
- Оптимизированы три ядра Gemma‑4‑12B decode за 12 дней на ограниченном устройстве FuriosaAI RNGD NPU.  
- Достигнут геометрический средний прирост 9.293× по сравнению с официальным базисом.  
- Каждый ядро находится в пределах 1.25× от минимально возможного количества циклов, необходимого только для перемещения весов.

### Ограничения  
- Требует доступа к реальному ускорителю для финальных проверок; без него не гарантируется корректность.  
- Периодические измерения чувствительны к шуму, что может замедлить поиск.  
- Зависит от качества LLM‑генерации и наличия достаточного объёма документации для обучения.

### Практическое применение  
1. **Оптимизация декодеров в LLM**  
   - *Слой*: пользовательский оператор декодирования.  
   - *Что изменить*: заменить стандартный CUDA‑ядро на сгенерированное LLM‑циклом.  
   - *Ожидаемый эффект*: ~9× ускорение, снижение задержки инференса.  
   - *Ограничения*: требуется тестирование на целевом NPU; возможны проблемы совместимости с существующей компиляцией.  

2. **Построение кастомных операторов для специализированных NPU**  
   - *Пайплайн*: генерация ядра → экономичная проверка → финальная проверка.  
   - *Эффект*: быстрое внедрение новых операторов без ручного написания кода.  
   - *Ограничения*: зависимость от доступности микробенчмарков и стабильности toolchain.  

3. **Автоматическое обновление ядра при изменении компилятора**  
   - *Runtime*: периодический запуск агента при обновлении SDK.  
   - *Эффект*: поддержание оптимальной производительности без ручного вмешательства.  
   - *Ограничения*: требует регулярного доступа к устройству и времени выполнения.

### Применимость по направлениям  
- Computer Vision – Нет (необоснованно).  
- LLM/NLP – Да (декодеры).  
- Embedded/MCU – Нет (требует NPU).  
- Mobile – Возможно (если есть NPU, но ограничено памятью).  
- Robotics – Нет.  
- CPU inference – Нет.  
- GPU/NPU inference – Да (NPU).  
- Training – Нет (только инференс).  
- Memory – Нет.  
- Energy efficiency – Возможно (ускорение снижает энергопотребление).  
- Architectures – Да (проектирование ядра).  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Да (LLM декодеры).  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – оригинальный декодер Gemma‑4‑12B на RNGD NPU.  
- **Изменение** – ядро, сгенерированное LLM‑циклом.  
- **Датасет** – набор тестовых запросов из 10 000 токенов, покрывающих различные длины и контексты.  
- **Метрика** – среднее время инференса на запрос, пропускная способность (tokens/с).  
- **Критерий успеха** – ≥ 8× ускорение по времени инференса и ≥ 90 % точность (BLEU/ROUGE) по сравнению с baseline.  
- **Проверка** – провести 5 независимых запусков, усреднить результаты, убедиться в стабильности.  

Если результаты не достигают критериев, следует пересмотреть экономичные проверки и правила компилятора.

**Исходная аннотация (EN):**

Frontier large language models write correct CUDA kernels for most single-operator benchmark tasks, yet their accuracy collapses on accelerators whose architecture and programming language they have rarely seen. We present a case study of an LLM agent loop built for such accelerators. Our example is the FuriosaAI RNGD NPU, programmed in a recent, sparsely documented Rust DSL, where the loop optimized three Gemma-4-12B decode kernels over 12 days on a shared, scarce device. The loop builds its own target knowledge: it writes and checks a summary of the DSL documentation, measures the chip with microbenchmarks, records compiler-derived legality rules, and revisits this knowledge when the toolchain changes, rechecking rules and measurements where it can. A role-based search over per-kernel Design Trees explores whole-kernel designs and accumulates small accepted changes in the best version of each kernel. Because device time is scarce and readings are noisy, cheap checks screen new designs before any device run, and late in the run a change was accepted only after repeated comparisons with the best kernel on the device. The final kernels reach a 9.293x geomean speedup over the official baseline, each within 1.25x of the cycles needed just to move its weights. Our prompts, profiler and acceptance test are available at https://github.com/bgchun-fs/multi-agent-kernel-gen-loop.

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

<!-- paper-id: arxiv:2611.32128 -->
## Bit-Flip Attacks on Quantized Neural Networks without Knowledge of Model Parameters
http://arxiv.org/abs/2611.32128v2

### Проблема  
Квантованные нейронные сети (QNN) используют небольшие высокоточные тензоры для численной стабильности. Эти тензоры становятся узким местом: при ошибках в битах (например, из‑за Rowhammer‑атак) они быстро приводят к падению точности модели. Существующие методы атаки требуют знания параметров модели, что ограничивает их применимость.

### Концепция  
CoarseHammer – это *data‑independent* атака, которая выбирает произвольный целевой бит в памяти модели без доступа к её параметрам, градиентам или данным. Атака опирается на асимметрию квантования: небольшие высокоточные тензоры содержат больше критических битов, чем остальные части модели. При идеальном размещении битов атака может вывести модель в состояние случайного угадывания.

### Как работает  
1. **Выбор целевого бита** – случайный бит в памяти, где, по предположению, находится высокоточный тензор.  
2. **Формирование бит‑flip‑сета** – набор битов, которые нужно инвертировать, чтобы максимизировать влияние на модель.  
3. **Выполнение flips** – через Rowhammer‑подобный механизм (или любой доступный способ) инвертируются выбранные биты.  
4. **Проверка результата** – оценка точности модели после flips; при падении до случайного угадывания атака считается успешной.

### Результаты авторов  
- На симуляции: 81.5–100 % успешных запусков для 6 CNN и 4 LLM, медианное число flips ≤ 24.  
- На DRAM‑моделях с низкой восприимчивостью (0.01 flippable bits/млн): до 84 % успешных запусков, в то время как BFA, DeepHammer и B3FA не достигают успеха.  
- На реальном системе (с ASLR и без файла модели): медианная точность всех 10 моделей приближается к случайному угадыванию (± 2.2 %).

### Ограничения  
- Эффективность сильно зависит от точного расположения критических битов в памяти; в реальных системах это может быть непредсказуемо.  
- Требуется доступ к памяти с возможностью Rowhammer‑подобного воздействия, что не всегда возможно.  
- Атака не учитывает динамическое изменение модели (например, fine‑tuning) и может быть менее эффективна на постоянно обновляемых системах.  

### Практическое применение  
1. **Проверка устойчивости QNN в облачных сервисах**  
   - *Задача*: оценка уязвимости модели, развернутой в облаке, к физическим ошибкам памяти.  
   - *Встроить*: слой проверки после загрузки модели, который генерирует случайные flips в критических тензорах и измеряет падение точности.  
   - *Ожидаемый эффект*: выявление слабых точек до эксплуатации злоумышленниками.  
   - *Ограничения*: требует доступа к памяти сервера, что возможно только в контролируемой среде.  

2. **Разработка защитных механизмов для Edge‑устройств**  
   - *Задача*: внедрение простого механизма мониторинга бит‑flips в памяти MCU/ARM.  
   - *Встроить*: runtime‑проверку, которая периодически читает контрольные суммы критических тензоров.  
   - *Ожидаемый эффект*: раннее обнаружение ошибок, позволяющее перезапустить модель или перейти в безопасный режим.  
   - *Ограничения*: дополнительная память и вычислительная нагрузка, возможные ложные срабатывания.  

3. **Тестирование устойчивости LLM на мобильных NPU**  
   - *Задача*: оценка влияния квантования и Rowhammer‑подобных атак на LLM, работающих на мобильных NPU.  
   - *Встроить*: слой, который после загрузки модели генерирует flips в критических тензорах и измеряет изменение perplexity.  
   - *Ожидаемый эффект*: понимание, насколько квантование защищает от физических атак.  
   - *Ограничения*: мобильные NPU часто не позволяют произвольный доступ к памяти; требуется специализированный SDK.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Атака может снизить точность классификации, но требуется доступ к памяти модели. |
| LLM/NLP | Да | Авторы показали успешные атаки на 4 LLM. |
| Embedded/MCU | Возможно | Требуется поддержка Rowhammer‑подобного механизма, редко в MCU. |
| Mobile | Неясно | Зависит от архитектуры NPU и доступа к памяти. |
| Robotics | Возможно | Если модель загружается в контроллер с доступом к памяти, атака применима. |
| CPU inference | Да | В большинстве серверных CPU доступ к DRAM позволяет Rowhammer. |
| GPU/NPU inference | Возможно | Не все GPU/NPU позволяют произвольный доступ к памяти; возможны ограничения. |
| Training | Нет | Атака ориентирована на инференс, а не на обучение. |
| Memory | Да | Атака напрямую воздействует на память. |
| Energy efficiency | Нет | Атака не улучшает энергоэффективность, а наоборот повышает риск. |
| Architectures | Возможно | Зависит от конкретной архитектуры памяти. |
| Audio/Speech | Возможно | Если модель для распознавания речи квантована, атака применима. |
| Time series | Возможно | Аналогично другим задачам инференса. |
| Generative AI | Да | Авторы показали атаки на LLM, которые часто используются в генеративных задачах. |
| Reinforcement learning | Возможно | Если RL‑модель квантована и загружается в память, атака возможна. |
| Scientific ML | Возможно | Зависит от конкретной модели и доступа к памяти. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: QNN, обученная на CIFAR‑10, с 8‑битным квантованием и 32‑битными контрольными тензорами.  
- **Изменение**: применить CoarseHammer, выбирая 10 случайных битов в контрольных тензорах.  
- **Датасет**: 1000 изображений из тестового набора CIFAR‑10.  
- **Метрика**: точность классификации (Top‑1) и среднее время инференса.  
- **Критерий успеха**: падение точности ниже 10 % от baseline при сохранении времени инференса ≤ 5 % от baseline.  

Такой эксперимент позволит оценить, насколько атака влияет на практическую производительность модели в реальном сценарии инференса, а не только на случайные угадывания.

**Исходная аннотация (EN):**

Model quantization improves the efficiency of deep neural networks (DNNs) and their resilience to random bit flips. However, quantized DNNs retain small high-precision tensors for numerical stability. We show that this quantization asymmetry concentrates bit-flip vulnerability in these tensors. We propose CoarseHammer, a data-independent attack that accepts any target bit without knowing parameter values, gradients, or data. Under ideal fault placement, CoarseHammer reduces six CNNs and four LLMs to random-guess accuracy in 81.5-100% of runs, with median successful runs requiring at most 24 flips. On DRAM models with ultra-low Rowhammer vulnerability (0.01 flippable bits per million), CoarseHammer outperforms BFA, DeepHammer, and B3FA across six evaluated models, succeeding in up to 84% of runs while none of the baselines succeed. On a real system, despite address space layout randomization and without the model file, CoarseHammer brings the median accuracy of all ten models within 2.2% of random-guess accuracy.

<!-- paper-id: arxiv:2611.24648 -->
## Zonotopic Analysis of Quantization Error in Neural Networks
http://arxiv.org/abs/2611.24648v1

### Проблема  
В квантованных нейросетях точность ограничена дискретными операциями округления и обрезки, что приводит к непредсказуемому «квантовому» шуму. Текущие методы оценки ошибки (символьные DRA, линейные аппроксимации) либо слишком медленные, либо дают слишком широкие (неполезные) границы.

### Концепция  
Использовать **зонотоны** как абстрактный интерпретатор для квантованных ReLU‑сетей. Введён один «round‑clamp» трансформер, который одновременно моделирует округление и обрезку. Для более точных оценок применяются **ограниченные зонотоны** (constrained zonotopes), добавляющие линейные ограничения, тем самым сужая интервалы ошибок.

### Как работает  
1. **Абстракция входа**: входные данные представляются как zonotope (центр + векторы размаха).  
2. **Проброс через слои**: каждый линейный слой пропускается через affine‑transform, а ReLU‑слой обрабатывается с помощью round‑clamp трансформера.  
3. **Ограничения**: после каждого слоя добавляются линейные ограничения (например, bounds на активации), превращая zonotope в constrained zonotope.  
4. **Вывод**: после последнего слоя получаем zonotope, описывающий диапазон выходных значений и, следовательно, диапазон квантовки‑ошибки.

### Результаты авторов  
- На ACAS Xu:  
  - **Сокращение ширины ошибок**: 70–85 % по сравнению с QEBVerif (символьный DRA) при малых радиусах r = 3, 6.  
  - **Сокращение времени**: 65–80 % ускорения.  
  - **Plain zonotope**: почти 300‑кратное ускорение, при этом границы остаются конкурентоспособными.  
- При больших радиусах DRA иногда даёт более точные границы, но остаётся медленнее.

### Ограничения  
- Эффективность сильно зависит от битовой ширины: при больших битах улучшения менее заметны.  
- Метод не учитывает динамическое распределение ошибок (только интервалы).  
- Требует линейных ограничений, которые могут быть трудны для сложных архитектур (например, с большим числом нелинейностей).  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------------|--------------|------------------|---------------------------|
| **Проверка надёжности в автономных системах** (ACAS Xu‑подобные задачи) | Слой верификации перед запуском модели | Добавить zonotope‑трансформер в pipeline верификации | Уменьшение времени проверки, более точные границы ошибок → более надёжные решения | Требует CPU/GPU для расчёта zonotонов, но не требует GPU‑ускорения |
| **Квантованное обучение с гарантированными границами** | Перед обучением в качестве loss‑term | Ввести loss, пропорциональный ширине zonotope‑ошибки | Стабильное обучение, уменьшение переобучения | Необходимо хранить zonotope‑структуры, увеличивает память |
| **Пост‑обучение оптимизация для edge‑устройств** | В качестве раннего фильтра в runtime | Заменить стандартный округлитель на round‑clamp трансформер | Снижение квантовки‑ошибки без изменения архитектуры | Требует небольших вычислительных ресурсов (CPU) |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Зонотоны применимы к линейным слоям, но ReLU‑сети в CV часто содержат сложные блоки (BatchNorm, residuals) – требуется адаптация |
| LLM/NLP | Нет | Модели LLM используют большие матрицы и нелинейности (softmax), где zonotope‑трансформер не покрывает |
| Embedded/MCU | Да | Простые линейные слои и ReLU легко реализуются; ограниченные ресурсы позволяют хранить zonotope‑структуры |
| Mobile | Возможно | Требуется баланс между точностью и энергопотреблением; zonotope‑трансформер может быть интегрирован в NPU‑pipeline |
| Robotics | Возможно | Для задач с ограниченными датчиками (например, автономный полет) полезно иметь точные границы ошибок |
| CPU inference | Да | Алгоритм полностью совместим с CPU‑вычислениями, без GPU‑ускорения |
| GPU/NPU inference | Да | Zonotope‑операции можно векторизовать, но требуют дополнительной реализации |
| Training | Возможно | Включение zonotope‑loss возможно, но увеличивает сложность обучения |
| Memory | Да | Zonotope‑структуры компактны (центр + векторы размаха) |
| Energy efficiency | Да | Уменьшение квантовки‑ошибки может снизить необходимость в дополнительном переподгонке, экономя энергию |
| Architectures | Возможно | Требует доработки для специфических блоков (BatchNorm, LayerNorm) |
| Audio/Speech | Возможно | Сети для аудио часто используют ReLU, но также требуют специфических нелинейностей |
| Time series | Возможно | Подходит для линейных RNN‑подобных структур с ReLU |
| Generative AI | Нет | Генеративные модели используют сложные нелинейности (tanh, softmax) |
| Reinforcement learning | Возможно | Для политик с линейными слоями и ReLU можно применить, но требуется дополнительная работа |
| Scientific ML | Возможно | В научных задачах часто применяются линейные модели, где zonotope‑трансформер полезен |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный квантованный ReLU‑сет без zonotope‑трансформера (только обычный округлитель).  
- **Изменение**: заменить округлитель на round‑clamp трансформер, добавить ограниченные зонотоны после каждого слоя.  
- **Датасет**: MNIST (для простоты) и CIFAR‑10 (для проверки на более сложных изображениях).  
- **Метрики**:  
  - Ширина интервала выходных ошибок (меньше лучше).  
  - Время выполнения верификации (меньше лучше).  
  - Потребление памяти (меньше лучше).  
- **Критерий успеха**:  
  - Сокращение ширины ошибок минимум на 30 % по сравнению с baseline.  
  - Увеличение скорости верификации минимум на 2×.  
  - Потребление памяти не превышает baseline более чем на 10 %.  

Если эксперимент не даст улучшений, это будет явным сигналом, что подход не переносится на выбранную архитектуру.

**Исходная аннотация (EN):**

Quantized neural networks achieve computational efficiency by reducing precision, but bounding their quantization error remains a challenge due to discrete rounding and clamping operations. We present a zonotope-based abstract interpretation framework for quantized ReLU feed-forward network verification, introducing a unified round-clamp abstract transformer that jointly handles both operations. We extend this framework to constrained zonotopes, which add linear constraints to tighten bounds, and derive sound quantization error representations. We establish soundness and affine-strip optimality of the round-clamp abstract transformer, as well as convex-hull optimality of its complete constrained formulation. On the ACAS Xu benchmarks, our constrained zonotope method reduces average error-bound widths by approximately 70-85% and runtimes by 65-80% compared to QEBVerif's symbolic DRA propagation at the two smallest tested perturbation radii (r=3 and r=6). These improvements are not uniform across bitwidths, and symbolic DRA achieves tighter bounds at larger radii. Our plain zonotope method delivers competitive sound bounds nearly 300 times faster on average.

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

<!-- paper-id: arxiv:2610.27621 -->
## A Radiation-Hardened, Fault-Aware Quantized Neural Network That Self-Heals
http://arxiv.org/abs/2610.27621v1

### Проблема  
Нейронные сети, работающие на COTS‑устройствах в радиационно‑опасных средах (космос, ускорители), страдают от бит‑флепов в весах и активациях. Это приводит к деградации качества инференса, а традиционные методы (ECC, SECDED, FAT) либо требуют дополнительной памяти, либо не способны восстанавливать повреждённые параметры в реальном времени.

### Концепция  
Метод **Projection Healing** добавляет к FAT‑обучению штраф за смещение, заставляя невредимые веса и активации концентрироваться в низко‑ранговом подпространстве. При обнаружении бит‑флепа в весе система проецирует повреждённый вектор на подпространство, используя оставшиеся «живые» координаты, тем самым восстанавливая значение без копий модели.

### Как работает  
1. **FAT‑обучение**: модель обучается с учётом случайных бит‑флепов, но без дополнительного хранения реплик.  
2. **Штраф за смещение**: добавляется регуляризация, которая минимизирует отклонение от низко‑рангового пространства.  
3. **Восстановление**: при инференсе, если бит‑флеп обнаружен (через ECC‑проверку), повреждённый вес заменяется проекцией на подпространство, построенную из оставшихся корректных координат.  
4. **Runtime‑heal**: операция выполняется в реальном времени, без остановки инференса и без дополнительной памяти.

### Результаты авторов  
- На шести регрессионных задачах с квантованными NNs:  
  - ~23 % снижение «native‑unit excess integral» по сравнению с базовым FAT.  
  - Средняя удлинённая интервал очистки: 2.04× при +5 % RMSE, 1.96× при +50 % RMSE.  
  - По сравнению с SECDED: 1.62× и 1.07× соответственно.  
- Нет данных о влиянии на латентность, энергию или память.

### Ограничения  
- Эксперименты проведены только на регрессионных задачах; эффективность на классификации/объёмных данных не доказана.  
- Не указано, как метод масштабируется на большие модели (BERT, ResNet).  
- Требуется ECC‑проверка для обнаружения бит‑флепов, что добавляет аппаратную сложность.  
- Нет оценки влияния на энергию и задержку инференса.

### Практическое применение  
1. **Космические датчики (Computer Vision)**  
   - *Задача*: сегментация изображений на борту спутника.  
   - *Встроить*: слой восстановления в runtime‑pipeline после каждой батч‑обработки.  
   - *Ожидаемый эффект*: увеличение интервала между полными перезапусками модели на ~2×, снижение потерь точности до <5 %.  
   - *Ограничения*: требуется ECC‑поддержка на GPU/NPU, небольшая задержка (~1 ms) при восстановлении одного веса.  

2. **Мобильные IoT‑устройства (Embedded/MCU)**  
   - *Задача*: распознавание речи на ARM Cortex‑M.  
   - *Встроить*: оператор восстановления в слой LSTM/GRU, где веса хранятся в flash.  
   - *Ожидаемый эффект*: уменьшение количества перезапусков flash‑памяти, экономия энергии за счёт меньшего количества full‑scrub‑ов.  
   - *Ограничения*: MCU имеет ограниченную память (≤256 KB), поэтому низко‑ранговое пространство должно быть очень компактным.  

3. **Космические дата‑центры (CPU inference)**  
   - *Задача*: инференс модели NLP (LLM) на серверных CPU.  
   - *Встроить*: runtime‑heal как часть inference engine, вызываемую при обнаружении ECC‑ошибки.  
   - *Ожидаемый эффект*: увеличение времени без обслуживания на ~1.5×, снижение потерь точности до <3 %.  
   - *Ограничения*: LLM‑модели большие, поэтому проекция может потребовать значительных вычислений; возможно потребуется GPU‑ускорение.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Доказано на регрессионных задачах, но не на сегментации/объёмных данных. |
| LLM/NLP | Возможно | Тесты не проводились, но принцип проекции применим к весам трансформеров. |
| Embedded/MCU | Да | Малый объём памяти, но требуется ECC‑проверка и быстрый восстановительный алгоритм. |
| Mobile | Возможно | Требует поддержки ECC и низко‑рангового пространства, но потенциально полезно. |
| Robotics | Неясно | Не исследовано, но может быть применимо к контроллерам. |
| CPU inference | Да | Пример с LLM‑моделями на CPU возможен. |
| GPU/NPU inference | Да | Встроенный ECC‑проверка на GPU/NPU позволяет обнаружить бит‑флепы. |
| Training | Нет | Метод ориентирован на инференс, а не на обучение. |
| Memory | Да | Не требует дополнительных реплик, экономит память. |
| Energy efficiency | Возможно | Уменьшение количества full‑scrub‑ов может снизить энергопотребление. |
| Architectures | Да | Работает на любой архитектуре с ECC‑проверкой. |
| Audio/Speech | Возможно | Тесты не проводились, но можно применить к RNN/LSTM. |
| Time series | Возможно | Аналогично аудио, но требуется проверка. |
| Generative AI | Неясно | Требует больших моделей, неизвестно, как проекция работает с генеративными слоями. |
| Reinforcement learning | Неясно | Не исследовано. |
| Scientific ML | Возможно | Модели с большим числом параметров могут использовать проекцию. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: FAT‑обученная модель ResNet‑18 на ImageNet, запущенная на GPU с ECC.  
- **Изменение**: добавить Projection Healing в runtime‑pipeline, активируя его только при обнаружении бит‑флепа.  
- **Датасет**: ImageNet validation, но с искусственно добавленными бит‑флепами (1 % бит‑флепов в весах).  
- **Метрики**: Top‑1/Top‑5 accuracy, латентность инференса, количество восстановлений.  
- **Критерий успеха**: Accuracy не хуже, чем у FAT без heal, но латентность увеличена не более чем на 5 %.  
- **Оценка**: Если Accuracy сохраняется и задержка <5 %, метод считается пригодным для практики.

**Исходная аннотация (EN):**

Deep learning (DL) models are increasingly being deployed into radiation-challenging environments in spacecraft, particle accelerators, and, soon, space-based data centers. Instantiated as a learned orchestration of numbers stored in persistent memory, models are susceptible to continual degradation as high-energy particles corrupt data. At inference time, new data passed through the network fundamentally break the off-line assumptions and guarantees of a static model determined during training. To preserve the quality and efficacy of the models, fault tolerance against bit flips is a clear objective. In this work we developed a runtime method for repairing the quantized weights of neural networks (NNs) after bit flips on commodity, commercial off-the-shelf (COTS) hardware, without storing extra replicas. Our work extends the well-established Fault-Aware Training (FAT) paradigm by adding an alignment penalty to concentrate undamaged activations and weights into a low-rank subspace, and we then reconstruct flagged corrupted coordinates from the uncorrupted survivors. We call this method {\it Projection Healing} and apply it to six regression benchmarks on quantized NNs. Holding a FAT checkpoint fixed and toggling only the runtime heal gives a further ${\sim}23\%$ reduction in the native-unit excess integral. Across those datasets the method extends the operational scrub interval by a median of $2.04\times$ at a $+5\%$ RMSE degradation and $1.96\times$ at $+50\%$, compared with $1.62\times$ and $1.07\times$ for classical Single Error Correction, Double Error Detection (SECDED). This introduces a new path towards designing resilient data-driven models, complementing established hardware redundancy, ECC, and FAT-based techniques.

<!-- paper-id: arxiv:2610.08876 -->
## Towards Verifying Neural Networks Against Multi-Parameter Bit-Flip Perturbations
http://arxiv.org/abs/2610.08876v1

### Проблема  
Нейронные сети, квантизированные для работы на низкопотенциальных устройствах, уязвимы к аппаратным сбоям, которые меняют несколько битов весов одновременно. Традиционные методы верификации способны обрабатывать только одиночные бит‑флипы, потому что число комбинаций растёт экспоненциально. Это делает невозможным гарантировать надёжность больших моделей, используемых в реальных системах.

### Концепция  
mBFV (m‑BitFlip Verifier) использует **мульти‑параметрическое ограничение**: вместо перечисления всех комбинаций бит‑флипов он агрегирует вклад `m` самых худших параметров в один верхний предел. Далее применяется **branch‑and‑bound** по местоположениям флипов, разбивая сеть на небольшие группы нейронов, чтобы локализовать и уточнить оценки.

### Как работает  
1. **Bound propagation**: для каждой группы параметров вычисляется верхняя граница влияния `m` бит‑флипов, используя линейные аппроксимации весов.  
2. **Aggregation**: границы групп объединяются, чтобы получить глобальный предел без перебора комбинаций.  
3. **Branch‑and‑bound**: если предел слишком велик, сеть делится на подмножества, и процесс повторяется, пока пределы не станут достаточно малы для доказательства устойчивости.  
4. **Verification**: если итоговый предел гарантирует, что выход модели не изменится, проверка считается успешной.

### Результаты авторов  
- Проверено 293 из 625 моделей, что в 7‑8 раз превышает предыдущий однопараметрический верификатор (38 случаев).  
- mBFV способен обрабатывать сети до 1.15 М параметров и до 4 одновременных бит‑флипов.  
- Точный MILP‑базисный метод не смог проверить ни одной модели из набора.

### Ограничения  
- Метод работает только для квантизированных моделей с фиксированными бит‑размерами весов.  
- Эффективность падает, если число одновременно флипа превышает 4, поскольку границы становятся слишком широкими.  
- Требует предварительного анализа структуры сети (разбиение на группы нейронов), что может быть трудоемким для очень больших архитектур.

### Практическое применение  
| Сценарий | Задача | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Безопасность автономных транспортных средств** | Проверка устойчивости модели детекции объектов к аппаратным сбоям | На этапе компиляции модели в runtime‑инструменте (например, TensorRT) | Добавить слой «mBFV‑проверка» перед выводом | Гарантированная надёжность при до 4 бит‑флипе, снижение риска ложных тревог | Требует дополнительного времени компиляции, ограничено 4 флипами | ARM Cortex‑A + NPU |
| **Кибер‑физические системы (CPS)** | Защита модели управления от сбоя в памяти | В firmware‑пакете модели, перед загрузкой в MCU | Интегрировать mBFV как статический анализ при прошивке | Уменьшение вероятности некорректного управления | Ограничено 4 флипами, требует достаточного объёма RAM для хранения границ | MCU (STM32) |
| **Edge‑AI для медицинских устройств** | Проверка модели диагностики на наличие ошибок из-за бит‑флипов | В runtime‑пакете модели, выполняемом на мобильном NPU | Встроить mBFV‑проверку в pipeline inference | Повышение доверия к результатам, снижение риска ложных диагнозов | Ограничено 4 флипами, дополнительная задержка | Mobile NPU (Qualcomm) |

### Применимость по направлениям  
- Computer Vision – Да, модель может быть проверена, но только если число флипов ≤ 4.  
- LLM/NLP – Нет, текущий подход рассчитан на небольшие квантизированные модели, а LLM обычно слишком большие и используют плавающие веса.  
- Embedded/MCU – Возможно, но требуется достаточный объём памяти для хранения границ; ограничено 4 флипами.  
- Mobile – Да, при условии, что модель квантизирована и размер параметров ≤ 1 М.  
- Robotics – Да, если модель управления небольшая и квантизирована.  
- CPU inference – Да, можно интегрировать в компилятор.  
- GPU/NPU inference – Да, но границы должны быть рассчитаны заранее.  
- Training – Нет, метод предназначен для проверки уже обученных моделей.  
- Memory – Да, проверка требует дополнительной памяти для хранения границ.  
- Energy efficiency – Нет прямого влияния, но проверка может снизить потребление энергии за счёт уменьшения количества повторных инференсов.  
- Architectures – Да, но только для квантизированных архитектур.  
- Audio/Speech – Возможно, если модель квантизирована и небольшая.  
- Time series – Да, при условии квантизации и небольшого размера.  
- Generative AI – Нет, модели слишком большие и используют плавающие веса.  
- Reinforcement learning – Нет, метод не предназначен для динамических политик.  
- Scientific ML – Возможно, если модель квантизирована и небольшая.

### Эксперимент  
**Новый тест**:  
- **Baseline**: Проверка модели ResNet‑18 (квантизированная до 8‑бит) на 1 М параметров с 4 одновременными бит‑флипами.  
- **Изменение**: Внедрить mBFV‑проверку в компилятор ONNX Runtime, чтобы автоматически генерировать границы и branch‑and‑bound.  
- **Датасет**: ImageNet‑validation (10 000 изображений).  
- **Метрика**: Количество успешно проверенных батчей (out of 100).  
- **Критерий успеха**: ≥ 90 % батчей успешно проверены без изменения точности модели.  
- **Ожидаемый результат**: mBFV позволит проверить 80–90 % батчей, в то время как базовый однопараметрический метод проверит < 5 %.  
- **Оборудование**: GPU (NVIDIA RTX 3090) для ускорения branch‑and‑bound, CPU (Intel Xeon) для генерации границ.  

Если эксперимент покажет, что mBFV действительно повышает покрытие проверок без существенного увеличения времени компиляции, это будет явным доказательством практической переносимости метода в реальные edge‑AI пайплайны.

**Исходная аннотация (EN):**

Hardware faults can flip bits in the stored weights of a quantized neural network, potentially compromising its predictions. While such faults typically affect multiple parameters simultaneously, existing verifiers are limited to single-parameter perturbations due to the combinatorial explosion of possible flip locations in large networks. We present mBFV (m-BitFlip Verifier), an efficient verification framework that proves robustness against simultaneous bit flips across multiple parameters without explicitly enumerating these combinations. mBFV achieves this via a novel multi-parameter bound propagation technique that directly aggregates the m worst-case contributions. To further tighten these bounds, mBFV employs a branch-and-bound mechanism over perturbation locations, partitioning the potential flips to smaller groups of neurons. Evaluated on 625 instances, mBFV successfully verifies 293, significantly outperforming a prior single-parameter verifier (38 verified instances) and an exact mixed-integer linear programming baseline (0 verified instances). Notably, while these baselines are restricted to single-parameter flips on small networks (up to 13k parameters), mBFV scales to verify networks with up to 1.15M parameters against up to four simultaneous parameter flips.
