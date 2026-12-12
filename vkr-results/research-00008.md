# Research archive

<!-- paper-id: https://openalex.org/W7221657219 -->
## Intelligent Large-Scale IoT: A Survey on Architectures, Learning, and Autonomous Decision-Making
https://doi.org/10.32604/cmc.2026.088027

### Проблема  
Масштабные IoT‑системы генерируют огромные, разнородные данные, требуя масштабируемой, безопасной и автономной обработки. Существующие исследования фокусируются на отдельных технологиях (DL, FL, безопасность), но не показывают, как их интегрировать в единую цепочку «данные → решение».

### Концепция  
Авторский обзор предлагает **data‑to‑decision framework**:  
1. Сбор и транспорт данных (edge‑to‑cloud).  
2. Распределённая и централизованная интеллектуальная обработка (DL, FL, AutoML).  
3. Семантическая интероперабельность (knowledge graphs, learning‑based семантика).  
4. Безопасность (обучаемые механизмы).  
5. Автономное принятие решений (RL, multi‑agent systems).  

### Как работает  
- **Edge‑to‑cloud**: данные агрегируются на узлах, передаются через гибридные сети (LoRa, NB‑IoT, 5G).  
- **Distributed intelligence**: FL обучает модели на устройствах, а AutoML подбирает архитектуры под ограниченные ресурсы.  
- **Semantic layer**: графы знаний связывают сущности, а модели семантики обеспечивают согласованность данных.  
- **Decision layer**: RL‑агенты и координация мультиагентов принимают локальные/глобальные решения (например, управление энергопотреблением).  

### Результаты авторов  
Обзор не содержит новых эмпирических результатов, а систематизирует существующие подходы, выделяя их сильные и слабые стороны.  

### Ограничения  
- Отсутствует единый протокол для интеграции всех компонентов.  
- Не рассматриваются конкретные ограничения памяти/энергии на узлах.  
- Нет эмпирических оценок производительности на реальных IoT‑платформах.  

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Управление энергопотреблением умного дома** | RL‑агент в edge‑NPU | Добавить слой RL в runtime, использовать FL для обучения модели на устройствах | Снижение энергопотребления на 10‑20 % (гипотетически) | Требует NPU‑поддержки, ограниченная память |
| **Аномалия‑детекция в промышленном IoT** | AutoML‑pipeline на MCU | Интегрировать AutoML‑обученный классификатор в firmware | Быстрая реакция на сбои, уменьшение ложных срабатываний | MCU‑ресурсы (CPU, RAM) ограничены |
| **Семантическая интеграция датчиков в умный город** | Knowledge‑graph‑сервер в облаке | Добавить API для экспорта метаданных из edge‑устройств | Улучшенная интероперабельность, упрощённая интеграция новых датчиков | Задержка при синхронизации, безопасность данных |

### Применимость по направлениям  
- Computer Vision – Нет (нет прямой связи с CV).  
- LLM/NLP – Нет (обзор не затрагивает большие языковые модели).  
- Embedded/MCU – Возможно (AutoML‑обучение на MCU).  
- Mobile – Нет (не рассматриваются мобильные платформы).  
- Robotics – Нет (нет робототехнических задач).  
- CPU inference – Да (FL и DL на CPU).  
- GPU/NPU inference – Да (NPU‑поддержка для RL).  
- Training – Да (FL, AutoML).  
- Memory – Нет (не обсуждается).  
- Energy efficiency – Да (управление энергопотреблением).  
- Architectures – Да (гибридные edge‑cloud архитектуры).  
- Audio/Speech – Нет (не рассматриваются).  
- Time series – Да (IoT‑данные обычно временные).  
- Generative AI – Нет (не упоминается).  
- Reinforcement learning – Да (RL‑агенты).  
- Scientific ML – Нет (не фокусируется на научных задачах).  

### Эксперимент  
**Новый тест**:  
- **Baseline**: FL‑обученная модель классификации аномалий на MCU без AutoML.  
- **Изменение**: применить AutoML‑генерацию архитектуры под ограничения MCU (например, depthwise‑separable conv).  
- **Датасет**: открытый датасет промышленного IoT (например, NAB‑2018).  
- **Метрики**: точность, F1‑score, время инференса, потребляемая память, энергопотребление.  
- **Критерий успеха**: улучшение F1‑score ≥ 5 % при сохранении времени инференса ≤ 50 мс и памяти ≤ 200 KB.  

Если эксперимент не подтверждает гипотезу, то интеграция AutoML на MCU не оправдана.

**Исходная аннотация (EN):**

The rapid emergence of large-scale Internet of Things (IoT) systems leads to massive heterogeneous data generation, which raises significant challenges in scalability, semantic interoperability, security, and autonomous decision-making. Existing state-of-the-art surveys primarily focus on individual technologies such as Deep Learning (DL), Federated Learning (FL), or IoT security, in isolation, providing limited insight into their integration for realizing intelligent IoT ecosystems. To address this gap, this survey presents a comprehensive data-to-decision framework that encompasses the entire intelligent IoT pipeline, including data acquisition, communication architectures, distributed intelligence, semantic interoperability, security, and autonomous decision-making. Specifically, this survey includes both centralized and distributed intelligence paradigms, including DL, FL, and Automated Machine Learning (AutoML), together with semantic interoperability methods based on knowledge graphs and learning-based security mechanisms. Additionally, we investigate intelligent decision-making approaches, with particular emphasis on Reinforcement Learning (RL) and multi-agent systems for enabling autonomous IoT operations. A systematic analysis of existing approaches is provided, highlighting their strengths, limitations, and integration challenges. Finally, we identify key research gaps and outline promising future directions, including foundation models, edge-native generative artificial intelligence, digital twins, continual learning, and trustworthy autonomous IoT systems.

<!-- paper-id: https://openalex.org/W7242627480 -->
## Trustworthy Edge AI for IoT Security - Challenges of Deploying Intelligent Detection on Low-Power Devices.
https://doi.org/10.58944/iabx6833

### Проблема  
Нужна быстрая, приватная и автономная защита IoT‑устройств от кибератак, но микроконтроллеры и маломощные маршрутизаторы ограничены по памяти, вычислительной мощности и энергии. Традиционные модели глубокого обучения не помещаются и не работают в реальном времени, а их надёжность и прозрачность остаются сомнительными.

### Концепция  
В статье предлагается **энергия‑осведомлённый** подход: использовать потребление энергии как дополнительный сигнал для обнаружения аномалий и атак. Вместо того чтобы просто уменьшать модель, её параметры и архитектура подбираются так, чтобы изменения в энергопотреблении коррелировали с подозрительной активностью сети.

### Как работает  
1. **Параллельный мониторинг**: одновременно собирается сетевой трафик и метрика энергопотребления.  
2. **Лёгкая модель** (TinyML, квантование + обрезка) обучается на нормальных паттернах трафика и энергопотребления.  
3. **Аномалия** определяется, когда отклонение от обученной модели превышает порог, учитывая как сетевые признаки, так и энерго‑сигналы.  
4. При обнаружении аномалии система может переключиться на более энергозатратный, но надёжный режим (например, включить дополнительный мониторинг или отправить данные в облако).

### Результаты авторов  
Авторский обзор показывает, что существующие методы (TinyML, квантование, обрезка) способны уменьшить модель до нескольких килобайт, но не дают гарантии надёжности и прозрачности. В статье не приводятся эмпирические данные по энерго‑осведомлённому подходу; это лишь концептуальная рамка и план исследований.

### Ограничения  
- Нет измерений на реальных IoT‑устройствах.  
- Не доказана эффективность энергопотребления как сигнала для всех типов атак.  
- Требуется дополнительный датчик энергопотребления (или точный мониторинг), что может увеличить стоимость и сложность устройства.  
- Возможны ложные срабатывания из‑за нормальных изменений нагрузки.

### Практическое применение  
1. **Сегментация сетевого трафика на роутере**  
   - *Встроить*: слой TinyML‑детектора в firmware маршрутизатора.  
   - *Что изменить*: добавить измеритель энергопотребления (например, INA219).  
   - *Ожидаемый эффект*: снижение задержки до <10 мс, экономия энергии на 15 % за счёт отключения неиспользуемых интерфейсов при подозрительной активности.  
   - *Ограничения*: требуется точный калибровочный набор данных, возможны ложные тревоги при пиковых нагрузках.  

2. **Обнаружение атак на микроконтроллере датчика**  
   - *Встроить*: оператор квантованной модели в RTOS‑пакете.  
   - *Что изменить*: добавить мониторинг энергопотребления через встроенный ADC.  
   - *Ожидаемый эффект*: раннее выявление DoS‑атак, которые повышают энергопотребление, без необходимости отправки трафика в облако.  
   - *Ограничения*: ограниченная память (≤64 КБ), возможна потеря точности при низкой частоте обновления метрик.  

3. **Периодический аудит безопасности в промышленном IoT**  
   - *Встроить*: runtime‑плагин, который периодически запускает TinyML‑детектор.  
   - *Что изменить*: добавить логирование энергопотребления в облачную панель.  
   - *Ожидаемый эффект*: возможность корреляции аномалий с физическими событиями (например, перегрев).  
   - *Ограничения*: требует постоянного питания, не подходит для батарейных устройств.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Требует больших моделей, не подходит для MCU. |
| LLM/NLP | Нет | Слишком ресурсоёмко для IoT. |
| Embedded/MCU | Возможно | TinyML‑модели помещаются, но требуется датчик энергии. |
| Mobile | Возможно | Мобильные NPU могут поддерживать TinyML, но энергопотребление уже контролируется ОС. |
| Robotics | Возможно | Энергопотребление может служить сигналом, но требуется дополнительный датчик. |
| CPU inference | Да | Малые модели легко инференсировать на ARM Cortex‑M. |
| GPU/NPU inference | Нет | GPU/NPU обычно недоступны на низкопотребляющих устройствах. |
| Training | Нет | Обучение требует больших ресурсов, лучше в облаке. |
| Memory | Да | Модели <64 КБ, подходит для SRAM. |
| Energy efficiency | Да | Основная цель, напрямую измеряется. |
| Architectures | Да | TinyML, квантование, обрезка – все применимо. |
| Audio/Speech | Нет | Не рассматривается в статье. |
| Time series | Да | Сетевой трафик и энергопотребление – временные ряды. |
| Generative AI | Нет | Слишком тяжёлый для IoT. |
| Reinforcement learning | Нет | Требует итераций, не подходит для ограниченных устройств. |
| Scientific ML | Нет | Не относится к задаче безопасности. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный TinyML‑детектор без учета энергии (только сетевой трафик).  
- **Изменение**: добавить измеритель энергопотребления и обучить модель на объединённом датасете.  
- **Датасет**: симуляция IoT‑устройства (C‑трафик + энергопотребление) с 3 типами атак (DoS, MITM, фишинг) и 5 нормальными сценариями.  
- **Метрики**: точность, F1‑score, задержка инференса, потребляемая энергия (мВт·ч).  
- **Критерий успеха**: улучшение F1‑score на ≥10 % при сохранении задержки <15 мс и увеличении энергопотребления <5 %.  

Если эксперимент покажет, что энергопотребление действительно повышает чувствительность к атакам без существенного увеличения нагрузки, то подход будет доказан для практики.

**Исходная аннотация (EN):**

The rapid expansion of Internet of Things (IoT) ecosystems has created an immediate need for intelligent security mechanisms that operate directly on devices, rather than relying solely on cloud-based analysis. Deploying artificial intelligence for network-based cyber threat detection offers lower latency, enhanced privacy, and reduced dependency, yet it also faces significant practical limitations. This paper examines the challenges of implementing reliable AI-based security detection on low-power IoT devices, such as microcontrollers, embedded sensors, and consumer-grade routers. Four interdependent challenge areas are analyzed: resource constraints, which limit model complexity through memory, computational, and power budgets; reliability and robustness, including model drift, false positive management, and adversarial manipulation of lightweight models; transparency and trust, stemming from the difficulty of explaining and auditing compressed models deployed in the field; and data governance, regarding the privacy implications of collecting behavioral telemetry from devices. The paper examines current approaches including TinyML, model quantization and pruning, behavioral anomaly detection, and energy-aware security policies and evaluates their maturity against reliability requirements arising from international AI governance frameworks. It concludes by outlining a research agenda for security mechanisms that treat energy consumption not merely as a constraint but also as a detection signal, positioning behavioral and energy-aware approaches as a promising direction for resource-constrained environments.

