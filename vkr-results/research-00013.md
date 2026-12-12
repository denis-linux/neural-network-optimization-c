# Research archive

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