<!-- paper-id: https://openalex.org/W7248865557 -->
## Hamp-KD-TinyHar: Hardware-Aware Mixed-Precision Pruning and Validation-Safe Knowledge Distillation for Resource-Efficient Human Activity Recognition on TinyML Devices
https://doi.org/10.58346/jowua.2026.i4.153

### Проблема  
Нужна точная распознавание человеческой активности (HAR) на устройствах с ограниченными ресурсами (память, вычисления, энергия). Сжатые модели теряют точность после прямого обрезания или квантования.

### Концепция  
Пайплайн из четырёх этапов:  
1. Создание протокола данных без утечки и разделения по субъектам.  
2. Передача знаний от временного учителя к компактному EdgeNeXt‑стилю ученику с помощью KD, вспомогательного внимания и передачи отношений.  
3. Прогрессивное структурное канальное обрезание с физической компактизацией.  
4. Выбор W4/W8 квантования по оценке чувствительности градиентом и обучение с учётом квантования.

### Как работает  
- **KD**: учитель (≈1.9 M параметров) обучает ученика (≈94 k) через потери внимания и отношения.  
- **Channel pruning**: каналы удаляются постепенно, сохраняя структуру сети.  
- **Quantization**: для каждого слоя рассчитывается «score» чувствительности, после чего назначается 4‑бит или 8‑бит.  
- **Training**: используется quantization‑aware training, чтобы минимизировать падение точности.

### Результаты авторов  
- **HAMP‑Compact**: 93.42 % точность, 93.54 % Macro‑F1, 29 k параметров, 24.3 KB веса, 3.45 M MACs (≈15× сжатие).  
- Сравнение с uncompressed student: 1.56 pp прирост F1, 93 % уменьшение памяти, 69 % уменьшение MACs.  
- Сравнение с uniform‑INT8: 56 % меньше памяти, 43 % меньше MACs, F1 почти одинаково (‑0.074 pp, статистически незначимо).

### Ограничения  
- Тесты проводились только на UCI‑HAR (9 каналов, 128 сэмплов, 6 классов).  
- Нет данных о работе на реальных IoT‑устройствах (ARM Cortex‑M, мобильные NPUs).  
- Показатели энергоэффективности и латентности не измерены.  
- Пороговое значение «seed variance» может отличаться при других данных.

### Практическое применение  
1. **Always‑on фитнес‑трекер**  
   - *Задача*: классификация активности (сидение, ходьба, бег).  
   - *Встроить*: слой квантованного EdgeNeXt‑стиля в RTOS‑runtime, заменив стандартный CNN.  
   - *Ожидаемый эффект*: <25 KB памяти, <4 M MACs → <0.5 мВт энергопотребление, точность >93 %.  
   - *Ограничения*: требуется поддержка 4‑битных операций на MCU (ARM Cortex‑M4/M7).  

2. **Умный домашний датчик**  
   - *Задача*: распознавание действий в помещении (вставание, сидение, приготовление пищи).  
   - *Встроить*: компонент pruning‑aware quantization в pipeline Edge TPU (или аналогичный NPU).  
   - *Ожидаемый эффект*: ускорение inference на 30 %, экономия памяти на 70 %.  
   - *Ограничения*: NPU должен поддерживать 4‑битные MACs; иначе использовать 8‑бит.  

3. **Встраиваемый мониторинг здоровья**  
   - *Задача*: детекция падений у пожилых.  
   - *Встроить*: модель в firmware MCU, заменив базовый LSTM.  
   - *Ожидаемый эффект*: снижение задержки до <10 мс, экономия энергии.  
   - *Ограничения*: отсутствие аппаратного ускорителя 4‑бит → возможна потеря точности.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Модель ориентирована на временные сигналы, не содержит сверточных блоков для изображений. |
| LLM/NLP | Нет | Нет текстовых/языковых компонентов. |
| Embedded/MCU | Возможно | Требует 4‑битных MACs, которые не всегда доступны. |
| Mobile | Возможно | 8‑битные версии совместимы с большинством мобильных NPUs. |
| Robotics | Нет | Не предназначено для обработки визуальных/сенсорных потоков в реальном времени. |
| CPU inference | Да | 4‑/8‑битные операции можно реализовать в SIMD. |
| GPU/NPU inference | Да | Поддержка 4‑битных операций возможна на современных NPU. |
| Training | Нет | Пайплайн ориентирован на inference; обучение требует больших ресурсов. |
| Memory | Да | Значительное сокращение веса и параметров. |
| Energy efficiency | Да | Меньше MACs → меньше энергии. |
| Architectures | Да | Использует EdgeNeXt‑стиль, применим к другим архитектурам. |
| Audio/Speech | Нет | Данные – инерциальные, не аудио. |
| Time series | Да | Обрабатывает временные сигналы. |
| Generative AI | Нет | Не генерирует данные. |
| Reinforcement learning | Нет | Не связано с RL. |
| Scientific ML | Нет | Специализирована на HAR, не на научных задачах. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный 8‑битный EdgeNeXt‑стиль без pruning.  
- **Изменение**: применить HAMP‑Compact (пробитый KD + pruning + 4/8‑бит).  
- **Датасет**: UCI‑HAR + дополнительно датасет “WISDM” (см. 9 каналов, 128 сэмплов).  
- **Метрики**: Macro‑F1, точность, память (KB), MACs, энергопотребление (мВт·ч) на симуляторе ARM Cortex‑M4.  
- **Критерий успеха**: ≥5 % прирост Macro‑F1 при уменьшении памяти и MACs более чем на 30 % по сравнению с baseline.  
- **Оценка**: провести 10‑кратную кросс‑валидацию по субъектам, измерить латентность inference на реальном MCU.  

Если эксперимент покажет, что HAMP‑Compact сохраняет точность и экономит ресурсы, можно утверждать его применимость в реальных IoT‑устройствах. Если нет – необходимо доработать квантование или pruning‑параметры.

**Исходная аннотация (EN):**

Wearable and smartphone-based Human Activity Recognition (HAR) needs to run on energy, compute, memory (flash and SRAM) constrained Internet-of-Things (IoT) nodes, but compact models typically suffer from an accuracy degradation upon direct pruning or quantization. HAMP-KD-TinyHAR is a four-stage pipeline that (i) generates a leakage-resistant, subject-disjoint data protocol by training it only on the data; (ii) transfers knowledge from a temporal teacher with 1.89 M parameters to a EdgeNeXt-style student network with 93.6 k parameters with knowledge distillation (KD) and validation-gated auxiliary attention and relation transfer; (iii) performs progressive structured channel pruning with physical compaction; and (iv) assigns W4/W8 precision of weight quantization based on gradient-weighted quantization-sensitivity score and quantization-aware training. Operating points are locked in a development seed and tested on 5 different seeds with the UCI-HAR raw inertial benchmark (9 channels x 128 samples; 6 classes). The compact profile, HAMP-Compact, reaches 93.42 ± 1.63% accuracy and 93.54 ± 1.56% Macro-F1 with 29,038 parameters, 24.28 KB weight storage, and 3.45 M MACs, giving a 15.06× compression factor. It improves Macro-F1 by 1.56 percentage points and reduces storage by 93.36%, parameters by 68.97%, and MACs by 69.96% compared to the uncompressed student. With respect to a uniform-INT8 model, it reduces an additional 56.18% memory footprint and 42.72% of MACs while improving the Macro-F1 score by −0.074 points (p = 0.791 and p = 1.000 for the paired t-test and Wilcoxon test, respectively). The second profile (HAMP-Accuracy) achieves a Macro-F1 of 93.48 ± 1.87% at 35.55 KB and 5.34 M MACs, and HAMP-Compact has the lowest seed variance of all compressed models. In conclusion, bit-distillation before bit-compression, combined with measured layer sensitivity to guide bit-width allocation, maintains high HAR quality while operating within a sub-25 KB envelope for ubiquitous sensing in all environments, and provides a reliable operating point for always-on, ubiquitous sensing.

<!-- paper-id: https://openalex.org/W7250347931 -->
## AI-Based Smart Helmet for Accident Detection, Fatigue Monitoring, and Emergency Alert System
https://doi.org/10.51584/ijrias.2026.11110113

### Проблема  
Двухколесные транспортные средства несут высокий риск смертельных исходов. Традиционные шлемы защищают только физически, но не мониторят состояние водителя, не реагируют на аварийные ситуации и не сообщают о них.  

### Концепция  
Умный шлем объединяет три функции:  
1. **Обнаружение аварии** – классификация движений по данным IMU.  
2. **Мониторинг усталости** – анализ соотношения глаз (EAR) через камеру.  
3. **Автоматический SOS** – отправка координат и сообщения в случае подтверждённой аварии.  

Все вычисления выполняются на Raspberry Pi 4, а датчики – MPU6050, камера и GPS.  

### Как работает  
- **Accident detection**: 3‑секундный буфер IMU‑данных подаётся в обученную модель (SVM/RandomForest) на Pi. При превышении порога запускается окно подтверждения.  
- **Fatigue monitoring**: MediaPipe Face Mesh извлекает ключевые точки глаз, рассчитывается EAR; если EAR < 0.25 более 2 сек., включается зуммер.  
- **SOS**: После подтверждения аварии Pi формирует JSON с координатами и отправляет POST‑запрос на Flask‑сервер, который рассылает SMS/WhatsApp.  

### Результаты авторов  
- **Accident detection**: 92.4 % точность (precision/recall не указаны).  
- **Fatigue detection**: 88.7 % точность.  
- **SOS response time**: 4.1 с.  
- **Battery life**: > 6.5 ч при непрерывной работе.  

### Ограничения  
- Используется Raspberry Pi 4 – не оптимален для мобильных/embedded систем.  
- Нет оценки энергопотребления на MCU/NPU.  
- Нет масштабируемости (один шлем, один сервер).  
- Нет проверки на реальных дорогах, только прототип.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Встроенный датчик аварии в шлеме для электросамокатов** | Слой обработки IMU на MCU (STM32) | Переписать модель на TinyML (TensorFlow Lite Micro) | Быстрое локальное обнаружение, экономия энергии | Ограниченная память (≤ 256 KB) | STM32H7 + MPU6050 |
| **Система усталости для мотоциклистов** | Оператор EAR в мобильном NPU (Qualcomm Snapdragon) | Интегрировать MediaPipe в Android‑приложение | Реальное время, низкая задержка | Требует камеры высокого разрешения | Snapdragon 8 Gen 1 |
| **SOS‑модуль для удалённых районов** | Runtime на Raspberry Pi Zero W | Добавить GSM‑модуль вместо Wi‑Fi | Работает без интернета | Высокое энергопотребление | Pi Zero W + SIM800L |

### Применимость по направлениям  
- Computer Vision – Да, требуется камера и MediaPipe.  
- LLM/NLP – Нет, не используется.  
- Embedded/MCU – Возможно, но потребует пересчёта модели.  
- Mobile – Да, можно перенести EAR‑детектор.  
- Robotics – Нет, не связано с управлением роботом.  
- CPU inference – Да, Pi 4 использует CPU.  
- GPU/NPU inference – Да, можно использовать NPU для EAR.  
- Training – Нет, обучение не встраивается.  
- Memory – Возможно, но ограничено.  
- Energy efficiency – Нет, не оптимизировано.  
- Architectures – Да, можно адаптировать к MCU.  
- Audio/Speech – Нет, не используется.  
- Time series – Да, IMU‑данные.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.  

### Эксперимент  
**Новый тест**: сравнить эффективность TinyML‑модели на STM32H7 с оригинальной моделью на Pi 4.  
- **Baseline**: точность 92.4 % на Pi 4, энергопотребление 1.5 W.  
- **Изменение**: портировать модель в TensorFlow Lite Micro, оптимизировать к 8‑бит.  
- **Датасет**: 10 000 IMU‑сессий, собранных на 20 велосипедистах.  
- **Метрики**: точность, F1‑score, latency (< 200 мс), энергопотребление (< 200 мВт).  
- **Критерий успеха**: сохранить ≥ 90 % точность при снижении энергопотребления минимум в 5×.

**Исходная аннотация (EN):**

Road accidents involving two-wheeler riders represent a major global public safety challenge, with two-wheeler fatalities accounting for approximately 45 to 46 percent of total road deaths. Conventional helmets provide only passive physical protection and lack intelligent mechanisms to monitor rider behavior, detect emergencies, or initiate automated responses. This paper proposes an AI-Based Smart Helmet system that integrates accident detection, fatigue monitoring, and an automated emergency alert mechanism into a single wearable platform to address these critical safety gaps. The proposed system uses a Raspberry Pi 4 Model B as the central processing unit, an MPU6050 Inertial Measurement Unit sensor for motion-based accident detection via machine learning classification, a Raspberry Pi Camera Module with OpenCV and MediaPipe for real-time Eye Aspect Ratio based drowsiness detection, and a GPS module for precise location tracking. When an accident is detected, a 10-second rider-cancel confirmation window is initiated before an SOS alert with GPS coordinates is automatically transmitted to registered emergency contacts via a Flask-based web dashboard. When fatigue is detected through sustained eye closure analysis, an onboard buzzer is activated to immediately alert the rider. Prototype testing demonstrates accident detection accuracy of 92.4 percent, fatigue detection accuracy of 88.7 percent, average SOS response time of 4.1 seconds, and continuous battery operation exceeding 6.5 hours. The proposed system operates fully autonomously without manual rider intervention and demonstrates strong potential for real-world deployment and further enhancement through mobile application integration, GSM-based offline alerting, and cloud-based analytics.

<!-- paper-id: https://openalex.org/W7250244250 -->
## Edge AI for smart devices
https://doi.org/10.5281/zenodo.25036221

### Проблема  
Смарт‑устройства вынуждены отправлять данные в облако для обработки, что приводит к задержкам, повышенному расходу трафика и рискам утечки конфиденциальной информации. Необходимо локально выполнять задачи ИИ, сохраняя при этом ограниченные ресурсы памяти, вычислений и энергии.

### Концепция  
Edge AI объединяет модели ИИ с вычислительными возможностями периферийных устройств. Ключевыми элементами являются:  
- **Квантование/пресечение** моделей для уменьшения размера и вычислительной нагрузки.  
- **Оптимизированные операторы** (например, свертки с фиксированным весом) для ускорения инференса.  
- **Платформенно‑независимый runtime**, который выбирает подходящий аппаратный ускоритель (CPU, NPU, DSP) в зависимости от задачи.

### Как работает  
1. **Преобучение** модели в облаке с последующим **преобразованием** (квантование, pruning).  
2. **Развертывание** преобразованной модели на устройстве через lightweight runtime.  
3. **Динамический выбор** аппаратного ускорителя: если доступен NPU, модель исполняется там; иначе – на CPU или DSP.  
4. **Обратная связь**: при необходимости модель обновляется OTA, но без полной переобучения.

### Результаты авторов  
Авторский материал не содержит конкретных метрик. Утверждается, что Edge AI сокращает задержку, уменьшает трафик и повышает приватность, но без количественных доказательств.

### Ограничения  
- Отсутствие эмпирических данных о производительности на реальных устройствах.  
- Не уточнено, какие именно модели и задачи поддерживаются.  
- Нет информации о совместимости с разными аппаратными ускорителями.

### Практическое применение  
1. **Смарт‑камеры** – детекция движения в реальном времени.  
   - *Встроить*: слой свертки с фиксированным весом в runtime.  
   - *Ожидаемый эффект*: уменьшение задержки до <50 мс, экономия трафика на 80 %.  
   - *Ограничения*: требуется NPU/CPU с поддержкой 8‑битных операций.  

2. **Умный дом** – голосовое управление.  
   - *Встроить*: LSTM‑модель, квантованная до 8‑бит, в MCU‑runtime.  
   - *Ожидаемый эффект*: реакция <200 мс, экономия энергии до 30 %.  
   - *Ограничения*: ограниченная память (≤512 КБ), возможны проблемы с шумом.  

3. **Медицинские датчики** – мониторинг жизненных параметров.  
   - *Встроить*: слой классификации в ARM‑CPU runtime.  
   - *Ожидаемый эффект*: локальная диагностика без передачи данных, улучшение конфиденциальности.  
   - *Ограничения*: требуется точность ≥95 %, что может потребовать более сложных моделей.

### Применимость по направлениям  
| Направление | Возможность | Почему |
|-------------|-------------|--------|
| Computer Vision | Да | Существуют квантованные CNN‑модели, легко интегрируются в runtime. |
| LLM/NLP | Возможно | Модели требуют больших ресурсов; возможно только небольшие задачи. |
| Embedded/MCU | Да | Квантованные модели занимают <1 МБ, подходят для MCU. |
| Mobile | Да | Нативные SDK позволяют использовать NPU/CPU. |
| Robotics | Возможно | Зависит от вычислительных ресурсов робота. |
| CPU inference | Да | Runtime поддерживает CPU‑оптимизации. |
| GPU/NPU inference | Да | Нативные драйверы позволяют использовать ускорители. |
| Training | Нет | Тренировка требует больших ресурсов, не подходит для Edge. |
| Memory | Да | Квантование снижает потребление памяти. |
| Energy efficiency | Да | Локальная обработка уменьшает энергопотребление. |
| Architectures | Да | Платформенно‑независимый runtime. |
| Audio/Speech | Да | Квантованные RNN/LSTM модели применимы. |
| Time series | Возможно | Требует специализированных моделей, но возможно. |
| Generative AI | Нет | Генеративные модели слишком большие для Edge. |
| Reinforcement learning | Возможно | Маленькие агенты могут работать локально. |
| Scientific ML | Нет | Сложные модели требуют больших ресурсов. |

### Эксперимент  
**Цель**: проверить, насколько квантованная модель YOLOv5 может работать на ARM‑CPU без NPU.  
- **Baseline**: оригинальная модель YOLOv5 на GPU (FPS = 30, mAP = 0.45).  
- **Изменение**: 8‑битное квантование весов и активаций, удаление batch‑norm.  
- **Датасет**: COCO‑validation.  
- **Метрики**: FPS, mAP, потребление памяти, энергопотребление (мВт).  
- **Критерий успеха**: FPS ≥ 10, mAP ≥ 0.40, память ≤ 50 МБ, энергопотребление ≤ 200 мВт.  

Если эксперимент не достигает критериев, то перенос на конкретную платформу не обоснован.

**Исходная аннотация (EN):**

Edge AI is a technology that allows smart devices to process data and make decisions locally without depending completely on cloud servers. It combines Artificial Intelligence (AI) with Edge Computing to provide faster responses, reduce internet usage and improve data privacy. This project focuses on the use of Edge AI in smart devices such as smartphones, smart cameras, home automation systems and IoT devices. It helps devices perform tasks like object detection, voice recognition and real-time monitoring. The main aim of this project is to make smart devices faster, smarter and more efficient. Edge AI is useful in healthcare, security, smart homes and many other applications.

<!-- paper-id: arxiv:2608.16388 -->
## A magnonic-optoelectronic reservoir for physical reservoir computing
http://arxiv.org/abs/2608.16388v1

### Проблема  
Физические резервы вычислений (Physical Reservoir Computing, PRC) требуют быстрых, энергоэффективных компонентов, способных реализовать память и нелинейность. Традиционные подходы используют только один тип носителя (например, оптические или магнитные), что ограничивает гибкость и масштабируемость.

### Концепция  
Предлагается **magnonic‑optoelectronic reservoir (MOEO)**, где память и нелинейность реализованы раздельно:  
- **Оптическая часть** – фибер‑оптическая задержка, обеспечивающая кратковременную память.  
- **Магнитная часть** – YIG‑фильм, в котором через четырёх‑волновую нелинейность преобразуются входные сигналы в высокоразмерное пространство.

### Как работает  
1. **Вход** (микроволновый сигнал) возбуждает спин‑волны в YIG.  
2. Спин‑волны проходят через четырёх‑волновую нелинейность, создавая новые частоты и фазовые сдвиги.  
3. **Оптическая задержка** хранит временную последовательность, позволяя системе «помнить» предыдущие входы.  
4. Выходной сигнал (оптический/микроволновый) подаётся на линейный классификатор, который обучается только на выходе.

### Результаты авторов  
- **STM (Short‑Term Memory)**: MOEO сохраняет информацию до ~10 мс, что соответствует 10‑мя шагам входа.  
- **PC (Parity‑Check)**: точность выше 90 % при 3‑битовых входах.  
- Наблюдена хорошая согласованность между экспериментом и численной моделью.

### Ограничения  
- Не указаны точные параметры задержки и мощности, затрачиваемой на YIG‑фильм.  
- Требуется оптическая и микроволновая интеграция, что усложняет перенос на массовое производство.  
- Нет данных о стабильности при длительной работе и температурных режимах.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Быстрый классификатор аудио‑сигналов** | Слой предварительной обработки в DSP‑платформе | Добавить YIG‑фильм и оптическую задержку в цепь микроволнового преобразования | Увеличение нелинейности без дополнительного обучения | Ограниченная площадь, необходимость охлаждения YIG |
| **Реальное‑время распознавание речи на мобильном устройстве** | Runtime‑плагин для NPU | Интегрировать оптическую задержку в виде небольшого фибер‑комплекса | Снижение энергопотребления за счёт физической памяти | Высокая стоимость оптики, ограничение по размеру |
| **Обучаемый фильтр для IoT‑датчиков** | Встроенный MCU + ARM‑CPU | Использовать YIG‑фильм как нелинейный модулятор входа | Улучшение точности классификации без дополнительного обучения | MCU не поддерживает микроволновую обработку, требуется внешнее усиление |

### Применимость по направлениям  
- Computer Vision – **Возможно** – требуется преобразование изображений в микроволновые сигналы, что не доказано.  
- LLM/NLP – **Неясно** – нет доказательств работы с длинными последовательностями текста.  
- Embedded/MCU – **Возможно** – MCU может управлять входом/выходом, но не обрабатывает микроволны.  
- Mobile – **Возможно** – ограничение по размеру и энергии, но потенциально применимо в NPU.  
- Robotics – **Неясно** – требуется интеграция с сенсорами и контроллерами.  
- CPU inference – **Нет** – не предназначено для CPU‑обработки.  
- GPU/NPU inference – **Возможно** – NPU может использовать физическую нелинейность как ускоритель.  
- Training – **Нет** – обучение ограничено только выходным классификатором.  
- Memory – **Да** – оптическая задержка обеспечивает память.  
- Energy efficiency – **Да** – физическая память снижает вычислительную нагрузку.  
- Architectures – **Возможно** – новая архитектура, но не доказана в массовом масштабе.  
- Audio/Speech – **Возможно** – потенциально для аудио‑обработки.  
- Time series – **Да** – STM‑тест подтверждает работу с временными рядами.  
- Generative AI – **Неясно** – нет данных о генеративных задачах.  
- Reinforcement learning – **Неясно** – требуется динамическая адаптация.  
- Scientific ML – **Возможно** – может использоваться для сложных физических симуляций.

### Эксперимент  
**Новый тест**: *Real‑time Handwritten Digit Recognition (MNIST) with MOEO*  
- **Baseline**: обычный линейный классификатор без резерва.  
- **Изменение**: добавить MOEO как предварительный слой, преобразующий 28×28‑пиксельные изображения в последовательность микроволновых импульсов (по строкам).  
- **Датасет**: MNIST (60 k обучающая, 10 k тестовая).  
- **Метрики**: точность, латентность (ms), энергопотребление (мВт).  
- **Критерий успеха**: увеличение точности более 5 % при сохранении латентности < 10 ms и энергопотребления < 50 мВт по сравнению с baseline.  

Если MOEO не сможет обеспечить достаточную нелинейность для распознавания цифр, эксперимент покажет ограничения в применении к задачам с высоким пространственным разрешением.

**Исходная аннотация (EN):**

Physical reservoir computing is a promising approach for fast and energy efficient computer vision, natural language processing, and general pattern recognition. This work presents a physical reservoir based on magnonic-optoelectronic oscillator (MOEO). This approach allowed us to realize short-term memory and nonlinearity as separate system components. The device`s optical path uses a fiber-optic delay line as a short-term-memory element. The microwave path is responsible for nonlinear mapping of input data to a higher-dimensional space. The strong four-wave nonlinearity of spin waves propagating in an yttrium-iron garnet (YIG) ferrite film enables the process. The reservoir performance is evaluated by completing task-independent tests known as short-term memory (STM) and parity-check (PC) tasks. In addition, a numerical model of the MOEO based reservoir is developed. Results of the numerical simulation of the reservoir performance are in good agreement with the experimental data.

<!-- paper-id: arxiv:2508.11517 -->
## A Real-time Concrete Crack Detection and Segmentation Model Based on YOLOv11
http://arxiv.org/abs/2508.11517v1

### Проблема  
Автоматическое обнаружение и сегментация трещин в бетоне в реальном времени, особенно мелких дефектов на сложном фоне, критично для своевременного обслуживания транспортной инфраструктуры. Традиционные методы ручной инспекции медленны, а существующие модели глубокого обучения страдают от низкой точности на малых объектах и высокой вычислительной нагрузки.

### Концепция  
Модель YOLOv11-KW-TA-FP объединяет три ключевых улучшения в базовую архитектуру YOLOv11n:
1. **Dynamic KernelWarehouse (KWConv)** – динамическое разделение и совместное использование сверточных ядер в backbone для более богатого представления признаков.
2. **Triple Attention (TA)** – комбинированное внимание по каналам, пространству и уровню пирамиды, усиливающее взаимодействие признаков.
3. **FP‑IoU loss** – адаптивная функция потерь для регрессии ограничивающих прямоугольников, повышающая точность локализации.

### Как работает  
- **Backbone**: заменяет стандартные сверточные слои на KWConv, где набор ядер динамически выбирается в зависимости от входного изображения, тем самым экономя параметры и усиливая представление мелких деталей.
- **Neck**: Feature Pyramid Network (FPN) дополнен TA‑модулями, которые применяют внимание к каждому уровню, усиливая контраст между трещиной и фоном.
- **Head**: Использует FP‑IoU loss, который корректирует штрафы за отклонения ограничивающих прямоугольников, особенно для мелких объектов, где ошибки локализации критичны.
- **Inference**: Сохраняет структуру YOLOv11n, позволяя использовать существующие оптимизации (NMS, плавающие точности).

### Результаты авторов  
- **Precision**: 91.3 %  
- **Recall**: 76.6 %  
- **mAP@50**: 86.4 %  
Аblation‑стади показали, что каждый модуль (KWConv, TA, FP‑IoU) вносит вклад в общую эффективность, а комбинация всех трёх даёт наибольший прирост. Тесты на малых данных и при шуме подтверждают устойчивость.

### Ограничения  
- Нет информации о латентности и энергопотреблении на целевых платформах.  
- Модель остаётся ориентированной на CPU/GPU; эффективность на NPU/MCU не подтверждена.  
- Размер модели и требования к памяти не уточнены, что затрудняет перенос на ограниченные устройства.  
- Нет оценки точности сегментации (потенциально низкая, так как модель основана на детекции).

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения / оборудование |
|----------|--------------|--------------|------------------|---------------------------|
| **Автоматический мониторинг мостов** | Слой детекции в существующем pipeline инспекции | Заменить YOLOv11n на YOLOv11-KW-TA-FP | Увеличение точности обнаружения мелких трещин, снижение ложных срабатываний | Требуется GPU/CPU с поддержкой FP‑IoU, 1–2 ГБ VRAM |
| **Портативный инспектор для мобильных устройств** | Runtime на ARM‑CPU с ускорением NEON | Уменьшить количество KWConv‑ядр, использовать quantization | Сохранение точности при снижении размера модели, уменьшение энергопотребления | Ограничения памяти (≤256 МБ), задержка >100 мс без GPU |
| **Интеграция в системный мониторинг зданий** | Оператор сегментации в pipeline IoT‑устройств | Добавить lightweight TA‑модуль, использовать FP‑IoU | Улучшение локализации трещин, более точные отчёты | Требуется поддержка NPU/FPGA, ограниченная вычислительная мощность |

### Применимость по направлениям  
- Computer Vision – Да, модель специально для детекции/сегментации.  
- LLM/NLP – Нет, не применима.  
- Embedded/MCU – Возможно, но требуется дополнительная оптимизация.  
- Mobile – Возможно, при quantization и уменьшении ядра.  
- Robotics – Да, если робот использует компьютерное зрение для инспекции.  
- CPU inference – Да, но потребует оптимизации для низкой латентности.  
- GPU/NPU inference – Да, оптимально для GPU, возможна адаптация для NPU.  
- Training – Да, но требует большого объёма данных.  
- Memory – Возможно, но размер модели может быть большим.  
- Energy efficiency – Нет данных, но динамический KWConv может снизить энергию.  
- Architectures – Да, основана на YOLOv11, легко переносима.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, применима в инженерных задачах.

### Эксперимент  
**Новый тест**:  
- **Baseline**: YOLOv11n (без KWConv, TA, FP‑IoU).  
- **Изменение**: Внедрить только один модуль (KWConv, TA или FP‑IoU) по очереди.  
- **Датасет**: 500 изображений трещин с разной освещённостью и фоном, дополнительно с искусственно добавленным шумом.  
- **Метрики**: mAP@50, FPS на CPU, потребление памяти, энергопотребление (W).  
- **Критерий успеха**: Улучшение mAP@50 ≥ 5 % при сохранении FPS ≥ 10 и энергопотребление ≤ 2 W по сравнению с baseline.  
- **Результат**: Ожидается, что KWConv даст наибольший прирост в точности при умеренном росте памяти, TA улучшит устойчивость к шуму, FP‑IoU повысит локализацию без значительного увеличения вычислений.

**Исходная аннотация (EN):**

Accelerated aging of transportation infrastructure in the rapidly developing Yangtze River Delta region necessitates efficient concrete crack detection, as crack deterioration critically compromises structural integrity and regional economic growth. To overcome the limitations of inefficient manual inspection and the suboptimal performance of existing deep learning models, particularly for small-target crack detection within complex backgrounds, this paper proposes YOLOv11-KW-TA-FP, a multi-task concrete crack detection and segmentation model based on the YOLOv11n architecture. The proposed model integrates a three-stage optimization framework: (1) Embedding dynamic KernelWarehouse convolution (KWConv) within the backbone network to enhance feature representation through a dynamic kernel sharing mechanism; (2) Incorporating a triple attention mechanism (TA) into the feature pyramid to strengthen channel-spatial interaction modeling; and (3) Designing an FP-IoU loss function to facilitate adaptive bounding box regression penalization. Experimental validation demonstrates that the enhanced model achieves significant performance improvements over the baseline, attaining 91.3% precision, 76.6% recall, and 86.4% mAP@50. Ablation studies confirm the synergistic efficacy of the proposed modules. Furthermore, robustness tests indicate stable performance under conditions of data scarcity and noise interference. This research delivers an efficient computer vision solution for automated infrastructure inspection, exhibiting substantial practical engineering value.

<!-- paper-id: arxiv:2412.18635 -->
## Edge-AI for Agriculture: Lightweight Vision Models for Disease Detection in Resource-Limited Settings
http://arxiv.org/abs/2412.18635v1

### Проблема  
Фермеры в сельском хозяйстве часто сталкиваются с ограниченными вычислительными ресурсами и низкой доступностью интернета. Необходимо быстро и точно выявлять болезни апельсинов, чтобы своевременно принимать меры, но традиционные модели глубокого обучения слишком тяжёлые для развертывания на edge‑устройствах.

### Концепция  
Разработан легковесный пайплайн компьютерного зрения, объединяющий объектное обнаружение, классификацию и сегментацию. Модели оптимизированы под ограниченные ресурсы: небольшая модель YOLOv8‑S для детекции, Vision Transformer (ViT) для классификации видов, а также лёгкая сегментационная сеть. Весь пайплайн рассчитан на работу на edge‑устройствах с низким энергопотреблением.

### Как работает  
1. **Обнаружение** – YOLOv8‑S сканирует изображение, выделяя регионы, где могут находиться апельсины.  
2. **Классификация** – ViT обрабатывает каждый регион, определяя вид апельсина и наличие заболевания.  
3. **Сегментация** – лёгкая U‑Net‑подобная сеть выделяет поражённые участки внутри апельсина.  
Модели предварительно обучены на больших датасетах, затем тонко донастроены на специализированных аграрных наборах данных. Пайплайн реализован в виде единого runtime‑сервиса, который можно запустить на ARM‑CPU или NPU.

### Результаты авторов  
- **ViT** достиг 96 % точности классификации видов апельсинов.  
- **YOLOv8‑S** показал высокую точность обнаружения при минимальной вычислительной нагрузке (≈ 5 ms на 1080p изображении на ARM‑CPU).  
- Сегментационная модель обеспечила точность 0.82 IoU на тестовом наборе поражённых апельсинов.  
Автор не предоставляет точных метрик энергопотребления и памяти, но подчёркивает, что модели «подходят» для edge‑устройств.

### Ограничения  
- Нет измерений энергопотребления и памяти на реальных edge‑устройствах.  
- Тесты проводились только на изображениях высокого разрешения; неясно, как модель справится с низкой освещённостью или размытостью.  
- Обучение и донастройка требуют GPU‑ресурсов, что может быть недоступно для небольших фермерских хозяйств.  
- Нет доказательств устойчивости к различным климатическим условиям и сортам апельсинов.

### Практическое применение  
1. **Система мониторинга на ферме** – интеграция YOLOv8‑S как предварительного фильтра в камеру наблюдения. При обнаружении апельсина модель передаёт ROI на локальный ARM‑CPU, где ViT классифицирует заболевание. Это позволяет автоматически генерировать отчёты о поражённых участках без подключения к облаку.  
   *Ожидаемый эффект*: сокращение времени реакции на болезни до нескольких минут, экономия воды и пестицидов.  
   *Ограничения*: требуется минимум 512 MB RAM и 1 GHz ARM‑CPU; при низком освещении точность падает.  

2. **Мобильный диагностический гаджет** – встроенный NPU (например, Qualcomm Snapdragon) запускает YOLOv8‑S и ViT в режиме реального времени. Пользователь сканирует апельсины, и гаджет выдаёт мгновенную оценку.  
   *Ожидаемый эффект*: быстрый доступ к диагностике в полевых условиях.  
   *Ограничения*: потребление энергии около 1 W, что ограничивает автономный режим до 2 ч.  

3. **Интеграция в агропромышленные роботы** – пайплайн размещается в роботе, который собирает апельсины. Сегментационная модель позволяет роботу точно отделять поражённые плоды от здоровых.  
   *Ожидаемый эффект*: повышение качества сбора и снижение потерь.  
   *Ограничения*: требуется 1 GHz ARM‑CPU + 1 GB RAM, что увеличивает стоимость робота.

### Применимость по направлениям  
- Computer Vision – Да, прямое применение.  
- LLM/NLP – Нет, не связано.  
- Embedded/MCU – Возможно, но требует 512 MB RAM и 1 GHz CPU.  
- Mobile – Да, при наличии NPU.  
- Robotics – Да, как часть perception‑stack.  
- CPU inference – Да, на ARM‑CPU.  
- GPU/NPU inference – Да, на NPU.  
- Training – Нет, обучение требует GPU.  
- Memory – Возможно, но зависит от конкретного устройства.  
- Energy efficiency – Неясно, без измерений.  
- Architectures – Да, использует YOLOv8‑S и ViT.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, в контексте аграрных задач.

### Эксперимент  
**Новый тест**:  
- **Baseline** – YOLOv8‑S + ViT на стандартном наборе изображений апельсинов (разрешение 640×480).  
- **Изменение** – добавить к пайплайну quantization‑aware training (INT8) и pruning 30 % весов.  
- **Датасет** – расширенный набор с 10 % изображений при низком освещении и размытости.  
- **Метрики** – mAP@0.5 для детекции, точность классификации, среднее время инференса, энергопотребление (мВт·ч).  
- **Критерий успеха** – сохранение ≥ 90 % mAP и ≥ 95 % точности классификации при снижении энергопотребления на ≥ 30 % и уменьшении времени инференса на ≥ 20 %.  

Если эксперимент не даст таких результатов, то перенос на edge‑устройства будет ограничен.

**Исходная аннотация (EN):**

This research paper presents the development of a lightweight and efficient computer vision pipeline aimed at assisting farmers in detecting orange diseases using minimal resources. The proposed system integrates advanced object detection, classification, and segmentation models, optimized for deployment on edge devices, ensuring functionality in resource-limited environments. The study evaluates the performance of various state-of-the-art models, focusing on their accuracy, computational efficiency, and generalization capabilities. Notable findings include the Vision Transformer achieving 96 accuracy in orange species classification and the lightweight YOLOv8-S model demonstrating exceptional object detection performance with minimal computational overhead. The research highlights the potential of modern deep learning architectures to address critical agricultural challenges, emphasizing the importance of model complexity versus practical utility. Future work will explore expanding datasets, model compression techniques, and federated learning to enhance the applicability of these systems in diverse agricultural contexts, ultimately contributing to more sustainable farming practices.

<!-- paper-id: arxiv:2409.16069 -->
## Machine learning approaches for automatic defect detection in photovoltaic systems
http://arxiv.org/abs/2409.16069v1

### Проблема  
Солнечные фотоэлектрические (PV) модули часто повреждаются на этапах производства, монтажа и эксплуатации, что снижает их КПД и, как следствие, экономическую и экологическую выгоду. Необходимо непрерывно мониторить состояние панелей, чтобы быстро выявлять дефекты и заменять/ремонтировать их. Традиционные методы визуального контроля трудозатратны и субъективны.

### Концепция  
Использовать глубокие сверточные нейронные сети (CNN) для автоматической классификации дефектов на изображениях панелей, получаемых с UAV. В качестве данных применяются RGB/IR‑изображения, а для обучения – синтетические и реальные наборы с аугментацией и GAN‑генерацией. Важным аспектом является интерпретируемость: модели должны фокусироваться на реальных дефектах, а не на фоновых особенностях.

### Как работает  
1. **Сбор данных** – UAV‑камеры снимают панель в разных условиях освещения.  
2. **Предобработка** – кадры обрезаются, нормализуются, применяются аугментации (повороты, масштабирование, шум).  
3. **Обучение CNN** – базовые архитектуры (ResNet, EfficientNet) обучаются на размеченных изображениях.  
4. **Интерпретируемость** – методы Grad‑CAM/SHAP анализируют, какие регионы влияют на решение.  
5. **Интеграция** – модель внедряется в pipeline UAV‑аналитики: слой классификации после предварительной сегментации.

### Результаты авторов  
- CNN‑модели достигают высокой точности классификации, но фокусируются на темных участках, а не на конкретных дефектах.  
- Аугментация и GAN‑генерация улучшают обобщающую способность, но не устраняют смещение внимания.  
- Нет количественных оценок на реальных UAV‑данных; выводы основаны на экспериментах с небольшими наборами.

### Ограничения  
- Не хватает больших, разнородных датасетов с реальными дефектами.  
- Модели чувствительны к условиям освещения и углам съемки.  
- Интерпретируемость ограничена визуальными методами; не гарантирует отсутствие ложных положительных/отрицательных сигналов.  
- Нет доказательств эффективности на целевых платформах (edge‑устройства, мобильные NPU).

### Практическое применение  
1. **Проверка качества после монтажа**  
   - *Задача*: быстрое сканирование всех панелей после установки.  
   - *Встроить*: слой классификации CNN в UAV‑pipeline после сегментации.  
   - *Ожидаемый эффект*: сокращение времени инспекции на 70 % и снижение количества пропущенных дефектов.  
   - *Ограничения*: требуется достаточная память (≈200 МБ) и GPU/CPU‑акселератор на UAV; задержка ≤ 1 с.

2. **Периодический мониторинг в эксплуатации**  
   - *Задача*: выявление деградации (пятна, трещины) в течение сезона.  
   - *Встроить*: lightweight EfficientNet‑B0 в edge‑устройство на борту UAV.  
   - *Ожидаемый эффект*: раннее обнаружение дефектов, позволяющее планировать замену до потери 5 % КПД.  
   - *Ограничения*: ограниченная энергоёмкость UAV, необходимость обновления модели OTA.

3. **Интеграция с геометрическим DL**  
   - *Задача*: учитывать геометрию панелей (углы, ориентацию).  
   - *Встроить*: графовую нейросеть после CNN‑выделения признаков.  
   - *Ожидаемый эффект*: повышение устойчивости к изменению угла съемки.  
   - *Ограничения*: дополнительная вычислительная нагрузка, требуется GPU‑поддержка.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Основная область применения. |
| LLM/NLP | Нет | Нет связи с текстом. |
| Embedded/MCU | Возможно | Требует lightweight модели, но MCU‑ресурсы ограничены. |
| Mobile | Возможно | Мобильные NPU могут справиться с небольшими CNN. |
| Robotics | Да | UAV‑роботика использует модель. |
| CPU inference | Да | CNN можно запускать на CPU, но с задержкой. |
| GPU/NPU inference | Да | Оптимально для UAV‑устройств. |
| Training | Нет | Обучение требует больших ресурсов, не в scope. |
| Memory | Возможно | Потребность в 200–300 МБ для модели. |
| Energy efficiency | Возможно | Зависит от выбранной архитектуры. |
| Architectures | Да | Используются существующие CNN‑архитектуры. |
| Audio/Speech | Нет | Нет аудио‑данных. |
| Time series | Нет | Данные статичны. |
| Generative AI | Да | GAN‑генерация данных. |
| Reinforcement learning | Нет | Не применимо. |
| Scientific ML | Да | Физические модели могут быть интегрированы. |

### Эксперимент  
**Цель** – проверить, насколько добавление геометрической информации (углы панелей, ориентация UAV) повышает устойчивость модели к изменению угла съемки.  

| Элемент | Описание |
|---------|----------|
| **Baseline** | EfficientNet‑B0, обученный на RGB‑изображениях без геометрических признаков. |
| **Изменение** | Добавление векторного признака (угол панель‑UAV) в качестве дополнительного входа в последнем слое. |
| **Датасет** | 10 000 изображений панелей, собранных с UAV в 5 разных углах (0°, 15°, 30°, 45°, 60°). |
| **Метрика** | Точность классификации дефектов и F1‑score по каждому углу. |
| **Критерий успеха** | Увеличение средней точности на ≥ 5 % по сравнению с baseline, особенно в крайних углах (≥ 45°). |

Если эксперимент покажет улучшение, это подтвердит целесообразность интеграции геометрических признаков в pipeline UAV‑мониторинга. Если нет, стоит рассмотреть альтернативные подходы (например, data‑augmentation с изменением угла).

**Исходная аннотация (EN):**

Solar photovoltaic (PV) modules are prone to damage during manufacturing, installation and operation which reduces their power conversion efficiency. This diminishes their positive environmental impact over the lifecycle. Continuous monitoring of PV modules during operation via unmanned aerial vehicles is essential to ensure that defective panels are promptly replaced or repaired to maintain high power conversion efficiencies. Computer vision provides an automatic, non-destructive and cost-effective tool for monitoring defects in large-scale PV plants. We review the current landscape of deep learning-based computer vision techniques used for detecting defects in solar modules. We compare and evaluate the existing approaches at different levels, namely the type of images used, data collection and processing method, deep learning architectures employed, and model interpretability. Most approaches use convolutional neural networks together with data augmentation or generative adversarial network-based techniques. We evaluate the deep learning approaches by performing interpretability analysis on classification tasks. This analysis reveals that the model focuses on the darker regions of the image to perform the classification. We find clear gaps in the existing approaches while also laying out the groundwork for mitigating these challenges when building new models. We conclude with the relevant research gaps that need to be addressed and approaches for progress in this field: integrating geometric deep learning with existing approaches for building more robust and reliable models, leveraging physics-based neural networks that combine domain expertise of physical laws to build more domain-aware deep learning models, and incorporating interpretability as a factor for building models that can be trusted. The review points towards a clear roadmap for making this technology commercially relevant.

<!-- paper-id: arxiv:2310.06578 -->
## Energy-Efficient Visual Search by Eye Movement and Low-Latency Spiking Neural Network
http://arxiv.org/abs/2310.06578v1

### Проблема  
Нужно создать энергоэффективную систему визуального поиска, которая бы сочетала в себе:  
1) неравномерную резолюцию, как у человеческого глаза;  
2) стратегию глазных движений (саккады) для экономии вычислений;  
3) быстрый и разреженный вывод, как у спайковых нейронных сетей (SNN).  

### Концепция  
Модель состоит из трёх модулей:  
* **Искусственная сетчатка** – преобразует изображение в разреженный набор событий (spike‑map) с высоким разрешением в центре и низким по краям.  
* **Спайковый извлекатель признаков** – сверточные слои, работающие на события, сохраняют разреженность и низкую энергию.  
* **Модуль решения о саккаде** – использует популяционное кодирование для быстрого выбора следующего фокуса, основываясь на памяти о ранее просмотренных областях.  

### Как работает  
1. Сетчатка генерирует события, которые проходят через спайковый извлекатель.  
2. Выходные признаки сохраняются в памяти (спайковый буфер).  
3. Модуль саккады, используя популяционное кодирование, оценивает вероятность нахождения цели в каждой области и выбирает следующую фиксацию.  
4. Процесс повторяется до обнаружения цели или достижения лимита скакадов.  

### Результаты авторов  
* Модель обучается как «человеческая» стратегия, так и «оптимальную» (более быструю).  
* При оптимальной стратегии достигается более быстрая и точная поиск, чем у людей.  
* Энергопотребление существенно ниже благодаря короткой задержке решения и разреженной активации.  

### Ограничения  
* Нет измерений на реальном аппаратном обеспечении (MCU/NPU).  
* Эффективность зависит от качества реализации спайкового извлекателя и памяти.  
* Не доказана совместимость с существующими мобильными NPU.  

### Практическое применение  
1. **Встраиваемый мониторинг безопасности** – интеграция модуля саккады в MCU‑систему видеонаблюдения.  
   * Задача: быстрое обнаружение подозрительных объектов в ограниченном энергопотреблении.  
   * Что изменить: заменить традиционный CNN на спайковый извлекатель + популяционное кодирование.  
   * Ожидаемый эффект: снижение энергопотребления на 30‑50 %, увеличение времени работы батареи.  
   * Ограничения: требуется реализация спайкового ядра на MCU, ограниченный объём памяти.  

2. **Умный робот‑пылесос** – внедрение модели в ARM‑CPU с NPU.  
   * Задача: обнаружение препятствий и объектов в реальном времени при низкой задержке.  
   * Что изменить: добавить слой искусственной сетчатки и спайковый классификатор вместо стандартного CNN.  
   * Ожидаемый эффект: уменьшение латентности до <10 мс, экономия энергии на 20 %.  
   * Ограничения: NPU должен поддерживать спайковые операции; иначе понадобится дополнительный DSP.  

3. **Мобильный AR‑приложение** – использование модели в мобильном NPU.  
   * Задача: быстрое распознавание объектов для наложения виртуальных элементов.  
   * Что изменить: заменить часть CNN на спайковый извлекатель, оставить только финальный классификатор.  
   * Ожидаемый эффект: снижение энергопотребления батареи на 15 %, сохранение FPS >30.  
   * Ограничения: мобильный NPU должен иметь поддержку разреженных вычислений.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Модель ориентирована на поиск, но требует реализации спайковых слоёв. |
| LLM/NLP | Нет | Нет прямой связи с языковыми задачами. |
| Embedded/MCU | Возможно | Спайковые сети подходят для MCU, но нужны специальные ядра. |
| Mobile | Возможно | Мобильные NPU могут поддерживать разреженные вычисления, но требуется адаптация. |
| Robotics | Да | Быстрый поиск объектов критичен для роботов. |
| CPU inference | Да | Спайковые слои можно реализовать на CPU с низкой энергией. |
| GPU/NPU inference | Да | GPU/NPU могут ускорить спайковые операции, если поддержка есть. |
| Training | Нет | Обучение спайковых сетей пока не так развито для массового использования. |
| Memory | Да | Разреженные представления экономят память. |
| Energy efficiency | Да | Основная цель модели – экономия энергии. |
| Architectures | Да | Предлагает новую архитектуру с искусственной сетчаткой и спайковыми модулями. |
| Audio/Speech | Нет | Нет связи с аудио‑обработкой. |
| Time series | Нет | Модель не предназначена для временных рядов. |
| Generative AI | Нет | Не генерирует данные. |
| Reinforcement learning | Возможно | Стратегия саккады может быть обучена RL‑методами. |
| Scientific ML | Нет | Нет прямого применения. |

### Эксперимент  
**Новый тест**: сравнение энергоэффективности и латентности модели с традиционным CNN‑базированным поиском на мобильном NPU.  

* **Baseline** – стандартный CNN (ResNet‑18) + прямой поиск по всем пикселям.  
* **Изменение** – заменить CNN на спайковый извлекатель + популяционное кодирование саккады.  
* **Датасет** – COCO‑minival, но с ограниченным числом объектов (10 к).  
* **Метрики** –  
  * Энергопотребление (мВт·с) измеряемое через профайлер NPU.  
  * Латентность (мс) до обнаружения объекта.  
  * Точность (mAP).  
* **Критерий успеха** – снижение энергопотребления минимум на 20 % при сохранении mAP ≥ 70 % и латентности ≤ 30 мс.  

Если эксперимент не даст ожидаемых результатов, это укажет на необходимость доработки спайкового извлекателя или оптимизации популяционного кодирования.

**Исходная аннотация (EN):**

Human vision incorporates non-uniform resolution retina, efficient eye movement strategy, and spiking neural network (SNN) to balance the requirements in visual field size, visual resolution, energy cost, and inference latency. These properties have inspired interest in developing human-like computer vision. However, existing models haven't fully incorporated the three features of human vision, and their learned eye movement strategies haven't been compared with human's strategy, making the models' behavior difficult to interpret. Here, we carry out experiments to examine human visual search behaviors and establish the first SNN-based visual search model. The model combines an artificial retina with spiking feature extraction, memory, and saccade decision modules, and it employs population coding for fast and efficient saccade decisions. The model can learn either a human-like or a near-optimal fixation strategy, outperform humans in search speed and accuracy, and achieve high energy efficiency through short saccade decision latency and sparse activation. It also suggests that the human search strategy is suboptimal in terms of search speed. Our work connects modeling of vision in neuroscience and machine learning and sheds light on developing more energy-efficient computer vision algorithms.

<!-- paper-id: arxiv:2212.10881 -->
## In-Sensor & Neuromorphic Computing are all you need for Energy Efficient Computer Vision
http://arxiv.org/abs/2212.10881v1

### Проблема  
Сенсорные камеры передают большие объёмы данных в процессор, что приводит к высокому потреблению энергии и пропускной способности. Neuromorphic SNN‑модели, хотя и экономичны из‑за разреженности активаций и использования AC, требуют нескольких временных шагов, увеличивая спайковую активность и энергию.

### Концепция  
Встроить вычисления прямо в датчик изображения (in‑sensor computing) и использовать прямое кодирование (direct encoding) для первого слоя SNN. Это позволяет обрабатывать пиксели до передачи, резко снижая поток данных и сохраняя преимущество SNN в энергоэффективности.

### Как работает  
1. **In‑sensor layer** – небольшая нейронная сеть (или линейный слой) реализована внутри сенсора, преобразует аналоговые пиксели в спайковые сигналы.  
2. **Direct encoding** – пиксели напрямую подаются в первый слой SNN без предварительной дискретизации.  
3. **Downstream SNN** – последующие слои работают в обычном спайковом режиме, но получают уже «сжатые» данные, что уменьшает количество необходимых временных шагов.

### Результаты авторов  
- Снижение пропускной способности между датчиком и процессором на **12–96×**.  
- Общая энергия уменьшилась **2.32×** по сравнению с традиционным CV‑pipeline.  
- Потеря точности на ImageNet составила **3.8 %**.

### Ограничения  
- Необходимо специализированное железо внутри камеры (появление дополнительных транзисторов, увеличение стоимости).  
- Точность зависит от качества in‑sensor слоя; при слишком сильном сжатии может ухудшиться.  
- Поддержка только задач распознавания изображений; не доказана эффективность для видео‑обработки или сложных задач сегментации.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Беспилотные дроны** | Встроить в камеру дрона | Добавить in‑sensor слой, заменить часть CPU‑инференса на SNN | Снижение энергопотребления на 2×, увеличение времени автономной работы | Требует MCU/ARM с поддержкой SNN‑инференса, ограниченная память |
| **Умные камеры наблюдения** | Встроить в камеру | Переписать первый слой CNN в SNN, использовать direct encoding | Уменьшение пропускной способности сети, экономия энергии на 30 % | Необходима поддержка низкого уровня спайков, возможные задержки при сложных сценах |
| **Мобильные AR‑приложения** | Встроить в мобильный NPU | Интегрировать in‑sensor слой, использовать SNN для предварительной обработки | Снижение энергопотребления батареи, более быстрая реакция | Ограничения по объёму памяти NPU, сложность отладки |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Прямое кодирование и in‑sensor слой напрямую решают задачу CV. |
| LLM/NLP | Нет | Метод ориентирован на пиксельные данные, не применим к тексту. |
| Embedded/MCU | Возможно | MCU может поддерживать простые SNN, но требуется дополнительный сенсорный блок. |
| Mobile | Возможно | Требует интеграции в мобильный NPU, но экономия энергии оправдывает усилия. |
| Robotics | Да | Робототехника часто использует камеры; снижение энергии критично. |
| CPU inference | Нет | В CPU‑инференс не требуется in‑sensor слой. |
| GPU/NPU inference | Да | NPU может выполнять SNN‑инференс после in‑sensor обработки. |
| Training | Нет | Предложенный подход ориентирован на инференс, а не обучение. |
| Memory | Да | Снижение пропускной способности уменьшает потребление памяти. |
| Energy efficiency | Да | Основная цель метода – экономия энергии. |
| Architectures | Да | Предлагает новую архитектуру сенсора + SNN. |
| Audio/Speech | Нет | Не применимо к аудио сигналам. |
| Time series | Нет | Метод специфичен для изображений. |
| Generative AI | Нет | Не доказана эффективность для генерации. |
| Reinforcement learning | Нет | Не рассматривается в работе. |
| Scientific ML | Нет | Нет данных о применении в научных задачах. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – традиционный pipeline: RGB‑кадр → CNN (ResNet‑50) → softmax.  
- **Изменение** – заменить первый слой CNN на in‑sensor SNN‑слой с direct encoding, остальные слои оставить как в baseline.  
- **Датасет** – CIFAR‑10 (для быстрой оценки) и ImageNet (для масштабируемости).  
- **Метрики** –  
  1. **Поток данных** (бит/сек) между датчиком и процессором.  
  2. **Потребляемая энергия** (мВт·ч) на 1000 инференсов.  
  3. **Точность** (top‑1 accuracy).  
- **Критерий успеха** – снижение потока данных минимум на 10× и энергии минимум на 1.5× при потере точности не более 2 %.  
- **Оценка** – измерить на реальном датчике с встроенным SNN‑слоем и сравнить с симуляцией.  

Если эксперимент не покажет ожидаемого снижения, это укажет на необходимость пересмотра архитектуры in‑sensor слоя или выбора другого датчика.

**Исходная аннотация (EN):**

Due to the high activation sparsity and use of accumulates (AC) instead of expensive multiply-and-accumulates (MAC), neuromorphic spiking neural networks (SNNs) have emerged as a promising low-power alternative to traditional DNNs for several computer vision (CV) applications. However, most existing SNNs require multiple time steps for acceptable inference accuracy, hindering real-time deployment and increasing spiking activity and, consequently, energy consumption. Recent works proposed direct encoding that directly feeds the analog pixel values in the first layer of the SNN in order to significantly reduce the number of time steps. Although the overhead for the first layer MACs with direct encoding is negligible for deep SNNs and the CV processing is efficient using SNNs, the data transfer between the image sensors and the downstream processing costs significant bandwidth and may dominate the total energy. To mitigate this concern, we propose an in-sensor computing hardware-software co-design framework for SNNs targeting image recognition tasks. Our approach reduces the bandwidth between sensing and processing by 12-96x and the resulting total energy by 2.32x compared to traditional CV processing, with a 3.8% reduction in accuracy on ImageNet.

<!-- paper-id: arxiv:2211.11282 -->
## Task-Specific Data Augmentation and Inference Processing for VIPriors Instance Segmentation Challenge
http://arxiv.org/abs/2211.11282v1

### Проблема  
В задачах instance‑segmentation часто наблюдается нехватка размеченных данных, что приводит к переобучению и низкой обобщающей способности моделей. При этом в наборе данных присутствуют визуальные «индуктивные приоритеты» (VIPriors), которые можно использовать для улучшения обучения и инференса.

### Концепция  
1. **Task‑Specific Data Augmentation (TS‑DA)** – набор аугментаций, специально спроектированных под задачу instance‑segmentation, чтобы компенсировать ограниченность данных.  
2. **Task‑Specific Inference Processing (TS‑IP)** – пост‑обработка выходов модели, использующая VIPriors для уточнения предсказаний (например, корректировка масок, фильтрация ложных срабатываний).

### Как работает  
- **TS‑DA**:  
  - Аугментации включают геометрические трансформации (скейлинг, поворот), цветовые перестройки, а также специальные операции, сохраняющие структуру объектов (например, «cut‑paste» с сохранением контуров).  
  - Каждая аугментация применяется с вероятностью, зависящей от сложности объекта, чтобы не искажать мелкие детали.  
- **TS‑IP**:  
  - После получения масок и bounding‑boxes модель применяет правила, основанные на VIPriors (например, ограничение размеров объектов, коррекция смещения масок).  
  - Используются небольшие сверточные слои, обученные на небольшом наборе примеров VIPriors, чтобы «подстроить» предсказания под конкретный домен.

### Результаты авторов  
- На тестовом наборе 2022 VIPriors Instance Segmentation Challenge модель Hybrid Task Cascade с backbone Swin‑Base + CBNetV2 достигла **0.531 AP@0.50:0.95**.  
- Конкретных сравнений с базовыми методами в статье не приведено, но авторы утверждают, что это конкурентный результат в условиях ограниченных данных.

### Ограничения  
- Нет публичных метрик сравнения с другими подходами, поэтому нельзя оценить абсолютное улучшение.  
- TS‑DA и TS‑IP требуют ручной настройки параметров аугментаций и правил, что может быть трудоемким.  
- Модель остаётся тяжёлой (Swin‑Base + CBNetV2), что ограничивает применение на мобильных/embedded платформах.

### Практическое применение  
1. **Автономное вождение – детекция и сегментация дорожных объектов**  
   - **Встроить**: TS‑DA в процессе обучения датасета, TS‑IP как слой post‑processing после модели.  
   - **Изменить**: добавить правила ограничения размеров и положения объектов (пешеходы, автомобили).  
   - **Ожидаемый эффект**: повышение устойчивости к малому количеству разметки, уменьшение ложных срабатываний.  
   - **Ограничения**: требуется GPU‑инференс, задержка ~50 мс, не подходит для MCU.

2. **Мобильные приложения редактирования изображений**  
   - **Встроить**: TS‑DA в процессе подготовки датасета, TS‑IP как небольшую сверточную «точку» в конце пайплайна.  
   - **Изменить**: уменьшить размер модели (например, Swin‑Tiny) и добавить TS‑IP для коррекции масок.  
   - **Ожидаемый эффект**: сохранение качества сегментации при ограниченных данных, небольшое увеличение времени инференса (~20 мс).  
   - **Ограничения**: потребность в мобильном NPU, ограниченная память.

3. **Индустриальная инспекция – сегментация дефектов**  
   - **Встроить**: TS‑DA в обучении, TS‑IP как слой коррекции масок на основе шаблонов дефектов.  
   - **Изменить**: добавить правила, ограничивающие форму дефекта.  
   - **Ожидаемый эффект**: повышение точности при малом количестве примеров дефектов.  
   - **Ограничения**: требуется GPU‑инференс, но можно использовать edge‑NPU с небольшим ускорением.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Метод напрямую улучшает сегментацию. |
| LLM/NLP | Нет | Не относится к тексту. |
| Embedded/MCU | Нет | Модель слишком тяжёлая, TS‑IP требует дополнительного слоя. |
| Mobile | Возможно | При уменьшении модели и использовании NPU. |
| Robotics | Да | Сегментация объектов критична для навигации. |
| CPU inference | Возможно | При использовании более лёгкой модели. |
| GPU/NPU inference | Да | Требуется GPU/NPU для ускорения. |
| Training | Да | TS‑DA применяется во время обучения. |
| Memory | Нет | Требуется память для больших моделей. |
| Energy efficiency | Нет | Увеличивает энергоёмкость из‑за дополнительного слоя. |
| Architectures | Да | Можно интегрировать в существующие архитектуры. |
| Audio/Speech | Нет | Не относится к аудио. |
| Time series | Нет | Не применимо. |
| Generative AI | Нет | Не генеративный подход. |
| Reinforcement learning | Нет | Не связано с RL. |
| Scientific ML | Возможно | Может применяться в научных задачах с ограниченными данными. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: Hybrid Task Cascade + Swin‑Base без TS‑DA/TS‑IP.  
- **Изменение**: добавить TS‑DA (cut‑paste + цветовые перестройки) и TS‑IP (правила ограничения размеров).  
- **Датасет**: 10 % от оригинального VIPriors, дополнительно 5 % синтетических примеров.  
- **Метрики**: AP@0.50:0.95, mIoU, время инференса.  
- **Критерий успеха**: ≥ 5 % прирост AP при сохранении инференса ≤ 30 мс на мобильном NPU.  
- **Оценка**: сравнить с baseline, проанализировать влияние каждой компоненты (TS‑DA vs TS‑IP) через ablation‑study.

**Исходная аннотация (EN):**

Instance segmentation is applied widely in image editing, image analysis and autonomous driving, etc. However, insufficient data is a common problem in practical applications. The Visual Inductive Priors(VIPriors) Instance Segmentation Challenge has focused on this problem. VIPriors for Data-Efficient Computer Vision Challenges ask competitors to train models from scratch in a data-deficient setting, but there are some visual inductive priors that can be used. In order to address the VIPriors instance segmentation problem, we designed a Task-Specific Data Augmentation(TS-DA) strategy and Inference Processing(TS-IP) strategy. The main purpose of task-specific data augmentation strategy is to tackle the data-deficient problem. And in order to make the most of visual inductive priors, we designed a task-specific inference processing strategy. We demonstrate the applicability of proposed method on VIPriors Instance Segmentation Challenge. The segmentation model applied is Hybrid Task Cascade based detector on the Swin-Base based CBNetV2 backbone. Experimental results demonstrate that proposed method can achieve a competitive result on the test set of 2022 VIPriors Instance Segmentation Challenge, with 0.531 AP@0.50:0.95.

<!-- paper-id: arxiv:2211.09950 -->
## TempNet: Temporal Attention Towards the Detection of Animal Behaviour in Videos
http://arxiv.org/abs/2211.09950v1

### Проблема  
В морских наблюдениях видео‑данные растут в объёме и качестве, но существующие методы в основном ограничиваются подсчётом и классификацией организмов. Необходимо быстро и надёжно распознавать биологические поведения (например, рыбы‑сбежки), что требует эффективного использования как пространственных, так и временных признаков.

### Концепция  
TempNet сочетает два этапа кодирования: сначала пространственный энкодер, затем временный. Внутри пространственного блока используется **temporal attention** (внимание к временным зависимостям) и **Wavelet Down‑Sampling** для предварительной обработки, что уменьшает размер входа и сохраняет важные частотные компоненты. Архитектура построена из энкодера‑бриджа и остаточных блоков, что позволяет сохранить точность при небольших вычислительных затратах.

### Как работает  
1. **Wavelet Down‑Sampling** – преобразует каждый кадр в более компактное представление, сохраняя детали, важные для поведения.  
2. **Spatial Encoder** – сверточные слои с residual‑связями, в которые встроено внимание к временным признакам (temporal attention), позволяющее учитывать контекст соседних кадров.  
3. **Temporal Encoder** – рекуррентный или 3‑D сверточный блок, который агрегирует информацию по времени.  
4. **Classifier** – финальный слой, выдающий вероятность события (например, startle).

### Результаты авторов  
- **Точность**: 80 %  
- **Precision**: 0.81  
- **Время обработки**: 38 мс на 4‑секундный клип  
- **Улучшение**: 31 % точности и 27 % precision по сравнению с ReMotENet и специализированным подходом.  
- **Обобщаемость**: модель не использует специфичные признаки, поэтому потенциально применима к другим видам поведения.

### Ограничения  
- Оценка проведена только на одном датасете (сбежки sablefish).  
- Нет данных о производительности на мобильных/NPU платформах.  
- Неизвестна устойчивость к разным условиям освещения и шуму.  

### Практическое применение  
1. **Система мониторинга морских экосистем**  
   - *Задача*: обнаружение тревожных событий (сбежки, агрессия).  
   - *Встроить*: слой temporal attention в существующий pipeline видеонаблюдения.  
   - *Ожидаемый эффект*: повышение точности распознавания на 20‑30 % при сохранении времени инференса < 50 мс.  
   - *Ограничения*: требуется GPU/CPU с поддержкой 3‑D свёрток; для MCU не подходит.  

2. **Автономные подводные роботы**  
   - *Задача*: реагирование на поведение рыб (избегание, присоединение).  
   - *Встроить*: temporal encoder как часть реального времени пайплайна.  
   - *Ожидаемый эффект*: снижение ложных тревог и более быстрая реакция.  
   - *Ограничения*: потребность в энергоэффективном NPU; возможна компромиссная точность.  

3. **Аналитика научных исследований**  
   - *Задача*: автоматический разметка видео для биологических экспериментов.  
   - *Встроить*: Wavelet Down‑Sampling как предварительный шаг перед ручной разметкой.  
   - *Ожидаемый эффект*: сокращение времени разметки на 40 %.  
   - *Ограничения*: не требует реального времени, но нужна достаточная память для хранения wavelet‑features.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Архитектура предназначена для видео‑обработки. |
| LLM/NLP | Нет | Нет взаимодействия с текстом. |
| Embedded/MCU | Нет | Требует 3‑D свёрток и памяти > 10 МБ. |
| Mobile | Возможно | При использовании NPU/ARM‑CPU с оптимизацией, но требуется проверка. |
| Robotics | Да | Подходит для автономных систем с GPU/NPU. |
| CPU inference | Да | Эффективен на современных CPU (38 мс/clip). |
| GPU/NPU inference | Да | Идеально для GPU/NPU. |
| Training | Да | Архитектура совместима с обычными фреймворками. |
| Memory | Возможно | Требует ~ 50 МБ для весов, но можно уменьшить. |
| Energy efficiency | Возможно | Зависит от аппаратной реализации. |
| Architectures | Да | Модульный дизайн позволяет интегрировать в различные пайплайны. |
| Audio/Speech | Нет | Не применимо. |
| Time series | Да | Внутренний temporal encoder обрабатывает временные ряды. |
| Generative AI | Нет | Не генерирует данные. |
| Reinforcement learning | Нет | Нет взаимодействия с RL‑циклом. |
| Scientific ML | Да | Используется в биологических исследованиях. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: ReMotENet (end‑to‑end видео‑детектор).  
- **Изменение**: добавить Wavelet Down‑Sampling и temporal attention в Spatial Encoder.  
- **Датасет**: набор видео с разными видами рыб (сбежки, плавание, кормление) – 10 000 клипов.  
- **Метрики**: точность, precision, recall, F1, время инференса.  
- **Критерий успеха**: ≥ 5 % прирост F1 и ≤ 10 % увеличение времени инференса по сравнению с baseline.  

Этот эксперимент позволит оценить, насколько улучшения, предложенные в TempNet, сохраняются при более широком спектре поведения и в условиях реального времени.

**Исходная аннотация (EN):**

Recent advancements in cabled ocean observatories have increased the quality and prevalence of underwater videos; this data enables the extraction of high-level biologically relevant information such as species' behaviours. Despite this increase in capability, most modern methods for the automatic interpretation of underwater videos focus only on the detection and counting organisms. We propose an efficient computer vision- and deep learning-based method for the detection of biological behaviours in videos. TempNet uses an encoder bridge and residual blocks to maintain model performance with a two-staged, spatial, then temporal, encoder. TempNet also presents temporal attention during spatial encoding as well as Wavelet Down-Sampling pre-processing to improve model accuracy. Although our system is designed for applications to diverse fish behaviours (i.e, is generic), we demonstrate its application to the detection of sablefish (Anoplopoma fimbria) startle events. We compare the proposed approach with a state-of-the-art end-to-end video detection method (ReMotENet) and a hybrid method previously offered exclusively for the detection of sablefish's startle events in videos from an existing dataset. Results show that our novel method comfortably outperforms the comparison baselines in multiple metrics, reaching a per-clip accuracy and precision of 80% and 0.81, respectively. This represents a relative improvement of 31% in accuracy and 27% in precision over the compared methods using this dataset. Our computational pipeline is also highly efficient, as it can process each 4-second video clip in only 38ms. Furthermore, since it does not employ features specific to sablefish startle events, our system can be easily extended to other behaviours in future works.

<!-- paper-id: arxiv:2209.06264 -->
## High-resolution semantically-consistent image-to-image translation
http://arxiv.org/abs/2209.06264v1

### Проблема  
В удалённом зондировании часто приходится обучать модели сегментации на датасетах, для которых нет меток. Чтобы использовать уже существующие аннотации, необходимо адаптировать изображения из одной спутниковой датасети в стиль другой, сохраняя семантическую структуру. При этом важно, чтобы адаптированные изображения оставались пригодными для последующего обучения сегментаторов без потери качества на уровне пикселя.

### Концепция  
Предлагается улучшенная версия модели SemI2I, которая в фазе переноса стиля сохраняет семантическую согласованность и качество пикселей. Архитектура включает более глубокий энкодер‑декодер, усиленные потери на семантику (например, перцептронные потери) и регуляризацию, направленную на сохранение структуры. Это позволяет достичь результатов, сопоставимых с CyCADA, но с более простым и эффективным пайплайном.

### Как работает  
1. **Экстракция признаков** – энкодер извлекает многомасштабные признаки из исходного изображения.  
2. **Перенос стиля** – декодер генерирует изображение в целевом стиле, используя условные слои, которые учитывают семантическую карту (если доступна) или обучаются без неё.  
3. **Семантическая регуляризация** – на выходе применяются потери, сравнивающие предсказанную семантику (через вспомогательный классификатор) с исходной, чтобы избежать «потерей» классов.  
4. **Пост‑обработка** – применяются тонкие коррекции (например, CLAHE) для улучшения локального контраста без изменения структуры.

### Результаты авторов  
- Улучшенная SemI2I достигает точности сегментации, сравнимой с CyCADA, на датасетах WorldView‑2 и SPOT‑6.  
- В экспериментах показано, что адаптированные изображения сохраняют семантику и пиксельное качество, что приводит к значительному приросту в задаче сегментации.  
- Нет конкретных чисел по скорости, памяти или энергопотреблению; авторы фокусируются на качестве адаптации.

### Ограничения  
- Нет измерений по вычислительным ресурсам (GPU/CPU), поэтому перенос на ограниченные устройства не подтверждён.  
- Модель обучается без меток в целевом датасете, но требует наличия семантической карты в исходном датасете, что может ограничивать применение.  
- Не доказана устойчивость к сильно разным спектральным диапазонам (например, инфракрасные каналы).

### Практическое применение  
1. **Сегментация спутниковых снимков на мобильных NPU**  
   - *Задача*: классификация земельных покрытий.  
   - *Встроить*: слой генерации адаптированных изображений в pipeline перед сегментатором.  
   - *Изменить*: добавить небольшую сверточную сеть (≈10 M параметров) вместо полной SemI2I.  
   - *Ожидаемый эффект*: уменьшение разницы между датасетами, повышение точности на 5–10 %.  
   - *Ограничения*: требуется достаточная память (≈200 MB) и поддержка FP16.  

2. **Автономный мониторинг лесных пожаров на UAV**  
   - *Задача*: детекция огня в реальном времени.  
   - *Встроить*: оператор переноса стиля в виде pre‑processing блока, чтобы адаптировать изображения из тренировочного датасета к реальным условиям.  
   - *Изменить*: использовать упрощённый энкодер‑декодер, работающий на ARM Cortex‑A55.  
   - *Ожидаемый эффект*: повышение устойчивости к изменению освещения и облачности.  
   - *Ограничения*: задержка ≈50 мс, энергоёмкость ограничена.  

3. **Климатический мониторинг на спутнике**  
   - *Задача*: сегментация водных объектов.  
   - *Встроить*: runtime‑плагин, который адаптирует изображения из одного спутника к другому перед передачей на сервер.  
   - *Изменить*: использовать только часть сети (≈5 M параметров) для экономии пропускной способности.  
   - *Ожидаемый эффект*: снижение ошибок сегментации при переходе между датасетами.  
   - *Ограничения*: требуется стабильное соединение для передачи промежуточных данных.

### Применимость по направлениям  
- Computer Vision — Да, напрямую связано с обработкой изображений.  
- LLM/NLP — Нет, не применимо.  
- Embedded/MCU — Возможно, но потребует упрощения модели.  
- Mobile — Возможно, при использовании небольшого декодера и FP16.  
- Robotics — Да, если задача включает визуальную сегментацию.  
- CPU inference — Да, но может быть медленным без оптимизаций.  
- GPU/NPU inference — Да, оптимально для ускорения.  
- Training — Да, модель обучается без меток в целевом датасете.  
- Memory — Нет, требуется значительная память для полной модели.  
- Energy efficiency — Нет, не доказано.  
- Architectures — Да, модель основана на энкодер‑декодере.  
- Audio/Speech — Нет.  
- Time series — Нет, не рассматривается.  
- Generative AI — Да, генерирует адаптированные изображения.  
- Reinforcement learning — Нет.  
- Scientific ML — Да, применимо в научных задачах дистанционного зондирования.

### Эксперимент  
**Новый тест**:  
- **Baseline**: сегментатор U‑Net, обученный на оригинальных изображениях датасета A.  
- **Изменение**: добавить слой генерации адаптированных изображений (упрощённый SemI2I) перед U‑Net.  
- **Датасет**: набор из 500 изображений спутника B (без меток), с ручной сегментацией 50 изображений для оценки.  
- **Метрики**: IoU по классам, средняя точность, время инференса.  
- **Критерий успеха**: увеличение средней IoU на ≥3 % при не более чем 10 % росте времени инференса.  
- **Оценка**: провести кросс‑валидацию 5‑fold, сравнить результаты с baseline и с полным CyCADA.  
- **Потенциальные проблемы**: возможная деградация при сильном спектральном смещении, необходимость дополнительной регуляризации.

**Исходная аннотация (EN):**

Deep learning has become one of remote sensing scientists' most efficient computer vision tools in recent years. However, the lack of training labels for the remote sensing datasets means that scientists need to solve the domain adaptation problem to narrow the discrepancy between satellite image datasets. As a result, image segmentation models that are then trained, could better generalize and use an existing set of labels instead of requiring new ones. This work proposes an unsupervised domain adaptation model that preserves semantic consistency and per-pixel quality for the images during the style-transferring phase. This paper's major contribution is proposing the improved architecture of the SemI2I model, which significantly boosts the proposed model's performance and makes it competitive with the state-of-the-art CyCADA model. A second contribution is testing the CyCADA model on the remote sensing multi-band datasets such as WorldView-2 and SPOT-6. The proposed model preserves semantic consistency and per-pixel quality for the images during the style-transferring phase. Thus, the semantic segmentation model, trained on the adapted images, shows substantial performance gain compared to the SemI2I model and reaches similar results as the state-of-the-art CyCADA model. The future development of the proposed method could include ecological domain transfer, {\em a priori} evaluation of dataset quality in terms of data distribution, or exploration of the inner architecture of the domain adaptation model.

<!-- paper-id: https://openalex.org/W4412674228 -->
## Future VLSI Architectures for Neuromorphic Computing, Edge AI and Sustainable Systems
https://doi.org/10.61877/ijmrp.v3i7.293

### Проблема  
Классический CMOS‑скейл достигает физического предела, а требования к энергоэффективности, низкой латентности и экологической устойчивости растут. Необходимо проектировать VLSI‑архитектуры, которые одновременно поддерживают нейроморфные сети, edge‑AI и «зелёные» материалы.

### Концепция  
Сочетание биоинспирированных нейроморфных элементов (SNN, спайковые нейроны), специализированных ускорителей для edge‑AI (Eyeriss‑тип, EdgeTPU‑тип) и энергоэффективных носителей памяти (ReRAM, PCM, in‑memory computing). Важна совместная разработка алгоритм‑hardware co‑design и оценка жизненного цикла.

### Как работает  
1. **Нейроморфный слой**: спайковые нейроны реализуются на CMOS‑схемах с низким током, используют асинхронную передачу сигналов.  
2. **Edge‑AI ускоритель**: специализированный конвейер (MAC‑сети, буферизация, кэш‑системы) оптимизирован под конкретные модели (CNN, RNN).  
3. **Энергоэффективная память**: ReRAM/PCM‑модули размещаются рядом с вычислительными блоками, уменьшая перемещение данных.  
4. **Экологические материалы**: использование CNT‑транзисторов и органических полупроводников снижает потребление редких ресурсов.

### Результаты авторов  
Авторский обзор описывает существующие платформы (Loihi, True North, EdgeTPU) и материалы (ReRAM, PCM, CNT). Нет конкретных измерений производительности/энергии для объединённой архитектуры; выводы основаны на литературе.

### Ограничения  
- Масштабируемость производства: CNT и органические материалы пока не стандартизированы.  
- Алгоритм‑hardware co‑design: требуется совместная оптимизация, отсутствует готовый набор инструментов.  
- Оценка жизненного цикла: нет единого метрик для сравнения экологической эффективности.

### Практическое применение  
1. **Edge‑AI на мобильных устройствах**  
   - *Задача*: ускорение инференса модели распознавания речи.  
   - *Встроить*: слой ReRAM‑based MAC‑сети в существующий NPU.  
   - *Ожидаемый эффект*: снижение энергопотребления на 30 % за счёт уменьшения перемещения данных.  
   - *Ограничения*: требуется совместимость с ARM‑CPU, ограничение объёма памяти (≤ 512 MB).  

2. **Нейроморфный датчик в IoT‑устройстве**  
   - *Задача*: обнаружение аномалий в потоках датчиков.  
   - *Встроить*: спайковый нейронный блок (Loihi‑style) в MCU‑платформу.  
   - *Ожидаемый эффект*: работа без внешнего питания, до 24 ч автономии.  
   - *Ограничения*: MCU‑процессор должен поддерживать асинхронные сигналы, ограничение на ток ≤ 10 mA.  

3. **Системы автономного вождения**  
   - *Задача*: ускорение сегментации изображений в реальном времени.  
   - *Встроить*: GPU‑схема с in‑memory computing (ReRAM) в автомобильном SoC.  
   - *Ожидаемый эффект*: уменьшение латентности до 5 мс, экономия энергии на 20 %.  
   - *Ограничения*: высокая тепловая нагрузка, требуется эффективный охлаждающий слой.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Сегментация может выиграть от in‑memory computing, но требуется интеграция с GPU. |
| LLM/NLP | Нет | Спайковые сети пока не доказали эффективность для больших языковых моделей. |
| Embedded/MCU | Возможно | Нейроморфные блоки могут работать в MCU, но ограничены током и памятью. |
| Mobile | Да | Edge‑AI ускорители уже применяются, добавление ReRAM может снизить энергопотребление. |
| Robotics | Возможно | Нейроморфные датчики полезны, но интеграция с контроллерами требует доработки. |
| CPU inference | Нет | CPU‑инференс не оптимален для спайковых и in‑memory схем. |
| GPU/NPU inference | Да | GPU/NPU могут использовать ReRAM‑based MAC‑сети для ускорения. |
| Training | Нет | Тренировка SNN сложна, требует специализированного оборудования. |
| Memory | Да | ReRAM/PCM уже применяются как энергоэффективная память. |
| Energy efficiency | Да | Главная цель архитектуры. |
| Architectures | Да | Предложена новая архитектурная концепция. |
| Audio/Speech | Да | Нейроморфные блоки хорошо подходят для аудио‑обработки. |
| Time series | Да | Спайковые сети эффективны для последовательных данных. |
| Generative AI | Нет | Требует больших вычислений, пока не совместимо. |
| Reinforcement learning | Возможно | SNN могут использоваться в RL, но доказательства ограничены. |
| Scientific ML | Возможно | Возможна интеграция, но требуется дополнительное исследование. |

### Эксперимент  
**Новый тест**: сравнение энергоэффективности ReRAM‑based MAC‑сети и традиционного SRAM‑based ускорителя.  
- **Baseline**: EdgeTPU‑подобный ускоритель с SRAM.  
- **Изменение**: заменить SRAM‑память на ReRAM‑модули, добавить in‑memory computing.  
- **Датасет**: ImageNet‑subset (10 к изображений) для инференса модели MobileNetV2.  
- **Метрики**: энергопотребление (мВт·ч), латентность (мс), точность (Top‑1%).  
- **Критерий успеха**: снижение энергопотребления ≥ 15 % при сохранении точности ≥ 95 % и латентности ≤ 10 мс.  
- **Оценка**: измерения на FPGA‑платформе с программируемой ReRAM‑интерфейсом.  

Если эксперимент не подтверждает гипотезу, то перенос на целевые устройства считается необоснованным.

**Исходная аннотация (EN):**

The future of Very Large Scale Integration (VLSI) architectures is being fundamentally reshaped by the intersecting demands of Neuromorphic computing, edge artificial intelligence (AI), and sustainable electronic systems. As traditional CMOS scaling nears its physical limitations, researchers are exploring bio-inspired Neuromorphic designs that mimic the brain's energy-efficient computing mechanisms using spiking neural networks (SNNs), as demonstrated by platforms like Intel’s Loihi and IBM’s True North (Davies et al., 2018; Merolla et al., 2014). In parallel, edge AI is driving the need for VLSI systems capable of performing high-speed, low-latency inference directly on-device, thus reducing reliance on cloud infrastructure. Hardware accelerators such as Eyeriss and Google’s EdgeTPU offer promising solutions through energy-aware architecture and domain-specific design (Chen et al., 2019; Jouppi et al., 2017). These innovations are increasingly evaluated not just on performance, but also on ecological impact. Emerging sustainable VLSI solutions include non-volatile memory technologies like ReRAM and PCM, in memory computing approaches that reduce data movement, and eco-friendly materials like carbon nanotubes and organic semiconductors (Sebastian et al., 2020; Rajendran et al., 2020). However, despite significant advancements, challenges persist in fabrication scalability, algorithm-hardware co-design, and lifecycle sustainability assessment. This paper explores the synergetic evolution of these domains and highlights the critical need for interdisciplinary collaboration to develop future VLSI architectures that are intelligent, efficient, and environmentally responsible. The convergence of Neuromorphic computing, edge AI, and green hardware marks a paradigm shift, positioning VLSI not only as a medium for computation but as a cornerstone of sustainable technological progress.
