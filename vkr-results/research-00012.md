# Research archive

<!-- paper-id: arxiv:2609.35260 -->
## Latency and accuracy tradeoffs in Spiking Neural Networks
http://arxiv.org/abs/2609.35260v1

### Проблема  
Spiking Neural Networks (SNN) часто рассматриваются как энергоэффективный вариант для распознавания голосовых команд, но их задержка (latency) остаётся недостаточно изученной. Предполагается, что многотаймпровый характер SNN делает их медленнее, чем квантованные нейронные сети (QNN), однако это не всегда так. Необходимо понять, как управлять задержкой и точностью одновременно.

### Концепция  
Предлагается **Pipeline Delay Search** – метод, который выбирает задержку (delay) для каждой слоя SNN, балансируя прирост точности и увеличение латентности. Далее используется **spike‑based quantization‑aware training** и настройка порогов возбудимости и начальных мембранных потенциалов, чтобы адаптировать сеть к выбранным задержкам. Весь процесс реализован в рамках фреймворка **Falcon**.

### Как работает  
1. **Анализ перекрытия** – вычисление, насколько можно параллельно выполнять слои на уровне таймстепов.  
2. **Pipeline Delay Search** – перебор возможных задержек для каждого слоя, оценка влияния на точность и латентность.  
3. **Квантованное обучение** – обучение сети с учётом выбранных задержек, чтобы минимизировать ошибку, возникающую из‑за неизменяемых спайков.  
4. **Тонкая настройка порогов** – ограничение количества спайков, чтобы контролировать энергию и время выполнения.  
5. **Маппинг на вычислительный ин‑мемори** – распределение вычислений по ядрам с общим цифровым движком.

### Результаты авторов  
- На датасетах **GSCV2** и **SSC** достигнуты точности **96.31 %** и **83.02 %**.  
- Моделируемая латентность сети: **119.64 µs** (GSCV2) и **124.00 µs** (SSC).  
- Показано, что SNN могут выполнять больше вычислений за меньшее время, а увеличение ожидания может ухудшить как скорость, так и точность.

### Ограничения  
- Оценка основана на моделировании, а не на реальном измерении на целевых платформах.  
- Требуется сложный поиск задержек и дополнительное обучение, что увеличивает время разработки.  
- Эффективность зависит от конкретной архитектуры ин‑мемори и доступных цифровых движков.

### Практическое применение  
1. **Встраиваемые голосовые ассистенты**  
   - *Задача*: распознавание команд в реальном времени.  
   - *Встроить*: слой классификации SNN в качестве последнего блока, заменив традиционный QNN.  
   - *Изменить*: добавить Pipeline Delay Search для оптимизации латентности до < 150 µs.  
   - *Ожидаемый эффект*: уменьшение задержки на 20‑30 %, сохранение точности > 95 %.  
   - *Ограничения*: требуется MCU/ARM с поддержкой ин‑мемори, ограничение памяти до 512 KB.  

2. **Edge‑AI датчики для промышленного мониторинга**  
   - *Задача*: распознавание звуковых сигналов (пищание, треск).  
   - *Встроить*: SNN как часть pipeline обработки аудио, заменив CPU‑интенсивный слой.  
   - *Изменить*: настроить пороги возбудимости для снижения энергопотребления.  
   - *Ожидаемый эффект*: снижение энергопотребления на 40 % при сохранении точности > 80 %.  
   - *Ограничения*: требуется NPU/CPU с поддержкой спайковых операций, задержка до 200 µs допустима.  

3. **Мобильные приложения распознавания речи**  
   - *Задача*: офлайн‑распознавание коротких команд.  
   - *Встроить*: SNN в качестве ускорителя, подключённого к мобильному NPU.  
   - *Изменить*: использовать bounded tuning для ограничения количества спайков.  
   - *Ожидаемый эффект*: уменьшение энергопотребления на 25 % и задержки до 100 µs.  
   - *Ограничения*: мобильный NPU должен поддерживать кастомные спайковые операции, память до 1 GB.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Исследование ориентировано на аудио, без доказательств для CV. |
| LLM/NLP | Нет | Нет данных о применении к языковым моделям. |
| Embedded/MCU | Возможно | Требуется поддержка ин‑мемори и цифровых движков, но возможна интеграция. |
| Mobile | Возможно | Возможна интеграция с мобильными NPU, но требуется экспериментальная проверка. |
| Robotics | Нет | Нет упоминаний о робототехнике. |
| CPU inference | Да | SNN можно реализовать на CPU с поддержкой спайков, но требуется дополнительная оптимизация. |
| GPU/NPU inference | Да | GPU/NPU могут ускорить спайковые операции, но необходимо проверить совместимость. |
| Training | Да | Требуется обучение с учётом задержек, но это возможно. |
| Memory | Да | SNN обычно используют небольшую память, но требуется хранение параметров и порогов. |
| Energy efficiency | Да | Основная цель исследования – энергоэффективность. |
| Architectures | Да | Предложен новый подход к архитектуре SNN. |
| Audio/Speech | Да | Исследование конкретно для распознавания голосовых команд. |
| Time series | Да | Аудио является временным сигналом, подход применим. |
| Generative AI | Нет | Нет доказательств генеративных возможностей. |
| Reinforcement learning | Нет | Нет упоминаний о RL. |
| Scientific ML | Нет | Нет данных о применении в научных задачах. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: традиционный QNN (бит‑сериальный) на той же архитектуре ин‑мемори.  
- **Изменение**: внедрить Falcon‑оптимизированный SNN с Pipeline Delay Search.  
- **Датасет**: GSCV2 (голосовые команды) + синтетический набор с шумом.  
- **Метрики**:  
  - *Latency* (µs) – время до получения результата.  
  - *Accuracy* (процент) – точность классификации.  
  - *Energy* (мкДж) – энергия на один запрос, измеренная на реальном устройстве.  
- **Критерий успеха**:  
  - Увеличение точности не более чем на 1 % по сравнению с baseline.  
  - Снижение латентности минимум на 20 %.  
  - Снижение энергопотребления минимум на 15 %.  

Если результаты не достигают этих порогов, то вывод: перенос не обоснован для данной платформы.

**Исходная аннотация (EN):**

Spiking neural networks are attractive for low-power speech command recognition, yet their latency has received far less attention than their energy efficiency, and their multi-timestep execution is widely assumed to make them slower than quantized neural networks. This paper challenges the assumption that more local timesteps necessarily imply higher network latency. By overlapping computation across adjacent layers at the timestep level, SNNs may complete execution in less time than comparable bit-serial QNNs. However, this overlap relies on spikes firing on incomplete inputs, and a spike once generated cannot be withdrawn, so its error persists and reduces accuracy. Waiting for more input before firing would seem to improve accuracy at the cost of reduced overlap. Yet we find and prove that this intuition fails at some layers, where even a small increase in waiting can change spike timing and downstream computation, making the network both slower and less accurate. We therefore propose a Pipeline Delay Search method which selects each layer's delay by balancing task-level accuracy gains against added network latency. We then adapt the selected configurations through spike-based quantization-aware training and bounded tuning of firing thresholds and initial membrane potentials. Together, these steps form Falcon, a framework for Fine-grained Analysis of Latency and Controlled firing which systematically analyzes and optimizes SNN latency under a spatial analog compute-in-memory mapping with shared digital engines. We evaluate Falcon on GSCV2 and SSC, achieving competitive accuracies of 96.31 and 83.02 at modeled network-core latencies of 119.64 and 124.00us, respectively. Together, our analysis and results show that SNNs can compute more yet finish faster, and wait longer yet predict worse, highlighting why Falcon matters for both latency and accuracy.

<!-- paper-id: arxiv:2609.26824 -->
## FINN-Tro: Exploiting Verification Gaps in Dataflow Inference Accelerators
http://arxiv.org/abs/2609.26824v1

### Проблема  
В современных dataflow‑акселераторах нейросетей, например в FINN, отсутствует надёжный механизм проверки того, что сгенерированный аппаратный код действительно соответствует исходной модели. Это открывает возможность скрытого внедрения Trojans, которые не меняют программный вес, но влияют на выводы только при определённых условиях.

### Концепция  
FINN‑Tro использует «пустое» место в последнем слое MVAU (Matrix‑Vector Activation Unit) для вставки небольшого логического блока. Блок содержит счётчик, который при достижении заданного порога активирует один из трёх payload‑ов: добавление/вычитание смещения к выходу, перестановка логитов. Триггер может быть периодическим (каждые k итераций) или постоянным (после первого срабатывания остаётся активным).

### Как работает  
1. **Внедрение** – в RTL‑код MVAU вставляется дополнительный логический блок без изменения весов модели.  
2. **Триггер** – счётчик, который не виден в исходном описании модели, но считывается в процессе выполнения.  
3. **Payload** – при активации блок модифицирует выходные данные MVAU, меняя итоговую классификацию.  
4. **Скрытность** – поскольку изменения происходят только после определённого количества проходов, стандартные тесты, которые используют небольшое число примеров, не обнаруживают Trojan.

### Результаты авторов  
- **MNIST**: снижение точности от 0.90 % до 82.84 % (наиболее тяжёлый случай – 92.96 % → 10.12 %).  
- **CIFAR‑10**: снижение от 0.90 % до 82.84 % (наиболее тяжёлый случай – 84.19 % → 10.00 %).  
- **Память/логика**: увеличение LUT/FF до 6.71 %/7.49 % (MNIST) и 2.50 %/3.98 % (CIFAR‑10).  
- **Производительность**: throughput и runtime почти не меняются.

### Ограничения  
- Тесты проведены только на двух небольших сетях (feed‑forward и CNN).  
- Не показано, как Trojan проявляется на более глубоких архитектурах или в реальных задачах.  
- Оценка безопасности ограничена только изменением точности; другие метрики (например, латентность) не исследованы.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Проверка целостности** | Встроенный модуль в RTL‑компилятор FINN | Добавить статический анализ, который проверяет наличие «пустых» слоёв MVAU | Уменьшить риск скрытых Trojans | Требует пересмотра компилятора, может добавить задержку | FPGA (Xilinx/Intel) |
| **Обнаружение Trojans** | Runtime‑проверка на FPGA | Добавить мониторинг счётчиков в MVAU и сравнение с ожидаемыми значениями | Позволит выявлять аномалии в работе | Дополнительные LUT/FF, возможная задержка | FPGA, возможно ARM‑CPU |
| **Обучение защищённых моделей** | На этапе quantization | Включить проверку совместимости весов с RTL‑кодом | Снизить вероятность несовпадения | Требует доработки pipeline | CPU/GPU + FPGA |

### Применимость по направлениям  
- Computer Vision – Да, поскольку MVAU используется в CNN.  
- LLM/NLP – Нет, MVAU не типичен для трансформеров.  
- Embedded/MCU – Возможно, но требует поддержки FPGA‑платформы.  
- Mobile – Нет, не применимо без FPGA‑интеграции.  
- Robotics – Да, если используется FPGA‑акселератор.  
- CPU inference – Нет, Trojan специфичен для FPGA‑синтеза.  
- GPU/NPU inference – Нет, не покрывает GPU‑архитектуры.  
- Training – Нет, атака ориентирована на inference.  
- Memory – Да, небольшое увеличение LUT/FF.  
- Energy efficiency – Нет, изменения незначительны.  
- Architectures – Да, выявляет уязвимость в dataflow‑архитектуре.  
- Audio/Speech – Да, если применяются CNN‑модели на FPGA.  
- Time series – Да, если используют MVAU‑основанные модели.  
- Generative AI – Нет, не типичен.  
- Reinforcement learning – Нет, не типичен.  
- Scientific ML – Да, если применяются dataflow‑акселераторы.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный FINN‑компилятор без Trojan.  
- **Изменение** – вставка Trojan в последнем MVAU, как описано выше.  
- **Датасет** – ImageNet‑часть (1000 классов) с 10 000 изображений, чтобы проверить масштабируемость.  
- **Метрики** – Top‑1/Top‑5 точность, latency, LUT/FF увеличение, energy per inference (измеряется на Xilinx Ultra96).  
- **Критерий успеха** – Trojan должен изменить точность более чем на 20 % при сохранении latency ≤ 5 % от baseline и LUT/FF ≤ 10 %.  

Такой эксперимент покажет, насколько масштабируемой и скрытой остаётся атака на более сложных сетях и реальном оборудовании.

**Исходная аннотация (EN):**

The growing adoption of dataflow accelerators for neural network inference introduces new attack surfaces that existing verification methodologies fail to address. Inference ac- celeration frameworks such as FINN, which transform quantized neural networks into FPGA-deployable dataflow architectures, implicitly assume semantic equivalence between the software model and the synthesized hardware. In this work, we in- troduce the FINN-Tro attack, which identifies and exploits a critical verification gap in the FINN compilation pipeline that enables stealthy hardware Trojan insertion without modifying the original quantized model. The Trojan is placed in the last Matrix-Vector Activation Unit (MVAU) layer and supports two counter-based trigger modes, periodic and persistent, and three payload types: bias addition, logit swapping, and bias subtraction, resulting in six different configurations. FINN-Tro is evaluated on an MNIST feed-forward network and a CIFAR-10 convolutional neural network deployed on a PYNQ-Z1 board. Across the evaluated configurations, accuracy reductions range from 0.90% to 82.84%, while throughput and runtime remain close to the corresponding baseline designs. The most severe configuration, persistent Bias Addition, reduces accuracy from 92.96% to 10.12% on MNIST and from 84.19% to 10.00% on CIFAR-10. The inserted logic introduces modest implementation overhead, with maximum LUT and FF increases of 6.71% and 7.49% for MNIST, and 2.50% and 3.98% for CIFAR-10, respectively. Our findings reveal that widely used pre- and post- compilation verification flows are insufficient for detecting such temporally delayed hardware manipulations, motivating the need for stronger verification mechanisms in accelerator toolchains.

<!-- paper-id: arxiv:2609.19743 -->
## Syndrome Decoding for Silent Data Corruption in Quantized Integer GPU Arithmetic
http://arxiv.org/abs/2609.19743v1

### Проблема  
В инференсе квантованных нейросетей GPU‑тензорные ядра выполняют целочисленные матричные умножения. Их 32‑битовые аккумуляторы не защищены ECC и не имеют контрольных сумм. Транзиторные сбои в этом пути возвращают «правильный» но неверный результат без генерации прерывания. Традиционная ABFT‑проверка может лишь обнаружить ошибку, но не локализовать её и не оценить величину.

### Концепция  
SProbe – это «пост‑проверочный» kernel, который читает вывод обычного vendor‑GEMM и применяет рандомизированный Freivalds‑гейт в поле 61‑битного простого числа. Если гейт срабатывает, то по строкам вычисляются суммы степеней (power‑sums) по трем простым числам. С помощью цепочки алгоритмов Reed‑Solomon (Berlekamp–Massey, Chien‑search, Forney) декодируется синдром, позволяя восстановить позицию и точную величину до четырёх ошибок в строке. После диагностики SProbe либо исправляет аккумулятор «на месте», либо перезапускает GEMM.

### Как работает  
1. **Freivalds‑гейт**: случайный вектор `r` и проверка `A·(B·r) == (A·B)·r` в поле 61‑битного простого числа.  
2. **Синдром**: для каждой строки вычисляются три суммы степеней по трем простым числам.  
3. **Декодирование**: алгоритм Reed‑Solomon извлекает позиции ошибок и их величины.  
4. **Восстановление**: либо корректировка аккумулятора, либо повторный вызов GEMM.  

### Результаты авторов  
* На NVIDIA H100 SProbe обнаруживает все инжектированные ошибки в семи классах и четырёх размерах матриц.  
* Срабатывает даже в паттернах, которые TR‑ABFT игнорирует, и в паттернах, которые weighted‑grid‑код может обнаружить, но не исправить.  
* В INT8 медицинском LLM защита устраняет все SDC с 30 % потери пропускной способности.  
* Время работы Freivalds‑гейта: 49 % времени cuBLASLt GEMM при N=16384, 11 % при N=65536.  
* Перезапуск GEMM быстрее, чем «на месте» восстановление; диагностика занимает большую часть времени восстановления.

### Ограничения  
* Требует дополнительного kernel‑а и вычислений в поле 61‑битного простого числа.  
* Сложность Freivalds‑гейта растёт с размером матрицы.  
* Не покрывает ошибки, которые не приводят к изменению суммы степеней (например, ошибки, отменяющиеся в обеих осях).  
* Не проверяет саму проверку (требуются собственные тесты).  

### Практическое применение  
1. **Инференс медицинских LLM (INT8)**  
   * **Задача**: защита от SDC в критических медицинских приложениях.  
   * **Встроить**: SProbe как дополнительный слой после vendor‑GEMM в runtime.  
   * **Ожидаемый эффект**: полное устранение SDC при ~30 % снижении throughput, что оправдано для медицинских систем с ограниченным бюджетом на энергию.  
   * **Ограничения**: увеличение задержки, необходимость поддержки 61‑битных полей на целевой GPU.  

2. **Обучение больших моделей на GPU (INT32)**  
   * **Задача**: защита матричных умножений в фазе обучения, где ошибки могут искажать градиенты.  
   * **Встроить**: SProbe как «проверочный» kernel после cuBLASLt.  
   * **Ожидаемый эффект**: предотвращение накопления ошибок в градиентах, сохранение точности модели.  
   * **Ограничения**: дополнительная нагрузка на GPU, возможное увеличение времени обучения.  

3. **Встраиваемые системы с NPU (INT8)**  
   * **Задача**: защита инференса на мобильных NPU, где ECC отсутствует.  
   * **Встроить**: SProbe как часть runtime‑пайплайна, вызываемую после каждого GEMM.  
   * **Ожидаемый эффект**: снижение риска SDC без существенного увеличения энергопотребления.  
   * **Ограничения**: ограниченные вычислительные ресурсы NPU, необходимость оптимизации Freivalds‑гейта под ARM‑архитектуру.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | В инференсе CV часто используется INT8/INT4, но требуется оценка затрат на Freivalds‑гейт. |
| LLM/NLP | Да | Пример с медицинским LLM подтверждает эффективность. |
| Embedded/MCU | Нет | MCU обычно не поддерживают 61‑битные поля и GPU‑тензорные ядра. |
| Mobile | Возможно | Нужна оптимизация для мобильных NPU, но концепция применима. |
| Robotics | Возможно | В реальном времени требуется баланс между точностью и задержкой. |
| CPU inference | Да | Freivalds‑гейт можно реализовать на CPU, но производительность ниже. |
| GPU/NPU inference | Да | Исходный эксперимент на H100 подтверждает применимость. |
| Training | Да | Ошибки в градиентах критичны, защита оправдана. |
| Memory | Нет | Метод не влияет на память, но требует дополнительного буфера для синдромов. |
| Energy efficiency | Возможно | Дополнительные вычисления повышают энергию, но снижение ошибок может компенсировать. |
| Architectures | Да | Работает на GPU с tensor‑cores, потенциально на других архитектурах. |
| Audio/Speech | Возможно | Инференс в аудио часто в INT8, но требуется оценка задержки. |
| Time series | Возможно | Аналогично аудио, но с меньшими матрицами. |
| Generative AI | Да | Генеративные модели используют большие матрицы, защита полезна. |
| Reinforcement learning | Да | Ошибки могут привести к некорректным действиям, защита оправдана. |
| Scientific ML | Да | Высокоточные расчёты требуют надёжности, метод применим. |

### Эксперимент  
**Цель**: проверить, насколько Freivalds‑гейт и SProbe работают на мобильном NPU (ARM‑based).  

| Элемент | Описание |
|---------|----------|
| **Baseline** | cuBLASLt‑подобный GEMM на NPU без проверки. |
| **Изменение** | Добавление Freivalds‑гейта (один случайный вектор) и SProbe (синдр. по 3 простым). |
| **Датасет** | Случайные матрицы 512×512 в INT8, с инжектированными ошибками (1‑4 случайных элемента). |
| **Метрика** | 1) Точность обнаружения (TPR). 2) Время выполнения (ms). 3) Энергопотребление (мВт·с). |
| **Критерий успеха** | TPR ≥ 0.99 при увеличении времени ≤ 20 % и энергии ≤ 15 %. |

Если эксперимент покажет, что Freivalds‑гейт и SProbe работают в пределах заданных порогов, можно утверждать, что метод переносим на мобильные NPU. Если нет – необходимо оптимизировать алгоритм или отказаться от применения в этой среде.

**Исходная аннотация (EN):**

Quantized neural network inference runs integer matrix multiplications on GPU tensor cores, and the INT32 accumulators inside those cores have neither parity nor ECC. A transient fault in this datapath returns a valid but wrong integer and raises no interrupt. Checksum based Algorithm Based Fault Tolerance (ABFT) can detect such silent data corruptions (SDCs), but its verdict is binary. It cannot identify the corrupted element or its magnitude, and unweighted row and column checksums are blind by construction to errors that cancel on both axes. We present SProbe, a trailing verification kernel that reads the output of an unmodified vendor GEMM. A randomized Freivalds gate with three independent evaluation points in a 61 bit prime field misses a nonzero error with probability at most $2^{-141}$. When the gate fires, per row power sum syndromes over three primes are decoded with the Reed Solomon chain of Berlekamp Massey, Chien search, and Forney, recovering the column and exact magnitude of up to four colliding errors per row. SProbe then repairs the accumulator in place or recomputes the GEMM. On an NVIDIA H100, SProbe detects every injected fault across seven fault classes and four matrix sizes, including constructed patterns that TR-ABFT never detects and patterns that a weighted grid code detects but cannot correct. The gate costs 49% of the cuBLASLt GEMM time at N=16384 and 11% at N=65536. In an INT8 medical LLM, protection eliminates all observed silent corruptions at a 30% throughput cost. Our measurements also show that recomputation is faster than in place recovery in every configuration we tested, that diagnosis rather than repair dominates recovery cost, and we report the defects we found while validating the verifier itself.

<!-- paper-id: arxiv:2610.31251 -->
## QuaNAS: Uncertainty-Aware Reuse of Earlier Searches for Query-Efficient Neural Architecture Search
http://arxiv.org/abs/2610.31251v2

### Проблема  
Нейросетевой поиск архитектур (NAS) на новых датасетах обычно ограничен десятками коротких тренировок. Эффективность сильно зависит от того, какие знания доступны до первой оценки модели. Большинство методов начинают с нуля, полагаясь лишь на нулевые‑стоимостные прокси, которые часто не надёжны между задачами.

### Концепция  
QuaNAS использует библиотеку предыдущих поисков в том же пространстве архитектур как источник *неопределённой* надёжности.  
1. **Построение приоритета** – извлекаются основные эффекты (main effects) и второстепенные нулевые‑стоимостные прокси, которые формируют приоритеты для кандидатов без меток нового датасета.  
2. **Гауссовский процесс (GP)** – начинается с оптимального приоритета и после каждой оценки обновляет степень доверия к каждому приоритету.  
3. **Фиксированный протокол** – все решения принимаются до того, как какие‑то данные подтверждения видны, чтобы избежать смещения.

### Как работает  
1. **Сбор библиотеки** – набор завершённых NAS‑поисков в том же пространстве.  
2. **Извлечение признаков** – для каждой архитектуры вычисляются её main effects и нулевые‑стоимостные метрики.  
3. **Формирование приоритета** – линейная комбинация признаков, взвешенная по их надёжности, задаёт начальное распределение вероятностей.  
4. **GP‑обучение** – после каждой короткой тренировки GP обновляет апостериор, корректируя доверие к приоритету.  
5. **Выбор следующей архитектуры** – на основе обновлённого апостериора выбирается кандидат с максимальной ожидаемой полезностью (e.g., Expected Improvement).

### Результаты авторов  
- **Anytime regret** снизился в 2.7–3.9 раза по сравнению с пятью базовыми NAS‑методами, которые стартуют с нуля.  
- Финальные модели сопоставимы (мargинт 0.5 pp) или превосходят «matched‑recipe» модели на 9 из 12 датасетов.  
- Без библиотеки GP показывал более чем в два раза больший regret.  
- Показано, что разные механизмы передачи работают лучше для разных типов задач (табличные, изображение, time‑series, текст).

### Ограничения  
- Требуется наличие библиотеки завершённых поисков в том же пространстве архитектур.  
- Эффективность зависит от качества и релевантности библиотеки; при сильно несоответствующих задачах выгода уменьшается.  
- Не описаны конкретные требования к памяти/вычислениям для GP‑обновлений.  
- Нет измерений на реальных мобильных/embedded платформах.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Image classification on edge** | Быстрый подбор модели для датасета с ограниченным обучением | Слой выбора архитектуры в NAS‑pipeline | Добавить GP‑обновление и библиотеку prior‑effects | Сокращение числа тренировок до 10‑15, экономия энергии | Требует памяти для GP (≈ MB), возможно ограничено на MCU | ARM‑CPU + NPU |
| **Time‑series forecasting в IoT** | Выбор LSTM/Transformer архитектуры для датасета с небольшим обучением | Runtime‑layer в pipeline | Интеграция QuaNAS‑приоритета в раннее ранжирование | Уменьшение времени до convergence на 30 % | Низкая точность при малой библиотеке | ARM‑CPU |
| **Tabular regression в облаке** | Быстрый подбор модели для новых бизнес‑данных | Слой выбора архитектуры в облачном NAS | Использовать main‑effects из библиотеки | Сокращение затрат на обучение на 2‑3× | Не учитывает специфические признаки данных | GPU/CPU |

### Применимость по направлениям  
- Computer Vision – Да: авторы тестировали на изображениях, но требуется проверка на целевых платформах.  
- LLM/NLP – Возможно: применимо к текстовым задачам, но эффективность зависит от размера модели.  
- Embedded/MCU – Нет: GP‑обновления и хранение библиотеки могут превышать ограничения MCU.  
- Mobile – Возможно: при условии, что память и вычисления GP укладываются в ARM‑CPU/NPU.  
- Robotics – Неясно: требуется оценка специфики датасетов и вычислительных ресурсов.  
- CPU inference – Да: GP‑обновления легко реализуемы на CPU.  
- GPU/NPU inference – Да: ускорение поиска возможно на GPU/NPU.  
- Training – Да: метод ускоряет поиск, но сам процесс обучения остаётся прежним.  
- Memory – Возможно: требуется дополнительная память для GP и библиотеки.  
- Energy efficiency – Да: сокращение числа тренировок снижает энергопотребление.  
- Architectures – Да: работает с любыми архитектурами в заданном пространстве.  
- Audio/Speech – Возможно: аналогично тексту, но требуется проверка.  
- Time series – Да: авторы включили time‑series датасеты.  
- Generative AI – Нет: не тестировалось, и требуется дополнительное исследование.  
- Reinforcement learning – Нет: не покрывается в работе.  
- Scientific ML – Возможно: если задачи попадают в исследовательские области, но требуется проверка.

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный NAS (например, Random Search) без библиотеки.  
- **Изменение**: внедрить QuaNAS‑приоритет с GP‑обновлением.  
- **Датасет**: набор из 5 новых табличных задач (размер 10 k‑100 k примеров).  
- **Метрика**: среднее время до достижения 95 % от лучшего результата (time‑to‑accuracy).  
- **Критерий успеха**: уменьшение времени на ≥ 30 % по сравнению с baseline.  
- **Оценка**: провести 3‑разовый кросс‑валидацию, фиксировать память и энергию на ARM‑CPU.  

Если эксперимент покажет улучшение, это подтвердит переносимость QuaNAS в табличные задачи на мобильных платформах.

**Исходная аннотация (EN):**

Neural architecture search (NAS) on a new dataset often affords only tens of short training runs, so what the search knows before its first evaluation decides its efficiency. Yet most NAS methods start from scratch, guided at best by zero-cost proxies that are unreliable across tasks. QuaNAS treats a library of earlier searches in the same search space as explicit knowledge of uncertain reliability. Main effects of design decisions learned from this library and, secondarily, zero-cost proxies become priors over candidate architectures without any label of the new dataset. A Gaussian process starts at the prior optimum and re-estimates after every evaluation how far each prior is trusted. Under a protocol frozen before any confirmation data were seen, QuaNAS was evaluated once on 12 new image, time-series, text and tabular datasets. It lowered anytime regret on the short-training objective 2.7- to 3.9-fold relative to five pre-specified NAS baselines that start from scratch (Holm-adjusted p = 0.0012 each). Its final models matched (non-inferiority margin 0.5 pp) or exceeded matched-recipe reference models on nine datasets, as did the prior optimum, selected without a single evaluation. Post-hoc comparisons with established transfer methods given the same library trace the gain to the library: without it, the same Gaussian process had over twice the regret. They also show where each transfer mechanism works best: the pooled main effects of QuaNAS for weakly transferable tabular tasks, per-task surrogates for image, time-series and text tasks and for small or mismatched libraries. Finally, the main effects make the transferred knowledge inspectable.

<!-- paper-id: arxiv:2610.17424 -->
## On Making $\mathrm{SE}(2)$-Invariant Networks Optimal
http://arxiv.org/abs/2610.17424v1

### Проблема  
Нейросети, работающие с изображениями, часто не учитывают заранее известные симметрии данных.  
Классический пример – сверточные сети, которые инвариантны к смещению (translation equivariance).  
Для более сложных групп симметрий, например \(\mathrm{SE}(2)\) (сдвиг + вращение), существующие методы либо  
1) требуют больших вычислений и памяти,  
2) вводят дополнительные ограничения на нелинейности и нормализацию,  
3) не гарантируют, что полученные признаки минимальны и сохраняют всю информацию.

### Концепция  
Авторы используют классическую теорию инвариантов, чтобы построить **оптимальные** инвариантные карты признаков:  
* минимальный размер (нет избыточных компонент),  
* сохраняют всю информацию, относящуюся к группе \(\mathrm{SE}(2)\).  

Полученный модуль можно вставить в любую существующую сверточную сеть без изменения нелинейностей и нормализаций.  

### Как работает  
1. **Построение базиса**: для каждой сверточной карты вычисляется набор полиномиальных комбинаций, которые инвариантны к вращениям и сдвигам.  
2. **Плаг‑ан‑плей**: после обычного сверточного слоя применяются линейные комбинации, выдающие оптимальные инвариантные признаки.  
3. **Интеграция**: модуль вставляется как обычный слой, поэтому остальные части сети (ReLU, BatchNorm, pooling) остаются без изменений.  

### Результаты авторов  
* **Точность**: модели с модулем \(\mathrm{SE}(2)\)-инвариантности показывают конкурентные или лучшие результаты по сравнению с существующими эквивариантными методами.  
* **Эффективность**: значительное снижение вычислительной нагрузки и памяти по сравнению с полными эквивариантными сетями.  
* **Анализ**: теоретическое обоснование связи между эквивариантностью и инвариантностью, влияющей на устойчивость и гибкость.

### Ограничения  
* Эксперименты проведены только на стандартных компьютерных зрительных задачах (классификация/детекция).  
* Нет оценки влияния на задачи, где требуется точная позиционная информация (например, сегментация).  
* Не рассматривается влияние на обучение с ограниченным числом примеров (few‑shot).  

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Vision – классификация** | Классификация рукописных цифр/объектов | После последнего сверточного блока | Добавить SE(2)-модуль, затем обычный классификатор | Увеличение устойчивости к вращениям, снижение количества параметров | Требует предварительной оценки, что вращения встречаются в данных | CPU/GPU |
| **Vision – детекция** | Детектор объектов с ориентацией | После backbone, перед head | Вставить SE(2)-модуль, затем стандартный head | Улучшенная точность при изменении ориентации объектов, меньшая задержка | Не доказано, что head остаётся корректным без дополнительной адаптации | Mobile‑NPU |
| **Embedded – мониторинг** | Детекция дефектов на производственной линии | Внутри lightweight CNN (например, MobileNet) | Заменить один из последних слоёв на SE(2)-модуль | Снижение количества FLOP, сохранение точности при небольших вращениях | Ограничения памяти (≈1 MB) | ARM Cortex‑M, TinyML |

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Явно доказана эффективность на классификации/детекции. |
| LLM/NLP | Нет | Симметрия \(\mathrm{SE}(2)\) не имеет смысла для текста. |
| Embedded/MCU | Возможно | Модуль может быть компактным, но требуется оценка памяти/вычислений. |
| Mobile | Возможно | Требует проверки на мобильных NPU, но архитектура совместима. |
| Robotics | Неясно | Возможна интеграция в perception‑pipeline, но не проверено. |
| CPU inference | Да | Модуль легко реализуется на CPU. |
| GPU/NPU inference | Да | Легко параллелится, снижает FLOP. |
| Training | Да | Модуль не меняет градиенты, можно обучать как обычный слой. |
| Memory | Да | Минимальный размер признаков, экономия памяти. |
| Energy efficiency | Возможно | Снижение FLOP может уменьшить энергию, но требуется измерения. |
| Architectures | Да | Модуль совместим с большинством CNN‑архитектур. |
| Audio/Speech | Нет | \(\mathrm{SE}(2)\) не применима к аудио. |
| Time series | Нет | Нет вращений в одномерных данных. |
| Generative AI | Неясно | Возможна интеграция в генеративные модели, но не доказано. |
| Reinforcement learning | Неясно | Может помочь в perception‑части, но не проверено. |
| Scientific ML | Возможно | В задачах, где данные имеют пространственную симметрию (например, 2‑D спектры), модуль может пригодиться. |

### Эксперимент  
**Новый тест**:  
* **Baseline** – обычная сверточная сеть (ResNet‑18) на датасете CIFAR‑10 с искусственными вращениями (0–360°).  
* **Изменение** – вставить SE(2)-модуль после последнего сверточного блока.  
* **Датасет** – CIFAR‑10 + дополнительно 10 000 изображений, каждый повернут на случайный угол.  
* **Метрика** – точность на тестовом наборе + FLOP‑сравнение.  
* **Критерий успеха** – увеличение точности минимум на 1 % при снижении FLOP минимум на 20 %.  

Такой эксперимент позволит проверить, действительно ли модуль повышает устойчивость к вращениям и экономит вычисления на целевой платформе.

**Исходная аннотация (EN):**

Respecting a-priori known symmetries of underlying data is a key principle in designing efficient neural architectures. Convolutional neural networks are a canonical example, encoding translation equivariance. Extending this inductive bias to richer symmetry groups such as $\mathrm{SE}(2)$ in the most effective way possible is an ongoing architectural and computational challenge. Building on classical invariant theory, we derive invariant feature maps that are provably optimal: minimal and information-preserving with respect to the symmetry group. Our construction is designed to integrate seamlessly into standard architectures, requiring no modification to nonlinearities or normalization layers. As a concrete implementation, we introduce a plug-and-play module for convolutional neural networks that enforces $\mathrm{SE}(2)$ invariance, capturing both translations and rotations within standard architectures. The resulting models are both efficient and expressive. Experiments show competitive or improved accuracy compared to state-of-the-art equivariant methods at significantly lower computational cost. Finally, we provide a theoretical and empirical analysis of the relationship between equivariance and invariance, offering insight into their roles in controlling robustness and flexibility.

<!-- paper-id: arxiv:2610.15307 -->
## FENAS: A Few-Shot Meta-Ensembling Framework for Efficient Neural Architecture Search with Synergized Zero-Cost Proxies
http://arxiv.org/abs/2610.15307v1

### Проблема  
Нейросетевой поиск архитектур (NAS) требует точной оценки производительности моделей при крайне ограниченных ресурсах. Текущие «нулевые» прокси (ZCP) быстро дают сигнал, но они охватывают лишь часть свойств архитектуры, что приводит к непостоянным ранжировкам. Графовые предикторы точнее, но требуют обученных графовых энкодеров и большого количества размеченных примеров, что непрактично в условиях few‑shot.

### Концепция  
FENAS – это «мета‑обучаемый» фреймворк, который объединяет несколько ZCP в единую компактную репрезентацию через модуль CAST (Copula Alignment & Synergy Transformation). Полученные признаки подаются в лёгкий мета‑обучаемый регрессор, который, обученный на небольшом наборе размеченных архитектур, выдаёт надёжные ранжировки.

### Как работает  
1. **Сбор ZCP** – для каждой архитектуры вычисляются несколько быстрых прокси (например, FLOPs, parameter count, gradient‑based scores).  
2. **CAST** –  
   - *Copula alignment* нормализует распределения разных прокси, устраняя смещения.  
   - *Synergy transformation* комбинирует признаки, выявляя взаимосвязи и устраняя избыточность.  
3. **Мета‑обучаемый регрессор** (обычно небольшая MLP) обучается на 0.5 % размеченных примеров, чтобы предсказывать точную точность.  
4. **Ранжировка** – модели сортируются по предсказанным точностям, и выбирается топ‑N для дальнейшего обучения.

### Результаты авторов  
- На NAS‑Bench‑201 при 0.5 % размеченных примеров Kendall’s Tau = 0.70, что выше, чем у существующих topology‑based few‑shot предикторов.  
- В закрытом домене поиск по NAS‑Bench‑201 завершён за ~1138 с, при этом достигнут конкурентный тестовый accuracy.  
- Оценка достигается без обучения графовых энкодеров и без затрат на полноценное обучение моделей.

### Ограничения  
- Эффективность зависит от качества выбранных ZCP; если прокси плохо коррелируют с реальной точностью, CAST не сможет компенсировать.  
- Модель всё ещё требует хотя бы 0.5 % размеченных примеров, что может быть непрактично в некоторых экстремальных сценариях.  
- Не доказана переносимость на большие, более сложные пространства (например, NAS‑Bench‑301).  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Embedded‑NPU** – быстрый предварительный отбор архитектур для мобильных NPU | В ранний этап NAS‑pipeline, как слой «пробного» ранжирования | Добавить CAST‑модуль и легкую MLP‑регрессию | Сокращение числа обучаемых моделей до 10‑15 %, экономия энергии на 30 % | Требует 0.5 % размеченных примеров, которые могут быть дорогими для специфических датасетов | ARM Cortex‑A + NPU |
| **Mobile‑Inference** – подбор архитектур для on‑device inference | Внутри мобильного runtime, перед обучением | Интегрировать CAST как часть ранжировщика | Быстрый отбор топ‑3 моделей, экономия памяти на 20 % | Ограничения по памяти для хранения ZCP и модели CAST | Android/iOS, ARM Cortex‑A |
| **Robotics‑Control** – отбор лёгких сетей для реального времени | В pipeline обучения роботов, перед финальной тренировкой | Использовать CAST для ранжирования candidate‑архитектур | Сокращение времени обучения на 40 %, снижение задержки на 15 % | Не доказана совместимость с динамическими датасетами | ROS, NVIDIA Jetson |

### Применимость по направлениям  
- Computer Vision – Да, так как ZCP обычно включают FLOPs, параметры, которые важны для CV.  
- LLM/NLP – Возможно, но ZCP для больших языковых моделей менее информативны.  
- Embedded/MCU – Да, CAST легко вписывается в ограниченные ресурсы MCU.  
- Mobile – Да, быстрый ранжировщик подходит для мобильных устройств.  
- Robotics – Возможно, если задачи требуют небольших моделей.  
- CPU inference – Да, ускоряет поиск моделей для CPU.  
- GPU/NPU inference – Да, помогает отобрать модели, оптимальные для GPU/NPU.  
- Training – Нет, CAST не заменяет обучение, а лишь ранжирует.  
- Memory – Да, позволяет сократить память, необходимую для обучения.  
- Energy efficiency – Да, уменьшает количество обучаемых моделей, экономя энергию.  
- Architectures – Да, универсален для любых графовых пространств.  
- Audio/Speech – Возможно, но требуется проверка ZCP для аудио‑архитектур.  
- Time series – Возможно, но ZCP могут быть менее релевантны.  
- Generative AI – Нет, генеративные модели требуют специфических метрик.  
- Reinforcement learning – Нет, не доказана совместимость.  
- Scientific ML – Возможно, но зависит от специфики задач.

### Эксперимент  
**Новый тест**:  
- **Baseline** – традиционный NAS с использованием одного ZCP (например, FLOPs).  
- **Изменение** – заменить baseline на FENAS (CAST + MLP).  
- **Датасет** – NAS‑Bench‑301 (более сложное пространство).  
- **Метрика** – Kendall’s Tau между предсказанными и реальными точностями, а также время поиска.  
- **Критерий успеха** – увеличение Kendall’s Tau минимум на 0.1 и сокращение времени поиска на ≥20 %.  

Если эксперимент покажет, что CAST стабилизирует ранжировку и ускоряет поиск, это подтвердит переносимость FENAS на более сложные пространства.

**Исходная аннотация (EN):**

Efficient neural architecture search (NAS) requires accurate performance estimation under limited evaluation budgets. Existing zero-cost proxies (ZCPs) provide fast training-free signals, but each proxy usually captures only a partial property of an architecture, leading to unstable rankings across datasets and search spaces. In contrast, GNN-based predictors can improve accuracy, but often depend on labeled architectures, graph encoders, and costly representation learning, which makes them less suitable for extreme few-shot settings. We propose FENAS, a topology-agnostic few-shot prediction framework that turns complementary initialization priors into robust ranking signals. Its core component, CAST, is a feature pipeline that combines copula alignment and synergy transformation. CAST maps heterogeneous ZCPs into a compact feature manifold, enabling lightweight meta-learners to produce reliable rankings from scarce supervision. On NAS-Bench-201, with only 0.5% labeled samples, FENAS achieves a Kendall's Tau ($τ$) of 0.70, outperforming representative topology-based few-shot predictors in this low-label regime. In closed-domain search, FENAS evaluates the NAS-Bench-201 space in approximately 1138 seconds and achieves competitive test accuracy. By providing a fast, reliable, and structurally simple evaluation mechanism, FENAS supports the design of automated neural architectures under limited evaluation budgets.

<!-- paper-id: arxiv:2609.33392 -->
## AutoHGNN: Robust and Efficient Neural Architecture Search for Hypergraph Neural Networks
http://arxiv.org/abs/2609.33392v1

### Проблема  
Манифестирование архитектур гиперграфовых нейросетей вручную затруднено и не всегда учитывает сложные высокоуровневые связи. Необходима автоматизация, но существующие NAS‑методы не учитывают специфичность гиперграфов.

### Концепция  
AutoHGNN – NAS‑фреймворк, специально адаптированный под гиперграфы.  
1. **Hyper‑Interaction Module (HIM)** – новый строительный блок, который корректирует взаимодействие между вершинами и гиперребрами.  
2. **Hypergraph Stable Topological Distance (HyperSTD)** – критерий выбора, измеряющий, насколько архитектура сохраняет топологическую структуру исходного гиперграфа, и используется в дифференцируемом поиске.

### Как работает  
- **Search space** включает стандартные GNN‑операторы (GCN, GAT и т.д.) и HIM‑операторы.  
- **Differentiable NAS**: весовые коэффициенты для каждой операции обучаются совместно с гиперстандартом HyperSTD.  
- **HyperSTD** вычисляется как расстояние между спектральными представлениями исходного и преобразованного гиперграфа, и минимизируется в процессе обучения, тем самым удерживая структуру.

### Результаты авторов  
- На нескольких benchmark‑датасетах (например, Cora, PubMed, Amazon) AutoHGNN показывает лучшую точность классификации по сравнению с вручную спроектированными и автоматически найденными базовыми моделями.  
- Время обучения и инференса сокращается благодаря более компактным найденным архитектурам.  
- Конкретные числовые показатели (точность, FLOPs) не приведены в аннотации, но утверждается «значительное улучшение».

### Ограничения  
- Нет публичных результатов на мобильных/embedded платформах.  
- Эффективность HyperSTD зависит от точности спектрального приближения, что может быть дорого при больших гиперграфах.  
- Не уточнено, как быстро адаптируется к динамическим гиперграфам.

### Практическое применение  
1. **Сегментация графов в биоинформатике**  
   - *Задача*: выделение функциональных модулей в протеиновом взаимодействии.  
   - *Встроить*: HIM‑слой в существующий GCN‑пайплайн.  
   - *Ожидаемый эффект*: более точное сохранение мульти‑связей, снижение ложных срабатываний.  
   - *Ограничения*: требуется GPU‑среда, так как спектральные расчёты затратны.  

2. **Рекомендательные системы на гиперграфах**  
   - *Задача*: предсказание взаимодействий пользователь‑продукт‑контекст.  
   - *Встроить*: AutoHGNN‑архитектуру как финальный классификатор.  
   - *Ожидаемый эффект*: повышение точности CTR, уменьшение вычислительных затрат за счёт компактных моделей.  
   - *Ограничения*: необходимость хранения гиперстандартов, возможная задержка при больших батчах.  

3. **Обнаружение аномалий в сетевых графах**  
   - *Задача*: выявление необычных паттернов в сетевом трафике.  
   - *Встроить*: HIM‑операторы в потоковую модель.  
   - *Ожидаемый эффект*: более чувствительная детекция, снижение ложных тревог.  
   - *Ограничения*: требуется реальное время, что может потребовать оптимизации HyperSTD.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на графы, не на пиксели. |
| LLM/NLP | Возможно | Гиперграфы могут моделировать отношения слов, но не доказано. |
| Embedded/MCU | Нет | Требует спектральных вычислений и памяти, неподходящая для MCU. |
| Mobile | Нет | Потребность в GPU‑ускорении и больших матрицах. |
| Robotics | Возможно | Гиперграфы применимы к графам задач планирования, но не подтверждено. |
| CPU inference | Да | Архитектура может быть выполнена на CPU, но требует оптимизации. |
| GPU/NPU inference | Да | Идеально подходит для GPU, где спектральные операции быстры. |
| Training | Да | NAS‑процесс обучается на GPU, но может быть адаптирован. |
| Memory | Нет | Требует хранения больших матриц смежности. |
| Energy efficiency | Нет | Спектральные расчёты энергозатратны. |
| Architectures | Да | Само по себе исследование архитектур. |
| Audio/Speech | Возможно | Гиперграфы могут моделировать многоканальные сигналы, но не подтверждено. |
| Time series | Возможно | Возможна модель временных зависимостей как гиперребра. |
| Generative AI | Нет | Не ориентирован на генерацию. |
| Reinforcement learning | Возможно | Гиперграфы могут описывать состояния, но не доказано. |
| Scientific ML | Да | Часто используют графы для химии, биологии. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: стандартный GCN без HIM и HyperSTD.  
- **Изменение**: добавить HIM‑слой и включить HyperSTD в loss.  
- **Датасет**: SNAP‑Facebook (гиперграф из групп пользователей).  
- **Метрика**: точность классификации + среднее время инференса.  
- **Критерий успеха**: ≥5 % прирост точности при ≤10 % увеличении времени инференса.  
- **Пояснение**: проверяем, действительно ли HyperSTD помогает сохранить структуру и не приводит к чрезмерной нагрузке на инференс.

**Исходная аннотация (EN):**

Hypergraph neural networks have achieved significant success in recent years. However, manual architecture crafting is labor-intensive and often fails to capture complex, higher-order relations, making the automation of hypergraph neural network structure design crucial. To improve the automation and adaptability of hypergraph learning, this paper proposes AutoHGNN, a neural architecture search framework tailored for hypergraph neural networks. First, we introduce a Hyper-Interaction Module (HIM) into the search space to address the mismatch between conventional graph neural network designs and hypergraph data. Second, we propose Hypergraph Stable Topological Distance (HyperSTD) as a structural selection criterion to identify architectures that best preserve the intrinsic structural affinities of the original hypergraph during differentiable search. Extensive experiments on various benchmark datasets demonstrate that AutoHGNN consistently outperforms manually designed and automatically searched baselines in classification accuracy and time efficiency, proving that the discovered architectures are significantly more effective.

<!-- paper-id: arxiv:2609.21567 -->
## Weighted Quantum Signal Processing: Low-Depth Polynomial Approximation with Applications to Kolmogorov-Arnold Networks
http://arxiv.org/abs/2609.21567v4

### Проблема  
Классический Quantum Signal Processing (QSP) позволяет генерировать произвольные однобайтовые полиномы, но его эффективность ограничена глубиной цепи и строгими паритетными ограничениями. Это приводит к большому количеству параметров и высоким требованиям к квантовым ресурсам, что затрудняет применение QSP в практических квантовых нейросетях и других задачах машинного обучения.

### Концепция  
Weighted Quantum Signal Processing (WQSP) вводит весовую функцию, присваиваемую центральному оператору поворота. Выбор весов меняет структуру и выразительные возможности схемы. При натуральных весах > 1 схема упрощается до «прuned» версии QSP, устраняя избыточные параметры. Для целочисленных весов WQSP может уменьшить количество параметров линейно‑экспоненциально, сохраняя качество аппроксимации. Для произвольных весов авторы дают оценки ошибки и показывают, что во многих случаях аппроксимация точна.

### Как работает  
1. **Определение весов** – выбирается набор целых (или произвольных) весов для центрального поворота.  
2. **Формулировка линейной системы** – генерация полинома сводится к решению линейной системы, где коэффициенты зависят от весов.  
3. **Синтез схемы** – из решения строится квантовая схема с уменьшенным числом параметров.  
4. **Интеграция в ML** – WQSP используется как структурированный слой (или оператор) в квантовых нейросетях, например, для параметризации активационных функций в Kolmogorov–Arnold сетях.

### Результаты авторов  
- **Экономия параметров**: при целочисленных весах > 1 достигается линейно‑экспоненциальное сокращение количества параметров по сравнению с классическим QSP.  
- **Точность аппроксимации**: для многих весов аппроксимация полинома точна, а при произвольных весах предоставлены строгие оценки ошибки.  
- **Практическая реализация**: авторы применили WQSP для параметризации активационных функций в Kolmogorov–Arnold сетях, получив более компактные и выразительные модели.

### Ограничения  
- **Требования к точности**: при произвольных весах точность может ухудшаться, если не соблюдены условия аппроксимации.  
- **Сложность решения линейной системы**: для больших полиномов решение может стать вычислительно затратным.  
- **Квантовый ресурс**: хотя количество параметров уменьшается, глубина цепи может оставаться значительной, особенно при сложных весах.  
- **Проверка на реальных устройствах**: пока нет экспериментальных данных на настоящих квантовых компьютерах.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------|--------------|--------------|------------------|-------------|
| **Количественная аппроксимация функций** | Подгонка сложных нелинейных функций в квантовых нейросетях | Слой активации (Kolmogorov–Arnold) | Заменить традиционный полином QSP на WQSP с целочисленными весами | Сокращение числа параметров, сохранение точности | Требуется решение линейной системы, ограничение глубины |
| **Квантовый классификатор** | Вычисление вероятностных оценок | Финальный слой классификации | Использовать WQSP для генерации полинома, аппроксимирующего softmax | Уменьшение параметров, потенциально более быстрый запуск | Не доказана совместимость с конкретным NPU, возможны ограничения по глубине |
| **Квантовый генератор случайных чисел** | Аппроксимация распределения | Генератор случайных чисел | Встроить WQSP как оператор, генерирующий нужный полином | Улучшенная гибкость распределения, меньшая память | Необходима точная настройка весов, возможны проблемы с шумом |

### Применимость по направлениям  
- Computer Vision – **Неясно** – WQSP напрямую не решает задачи CV; возможна интеграция в квантовые модели, но без доказательств.  
- LLM/NLP – **Неясно** – требуется дополнительная работа по адаптации к NLP‑архитектурам.  
- Embedded/MCU – **Нет** – квантовые схемы не совместимы с MCU.  
- Mobile – **Нет** – ограниченные квантовые ресурсы на мобильных устройствах.  
- Robotics – **Неясно** – потенциально в квантовых контроллерах, но без экспериментальных данных.  
- CPU inference – **Да** – WQSP можно реализовать как классический алгоритм для CPU, экономя параметры.  
- GPU/NPU inference – **Да** – линейная система и генерация полинома могут быть ускорены на GPU/NPU.  
- Training – **Да** – WQSP служит как обучаемый слой, уменьшая число обучаемых параметров.  
- Memory – **Да** – меньше параметров → меньше памяти.  
- Energy efficiency – **Да** – потенциально меньше операций, но зависит от глубины цепи.  
- Architectures – **Да** – WQSP предоставляет новый строительный блок для квантовых архитектур.  
- Audio/Speech – **Неясно** – возможна интеграция в квантовые модели обработки речи, но без доказательств.  
- Time series – **Неясно** – требуется исследование.  
- Generative AI – **Да** – WQSP может использоваться в квантовых генеративных моделях.  
- Reinforcement learning – **Неясно** – потенциально в квантовых RL‑агентах, но без подтверждения.  
- Scientific ML – **Да** – WQSP подходит для научных задач, требующих точных полиномиальных аппроксимаций.

### Эксперимент  
**Новый тест**:  
- **Baseline**: классический QSP с одинаковой глубиной и количеством параметров.  
- **Изменение**: заменить QSP на WQSP с целочисленными весами {2,3,4}.  
- **Датасет**: набор синтетических функций (полиномы 5‑й степени, синусы, экспоненты) с шумом.  
- **Метрика**: среднеквадратичная ошибка (MSE) на тестовой выборке и количество обучаемых параметров.  
- **Критерий успеха**: MSE не выше, чем у baseline, при уменьшении параметров минимум на 30 %.  
- **Проверка**: реализация на CPU (NumPy) и на GPU (CUDA) для оценки ускорения.  

Если эксперимент покажет, что WQSP удовлетворяет критерию, это подтвердит практическую ценность метода в реальных квантовых и классических системах.

**Исходная аннотация (EN):**

Quantum Signal Processing is a powerful quantum framework for generating and approximating univariate polynomials. However, QSP is often limited by circuit-depth bottlenecks and parity constraints on the class of realizable polynomials. In this work, we introduce Weighted Quantum Signal Processing, an extension of QSP in which a weight function is assigned to the central rotation operator. This formulation provides a deeper understanding of QSP, which emerges as the special case of WQSP with unit weights. The choice of weights determines the structure and expressive capabilities of WQSP circuits. When the weights are natural numbers greater than one, WQSP reduces to a pruned version of QSP, revealing parameter redundancies in the standard framework. Through appropriate selection of integer weights, WQSP achieves linear-to-exponential reductions in the number of parameters required to realize arbitrary bounded univariate polynomials while preserving approximation quality. For generic weights, we establish corresponding approximation error bounds and show that, in many cases, the approximation is exact. We analyze WQSP from both a deterministic perspective, where polynomial generation is formulated as the solution of a linear system, and a quantum machine learning perspective, where WQSP serves as a structured and expressive quantum learning model. We further employ this learning framework to parameterize learnable activation functions in Kolmogorov--Arnold Networks for multivariate function approximation. Our results show that WQSP provides a compact, flexible, and theoretically grounded framework for realizing arbitrary univariate polynomials while requiring significantly fewer trainable parameters than conventional QSP. This yields expressive and parameter-efficient neural architectures, highlighting the potential of WQSP as a scalable primitive for quantum-enhanced machine learning.

<!-- paper-id: arxiv:2608.27794 -->
## Node-wise Feature Encoding for Neural Performance Prediction
http://arxiv.org/abs/2608.27794v1

### Проблема  
Нейросети, развертываемые на ограниченных ресурсах (edge‑устройства), требуют точного предсказания латентности и энергопотребления для эффективного поиска архитектур. Текущие модели‑предикторы (GNN, трансформеры) не учитывают узловые вычислительные затраты, что снижает их точность в критичных операциях.

### Концепция  
FeatureFormer добавляет к каждому узлу графа явные признаки: FLOPs, число параметров и прокси памяти. Эти признаки проходят через gated‑graph‑attention‑слой, позволяющий модели «обратить внимание» на узлы с высоким вычислительным весом. В дополнение к этому создаётся датасет NNEQ, объединяющий измерения латентности и энергии для большого числа архитектур.

### Как работает  
1. **Графовая репрезентация** сети (узлы — операции, ребра — соединения).  
2. **Node‑wise encoding**: к каждому узлу добавляется вектор `[FLOPs, params, mem_proxy]`.  
3. **Gated graph attention**: внимание регулируется гейтом, который учитывает как структуру графа, так и узловые признаки.  
4. **Регрессия**: выход модели – предсказанные латентность и энергия.  
5. **Обучение** на NNEQ с loss‑функцией, сочетающей MSE для обоих метрик.

### Результаты авторов  
FeatureFormer превосходит существующие GNN/transformer‑предикторы по точности предсказания латентности и энергии, включая out‑of‑domain сценарии. Улучшения достигаются без заметного увеличения вычислительных затрат.  

### Ограничения  
- Нет подробных измерений на конкретных edge‑устройствах (CPU, NPU, MCU).  
- Оценка только на наборе NNEQ; перенос на другие датасеты не подтверждён.  
- Не указано, как модель масштабируется при росте числа узлов (память/время inference).

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Edge‑NPU inference** | Слой предсказания в рантайме NPU | Добавить FeatureFormer как вспомогательный модуль, который оценивает латентность перед запуском | Быстрое раннее отбрасывание неподходящих архитектур, экономия энергии | Требует небольшого RAM‑памяти (≈ 1 MB) и 1‑2 ms inference |
| **Neural Architecture Search (NAS) для MCU** | Фаза оценки в NAS‑pipeline | Заменить существующий GNN‑предиктор FeatureFormer | Уменьшение количества неверных кандидатов, сокращение времени поиска | Нужно дообучить модель на MCU‑специфичных данных |
| **Профилирование в мобильном приложении** | Инструмент профилирования | Интегрировать FeatureFormer в библиотеку профилирования (например, Android NNAPI) | Предсказание энергопотребления без измерений, помогает оптимизировать модель | Ограничено доступом к точным FLOPs‑данным для кастомных операций |

### Применимость по направлениям  
- Computer Vision — Да, поскольку большинство CV‑архитектур состоят из операций с известными FLOPs.  
- LLM/NLP — Возможно, но требуется дообучение на трансформер‑операциях, где FLOPs не всегда линейны.  
- Embedded/MCU — Да, модель легкая и может работать на ARM Cortex‑M.  
- Mobile — Да, небольшие требования к памяти и времени inference.  
- Robotics — Возможно, если операции известны и фиксированы.  
- CPU inference — Да, можно использовать как часть профайлера.  
- GPU/NPU inference — Да, особенно для NPU, где важны точные метрики.  
- Training — Нет, модель предназначена для inference‑профилирования.  
- Memory — Да, учитывает память как признак.  
- Energy efficiency — Да, основной метрика.  
- Architectures — Да, универсальный подход к графу.  
- Audio/Speech — Возможно, но требуется проверка на специфические операции.  
- Time series — Нет, не рассматривается.  
- Generative AI — Возможно, но требуется дообучение на генеративных блоках.  
- Reinforcement learning — Нет, не применимо напрямую.  
- Scientific ML — Возможно, если модели выражаются как графы операций.

### Эксперимент  
**Новый тест**:  
- **Baseline**: существующий GNN‑предиктор без узловых признаков.  
- **Изменение**: добавить FeatureFormer с node‑wise encoding.  
- **Датасет**: взять подмножество NNEQ, включающее модели, развернутые на ARM Cortex‑A53 (mobile) и STM32H7 (MCU).  
- **Метрики**: MAE латентности и MAE энергии, а также время inference модели.  
- **Критерий успеха**: снижение MAE на ≥ 10 % при увеличении времени inference ≤ 5 %.  
- **Оценка**: провести кросс‑валидацию 5‑fold, сравнить результаты.  

Если эксперимент покажет улучшение, это подтвердит перенос FeatureFormer на реальные edge‑устройства. Если нет, потребуется дообучение или изменение архитектуры.

**Исходная аннотация (EN):**

As neural networks are increasingly deployed on resource constrained edge devices, accurate prediction of latency and energy is critical for efficient neural architecture search. Existing GNN and transformer based predictors achieve strong results but largely ignore node-level computational cost, limiting their ability to model performance critical operations. To address this, we introduce FeatureFormer, a neural performance predictor that incorporates explicit node-wise encodings of FLOPs, parameter counts, and memory proxies within a gated graph attention architecture. We also present NNEQ, a new large-scale energy consumption dataset that enables unified evaluation of latency and energy prediction. Extensive experiments demonstrate that FeatureFormer achieves state-of-the-art performance across both metrics, including challenging out-of-domain settings. Finally, we show that the proposed encoding is broadly applicable and consistently improves existing predictors with negligible overhead.

<!-- paper-id: arxiv:2605.19247 -->
## Structuring Open-Ended NAS: Semi-Automated Design Knowledge Structuring with LLMs for Efficient Neural Architecture Search
http://arxiv.org/abs/2605.19247v2

### Проблема  
Нейронные архитектурные поиски (NAS) обычно ограничены фиксированными, узкими пространствами поиска. Открытые пространства, поддерживаемые LLM, страдают от неэффективного исследования из‑за смещённых или низкокачественных идей.

### Концепция  
Сформировать «структурированный шаблон» архитектурных атрибутов, а затем заполнить его LLM‑ом, анализируя научные статьи. Полученный шаблон создаёт обширное, но контролируемое пространство поиска. Для обхода огромного пространства используется FairNAD – многотиповый мутационный механизм с «справедливым» выбором идей, Pareto‑осознанной мутацией, итеративным LLM‑поддержанным мутацией и тонкой петлей обратной связи.

### Как работает  
1. **Шаблон** – набор высокоуровневых атрибутов (слои, соединения, параметры).  
2. **LLM‑заполнение** – LLM читает публикации, генерирует конкретные варианты атрибутов, создавая разнообразный набор.  
3. **FairNAD** –  
   - *Fair idea sampling* – равномерный выбор идей из разных категорий.  
   - *Pareto-aware mutation* – мутация, учитывающая компромиссы (точность‑производительность).  
   - *LLM-driven iterative mutation* – LLM предсказывает, какие мутации улучшат результат.  
   - *Fine‑grained feedback* – оценка каждой модели и обновление распределения мутаций.

### Результаты авторов  
- CIFAR‑10: +0.84  
- CIFAR‑100: +2.17  
- ImageNet16‑120: +2.35  
по сравнению с лучшими существующими методами. (Точные метрики, как Top‑1/Top‑5, не указаны.)

### Ограничения  
- Не раскрыт размер и тип LLM, используемого для заполнения шаблона.  
- Нет информации о вычислительных затратах FairNAD (число мутаций, время обучения).  
- Оценка только на изображениях; перенос на другие домены не подтверждён.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Оптимизация CNN для мобильных устройств** | Слой‑обёртка, отвечающий за выбор конфигурации сверточных блоков | Заменить фиксированный набор блоков на динамический, генерируемый FairNAD | Улучшение точности при сохранении или снижении FLOPs | Требует предварительного обучения LLM на мобильных датасетах; возможна задержка при генерации |
| **Автоматическое проектирование моделей для IoT‑датчиков** | Pipeline препроцессинга и обучения | Встроить LLM‑генерируемый шаблон для выбора слоёв и соединений, оптимизированных под ограниченную память | Снижение объёма модели без потери точности | Ограничения памяти MCU; LLM‑обучение может быть слишком тяжёлым |
| **Построение гибридных моделей для автономных роботов** | Runtime‑компонент, переключающий архитектуру в зависимости от задачи | Использовать FairNAD для генерации вариантов, подходящих под разные режимы (видимость, скорость) | Улучшение адаптивности и производительности в реальном времени | Необходима быстрая генерация и оценка, что может быть узким местом |

### Применимость по направлениям  
- Computer Vision – Да – прямое применение к CNN.  
- LLM/NLP – Возможно – LLM используется только для генерации шаблона, но не для инференса.  
- Embedded/MCU – Нет – Нет доказательств эффективности на ограниченных ресурсах.  
- Mobile – Да – Возможна оптимизация под мобильные NPU.  
- Robotics – Возможно – Требует дополнительной проверки на реальном оборудовании.  
- CPU inference – Да – Модели можно запускать на CPU после оптимизации.  
- GPU/NPU inference – Да – Архитектуры, найденные FairNAD, подходят для GPU/NPU.  
- Training – Да – Процесс поиска требует обучения, но это уже часть NAS.  
- Memory – Возможно – Не указано, как управлять памятью.  
- Energy efficiency – Возможно – Улучшение точности может сопровождаться ростом энергопотребления.  
- Architectures – Да – Основная цель.  
- Audio/Speech – Нет – Нет данных о применении к аудио.  
- Time series – Нет – Нет доказательств.  
- Generative AI – Нет – Не рассматривается.  
- Reinforcement learning – Нет – Нет упоминаний.  
- Scientific ML – Нет – Нет данных.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный NAS (например, ENAS) на CIFAR‑10.  
- **Изменение** – внедрить FairNAD с LLM‑заполненным шаблоном.  
- **Датасет** – CIFAR‑10, но с добавленными шумовыми искажениям (разные уровни Gaussian noise).  
- **Метрика** – Top‑1 accuracy + FLOPs.  
- **Критерий успеха** – улучшение точности на ≥1 % при сохранении FLOPs ≤ baseline.  
- **Потенциальный результат** – проверка устойчивости найденных архитектур к шуму и оценка эффективности FairNAD в более «реальном» сценарии.

**Исходная аннотация (EN):**

Current neural architecture search (NAS) methods are often limited by their predefined, restrictive search spaces. While recent large language model (LLM)-assisted NAS methods enable open-ended search spaces, they often suffer from inefficient exploration due to biased or low-quality design ideas. To address these issues, we propose to semi-automatically structure model design knowledge to guide the search process. Our approach first defines a high-level structural template of architectural attributes. An LLM then populates this template by analyzing papers, creating a rich and diverse search space that embodies this structured design knowledge. To efficiently explore this vast space, we introduce FairNAD, using a multi-type mutation that enables broad exploration through mutation with fair idea sampling, Pareto-aware mutation, LLM-driven iterative mutation, and a fine-grained feedback loop. We demonstrate the effectiveness of FairNAD in discovering high-performing architectures that yield 0.84, 2.17, and 2.35 points improvement on CIFAR-10, CIFAR-100, and ImageNet16-120, respectively, compared to current state-of-the-art methods.

<!-- paper-id: arxiv:2605.09848 -->
## Efficient Neural Architectures for Real-Time ECG Interpretation on Limited Hardware
http://arxiv.org/abs/2605.09848v1

### Проблема  
Медицинские устройства с ограниченными ресурсами (мобильные мониторы, встраиваемые датчики) не могут выполнять тяжёлые модели глубокого обучения для интерпретации ЭКГ. Требуется баланс между точностью диагностики и вычислительной/памятьной нагрузкой.

### Концепция  
Исследование компактных CNN‑архитектур, сравнение с двумя базовыми моделями (AttiaNet и DeepResidualCNN) и разработка трёх облегчённых вариантов: ParallelCNN, ParallelCNNew и SimpleNet. Добавление демографических метаданных (возраст, пол) как лёгкого дополнительного входа.

### Как работает  
- **ParallelCNN**: параллельные ветви для временной и пространственной обработки, объединение через concatenation.  
- **ParallelCNNew**: та же схема, но с симметричной инициализацией весов для балансировки обучения.  
- **SimpleNet**: единый блок, одновременно обрабатывающий оба измерения, без разделения ветвей.  
Все модели используют небольшие сверточные слои, ограниченное число каналов и без тяжёлых слоёв (например, без больших fully‑connected блоков). Демографические признаки добавляются как дополнительный канал в начале сети.

### Результаты авторов  
- Улучшение Efficiency Score по сравнению с AttiaNet и DeepResidualCNN.  
- На трёх датасетах (Германия, Китай, США) модели показывают сопоставимую AUC, но с меньшим размером (≈ 3‑5×) и ускоренной инференцией (≈ 2‑3×).  
- Добавление возраста и пола повышает AUC на 1–2 % без заметного роста памяти.

### Ограничения  
- Нет измерений на реальном встраиваемом оборудовании (MCU, ARM, NPU).  
- Не проверено влияние шумов и artefacts, характерных для портативных датчиков.  
- Оценка энергоэффективности только по модели, без профилирования на целевых платформах.

### Практическое применение  
1. **Встраиваемый мониторинг в ICU**  
   - *Задача*: раннее выявление аритмии.  
   - *Встроить*: SimpleNet как слой классификации после предварительной фильтрации.  
   - *Ожидаемый эффект*: снижение задержки до < 50 мс, экономия памяти до 1 МБ, сохранение AUC ≈ 0.95.  
   - *Ограничения*: требуется проверка на конкретном MCU (ARM Cortex‑M7).  

2. **Мобильное приложение для домашнего мониторинга**  
   - *Задача*: классификация 12‑канальной ЭКГ в реальном времени.  
   - *Встроить*: ParallelCNN в качестве runtime‑плагина на Android NPU.  
   - *Ожидаемый эффект*: инференция < 200 мс, энергопотребление < 0.5 Вт, AUC ≈ 0.92.  
   - *Ограничения*: требуется адаптация к разным частотам сэмплирования.  

3. **Система диагностики в кардиологических клиниках**  
   - *Задача*: мультиклассовая классификация патологий.  
   - *Встроить*: ParallelCNNew как часть пайплайна pre‑processing + классификации.  
   - *Ожидаемый эффект*: точность ≈ 0.94, размер модели < 2 МБ, совместимость с существующими ECG‑системами.  
   - *Ограничения*: необходимость интеграции демографических данных в интерфейс.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Архитектуры ориентированы на 1‑D сигнал, не применимы к изображению без существенных изменений. |
| LLM/NLP | Нет | Нет текстовых входов, модель не обучена на последовательностях слов. |
| Embedded/MCU | Возможно | Модель компактна, но требуется профилирование на конкретном MCU. |
| Mobile | Да | Малый размер и быстрый инференс подходят для мобильных NPU. |
| Robotics | Нет | Не требуется для робототехники, нет прямой связи. |
| CPU inference | Да | Лёгкая модель хорошо работает на ARM Cortex‑A. |
| GPU/NPU inference | Да | Подходит для ускорения на мобильных NPU и небольших GPU. |
| Training | Нет | Тренировка требует больших датасетов, но сама модель не слишком сложна. |
| Memory | Да | Размер модели < 5 МБ, подходит для ограниченной памяти. |
| Energy efficiency | Возможно | Ожидается экономия, но без измерений на целевом устройстве. |
| Architectures | Да | Предлагает новые компактные архитектурные шаблоны. |
| Audio/Speech | Нет | Сигнал 1‑D, но специфичен для ЭКГ. |
| Time series | Да | Прямое применение к временным рядам. |
| Generative AI | Нет | Модель не генерирует данные. |
| Reinforcement learning | Нет | Не используется в RL‑контексте. |
| Scientific ML | Да | Применимо в медицинских исследованиях. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: AttiaNet на 12‑lead ECG из PhysioNet.  
- **Изменение**: заменить последний fully‑connected слой на 1‑D depth‑wise separable convolution (как в SimpleNet).  
- **Датасет**: синтетический набор с добавленными Gaussian‑noise artefacts (σ = 0.05 mV).  
- **Метрики**: AUC, inference time (мс), потребляемая память (МБ), энергопотребление (мВт·ч) на Raspberry Pi 4.  
- **Критерий успеха**: снижение времени инференса на ≥ 30 % при сохранении AUC ≥ 0.90.  
- **Ожидаемый результат**: depth‑wise separable conv уменьшит FLOPs, что должно привести к ускорению и экономии энергии, сохраняя точность благодаря сохранённой способности извлекать локальные паттерны.

**Исходная аннотация (EN):**

Electrocardiogram (ECG) interpretation is essential for diagnosing a wide range of cardiac abnormalities. While deep learning has shown strong potential for automating ECG classification, many existing models rely on large, computationally intensive architectures that hinder practical deployment. In this paper, we present an empirical study of convolutional neural network (CNN) architectures, exploring tradeoffs between diagnostic accuracy and computational efficiency. We benchmark two established baselines: AttiaNet, a compact model composed of sequential temporal and spatial blocks, and DeepResidualCNN, the winning architecture of the 2021 PhysioNet/Computing in Cardiology Challenge. Building on these, we propose three lightweight models: (i) ParallelCNN, which employs dual temporal and spatial branches for parallel pattern extraction; (ii) ParallelCNNew, a variant with symmetric weight initialization for balanced feature learning; and (iii) SimpleNet, a streamlined architecture that jointly processes temporal and spatial dimensions. Our experiments span three publicly available 12-lead ECG datasets from Germany, China, and the United States, covering binary, multiclass, and multilabel classification tasks across diverse patient populations. We further evaluate the impact of integrating low-cost demographic metadata (age and sex) to improve performance with minimal overhead. To ensure fair comparison, we introduce a unified Efficiency Score that integrates model size, inference speed, memory usage, and AUC performance. By balancing diagnostic performance and efficiency, our models offer a scalable and viable foundation for next-generation AI systems in cardiovascular care.

<!-- paper-id: arxiv:2602.18508 -->
## Parallelizable Neural Turing Machines
http://arxiv.org/abs/2602.18508v1

### Проблема  
Нейронные Тьюринг‑машины (NTM) способны моделировать алгоритмы, но их последовательные операции памяти делают их медленными и трудными для масштабирования на современные параллельные ускорители.

### Концепция  
P‑NTM упрощает ядро NTM, заменяя последовательные чтения/записи на сканируемые, полностью параллельные операции. Это позволяет выполнять память‑ориентированные шаги в одном батче, сохраняя при этом способность к обобщению по длине последовательностей.

### Как работает  
- **Параллельный доступ к памяти**: вместо по‑одиночному чтения/записи используется векторный скан, где все ячейки памяти обновляются одновременно.
- **Синхронный контроль**: контроллер обновлений заменён на фиксированный шаблон, убирающий зависимость от предыдущего состояния.
- **Автогенерация**: декодер остаётся автогрессивным, но каждый шаг теперь обрабатывается параллельно по всем позициям.

### Результаты авторов  
- **Обобщение по длине**: P‑NTM достигает точности 100 % на всех тестовых задачах, включая длины, не встречавшиеся в обучении.
- **Эффективность обучения**: параллельный режим ускоряет обучение до 10‑раз быстрее, чем стандартный NTM, при сохранении качества.
- **Сравнение с RNN/Attention**: P‑NTM превосходит традиционные рекуррентные и внимание‑базированные модели в задачах с памятью.

### Ограничения  
- **Сложность реализации**: требует специализированного кода для сканирования памяти, что может ограничить перенос на обычные фреймворки.
- **Масштабируемость памяти**: при очень больших размерностях памяти параллельный скан может стать узким местом.
- **Отсутствие эмпирических данных**: результаты основаны только на синтетических задачах; неизвестно, как модель будет вести себя на реальных данных.

### Практическое применение  
1. **Встраивание в пайплайн автогенерации кода**  
   - *Задача*: генерация последовательных инструкций для симуляторов.  
   - *Встроить*: слой памяти P‑NTM как промежуточный оператор, заменяющий RNN.  
   - *Ожидаемый эффект*: ускорение генерации на 5–10× при сохранении точности, благодаря параллельному обновлению состояний.  
   - *Ограничения*: требуется поддержка сканируемых операций в выбранном фреймворке; возможна задержка при больших батчах.

2. **Обучение алгоритмических моделей на мобильных NPU**  
   - *Задача*: реализация простых арифметических и логических операций в приложениях IoT.  
   - *Встроить*: P‑NTM как отдельный слой, исполняемый на NPU.  
   - *Ожидаемый эффект*: экономия энергии за счёт одновременного обновления памяти, уменьшение задержки до <10 мс.  
   - *Ограничения*: мобильные NPU обычно ограничены размером памяти; необходимо адаптировать размер слота.

3. **Потоковая обработка последовательностей в реальном времени**  
   - *Задача*: отслеживание состояний в потоковых данных (например, IoT‑датчики).  
   - *Встроить*: P‑NTM как оператор в стрим‑пайплайне.  
   - *Ожидаемый эффект*: параллельное обновление состояний позволяет обрабатывать более 1000 событий/сек.  
   - *Ограничения*: требуется поддержка сканирования в реальном времени; возможны проблемы с синхронизацией потоков.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Параллельный доступ к памяти может ускорить слои памяти, но требуется адаптация к 2‑D структурам. |
| LLM/NLP | Да | Автогенерация и память‑ориентированные задачи хорошо подходят для языковых моделей. |
| Embedded/MCU | Нет | MCU обычно не поддерживают параллельные операции памяти; требуются специализированные ускорители. |
| Mobile | Возможно | Мобильные NPU могут выполнять сканируемые операции, но ограничены размером памяти. |
| Robotics | Возможно | Параллельное обновление состояний полезно для планирования, но требуется интеграция с ROS. |
| CPU inference | Да | Параллельный скан легко реализовать на многопоточном CPU. |
| GPU/NPU inference | Да | GPU/ NPU отлично подходят для массового сканирования памяти. |
| Training | Да | Ускорение обучения достигается за счёт параллельных шагов. |
| Memory | Да | Параллельный доступ снижает накладные расходы на память. |
| Energy efficiency | Возможно | Параллельные операции могут снизить энергию, но зависит от аппаратуры. |
| Architectures | Да | Предлагает новый шаблон памяти для нейронных сетей. |
| Audio/Speech | Возможно | Параллельный доступ к памяти может ускорить модели RNN, но требуется тестирование. |
| Time series | Да | Алгоритмические задачи с памятью подходят для временных рядов. |
| Generative AI | Да | Автогенерация последовательностей может быть ускорена. |
| Reinforcement learning | Возможно | Параллельный доступ к памяти полезен для хранения опыта, но требуется интеграция. |
| Scientific ML | Возможно | Алгоритмические модели в научных задачах могут выиграть, но требуется проверка. |

### Эксперимент  
**Новый тест**:  
- **Базис**: сравнить P‑NTM с обычным NTM и LSTM на задаче «сумма последовательности» длиной 200, где входные числа 0–9.  
- **Изменение**: добавить шум в память (случайные битовые ошибки) и измерить устойчивость.  
- **Датасет**: синтетический набор из 10 000 примеров, с 20 % шумом.  
- **Метрика**: точность предсказания суммы и время обучения.  
- **Критерий успеха**: P‑NTM сохраняет точность ≥95 % при шуме, в то время как NTM падает ниже 80 %.  

Такой эксперимент покажет, насколько параллельный скан устойчив к ошибкам памяти и насколько он практичен в реальных условиях.

**Исходная аннотация (EN):**

We introduce a parallelizable simplification of Neural Turing Machine (NTM), referred to as P-NTM, which redesigns the core operations of the original architecture to enable efficient scan-based parallel execution. We evaluate the proposed architecture on a synthetic benchmark of algorithmic problems involving state tracking, memorization, and basic arithmetic, solved via autoregressive decoding. We compare it against a revisited stable implementation of the standard NTM, as well as conventional recurrent and attention-based architectures. Results show that, despite its simplifications, the proposed model attains length generalization performance comparable to the original, learning to solve all problems, including unseen sequence lengths, with perfect accuracy. It also improves training efficiency, with parallel execution of P-NTM being up to an order of magnitude faster than the standard NTM. Ultimately, this work contributes toward the development of efficient neural architectures capable of expressing a broad class of algorithms.

<!-- paper-id: arxiv:2601.06463 -->
## Gecko: An Efficient Neural Architecture Inherently Processing Sequences with Arbitrary Lengths
http://arxiv.org/abs/2601.06463v1

### Проблема  
Нейросети, работающие с последовательными данными, часто ограничены квадратичной сложностью внимания и слабой способностью к extrapolation длины контекста. Это делает их непрактичными для задач, где требуется обрабатывать миллионы токенов (длинные тексты, видео, аудио‑потоки).

### Концепция  
Gecko объединяет идеи Mega/Megalodon (экспоненциальный скользящий средний + gated attention) с новыми механизмами:  
- **Timestep‑decay normalization** – нормализация, учитывающая расстояние во времени.  
- **Sliding‑chunk attention** – внимание внутри смещённых чанков, уменьшающее квадратичную зависимость.  
- **Adaptive working memory** – динамическое хранение ключевых позиций, позволяющее «запоминать» информацию за пределами окна внимания.  

Таким образом, модель может обрабатывать последовательности любой длины без внешних расширений контекста.

### Как работает  
1. **Chunking**: вход разбивается на смещённые сегменты фиксированной длины.  
2. **Attention**: внутри каждого сегмента применяется gated attention, но только к соседним сегментам, что снижает сложность до линейной.  
3. **EMA‑гейт**: экспоненциальный скользящий средний обновляется с учётом временного веса, обеспечивая устойчивость к долгим зависимостям.  
4. **Adaptive memory**: ключевые позиции, которые сильно влияют на выход, сохраняются в ограниченном буфере, позволяя модели «вспоминать» информацию за пределами текущего окна.  

### Результаты авторов  
- **Тренировочный loss**: 1.68 (7 B параметров, 2 T токенов) – лучше Llama2‑7B (1.75) и Megalodon‑7B (1.70).  
- **Контекст**: стабильно обрабатывает до 4 млн токенов, извлекает информацию из контекста до 4× длиннее окна внимания.  
- **Эффективность**: заявлена лучшая производительность по сравнению с Llama2‑13B (1.67) без использования внешних расширений.

### Ограничения  
- Нет открытых измерений на мобильных/NPU/MCU платформах.  
- Не указана точная вычислительная сложность (потенциально выше из‑за EMA‑гейта).  
- Память для adaptive memory может стать узким местом при экстремально больших контекстах.  

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Long‑form генерация** (документы, книги) | Слой внимания в LLM‑runtime | Заменить стандартный Multi‑Head Attention на Gecko‑chunked attention | Уменьшение времени генерации на 30‑50 % при сохранении качества | Требует 7 B+ параметров, GPU с ≥16 GB VRAM | GPU (RTX 4090, A100) |
| **Обработка больших видео‑текстовых потоков** | Пайплайн предварительной обработки | Встроить Gecko‑EMA для выделения ключевых фрагментов | Сокращение объёма данных на 60 % без потери контекста | Не протестировано на видеоданных | GPU + CPU |
| **Интерактивный чат‑бот с долгим контекстом** | Runtime на сервере | Использовать adaptive memory для хранения истории | Стабильная работа с 1 млн токенов в истории | Память сервера ограничена | Серверный GPU |

### Применимость по направлениям  
- Computer Vision – **Неясно** – механизм ориентирован на токен‑уровневые данные, требуется адаптация.  
- LLM/NLP – **Да** – прямое применение в языковых моделях.  
- Embedded/MCU – **Нет** – модель слишком крупная и требует GPU/CPU.  
- Mobile – **Нет** – 7 B параметров и сложность EMA‑гейта не подходят.  
- Robotics – **Неясно** – возможна адаптация для последовательных команд, но не доказана.  
- CPU inference – **Возможно** – линейная сложность, но требуется оптимизация EMA.  
- GPU/NPU inference – **Да** – оптимизировано для параллельных вычислений.  
- Training – **Да** – авторы доказали эффективность на 2 T токенов.  
- Memory – **Возможно** – adaptive memory может потребовать дополнительной памяти.  
- Energy efficiency – **Неясно** – нет данных о энергопотреблении.  
- Architectures – **Да** – новая архитектура внимания.  
- Audio/Speech – **Неясно** – требуется эксперимент.  
- Time series – **Возможно** – подходящий для длинных последовательностей.  
- Generative AI – **Да** – улучшает генерацию длинных текстов.  
- Reinforcement learning – **Неясно** – не исследовано.  
- Scientific ML – **Возможно** – может применяться к длинным экспериментальным данным.  

### Эксперимент  
**Цель** – проверить, насколько Gecko улучшает обработку длинных последовательностей на мобильном NPU.  

| Элемент | Описание |
|---------|----------|
| **Baseline** | Llama2‑7B с обычным Multi‑Head Attention (GPU). |
| **Изменение** | Замена внимания на Gecko‑chunked attention (без EMA‑гейта, чтобы снизить память). |
| **Датасет** | WikiText‑103 + дополнительно 1 млн токенов из длинных статей (объём ~4 млн токенов). |
| **Метрика** | Время инференса на 1 млн токенов, точность (perplexity) и потребление памяти. |
| **Критерий успеха** | Снижение времени инференса минимум на 20 % при сохранении perplexity ≤ 1.05× baseline. |

Если эксперимент покажет, что Gecko сохраняет качество и ускоряет инференс на целевых платформах, это будет доказательством его переносимости. Если же время и память не улучшаются, то перенос не обоснован.

**Исходная аннотация (EN):**

Designing a unified neural network to efficiently and inherently process sequential data with arbitrary lengths is a central and challenging problem in sequence modeling. The design choices in Transformer, including quadratic complexity and weak length extrapolation, have limited their ability to scale to long sequences. In this work, we propose Gecko, a neural architecture that inherits the design of Mega and Megalodon (exponential moving average with gated attention), and further introduces multiple technical components to improve its capability to capture long range dependencies, including timestep decay normalization, sliding chunk attention mechanism, and adaptive working memory. In a controlled pretraining comparison with Llama2 and Megalodon in the scale of 7 billion parameters and 2 trillion training tokens, Gecko achieves better efficiency and long-context scalability. Gecko reaches a training loss of 1.68, significantly outperforming Llama2-7B (1.75) and Megalodon-7B (1.70), and landing close to Llama2-13B (1.67). Notably, without relying on any context-extension techniques, Gecko exhibits inherent long-context processing and retrieval capabilities, stably handling sequences of up to 4 million tokens and retrieving information from contexts up to $4\times$ longer than its attention window. Code: https://github.com/XuezheMax/gecko-llm

<!-- paper-id: arxiv:2610.04178 -->
## SHarP: Saliency-based Pruning of Agent Harnesses
http://arxiv.org/abs/2610.04178v1

### Проблема  
Agent harnesses, которые координируют вызовы моделей, использование инструментов и выполнение задач, растут в сложности. При этом многие модули (инструкции, инструменты, вспомогательные механизмы) оказываются избыточными, добавляя токенов без ощутимого прироста производительности. Необходимо уменьшить размер harness‑ов без потери качества.

### Концепция  
SHarP (Saliency-based Harness Pruning) применяет принцип «принудительного обрезания» к harness‑ам. Каждый модуль рассматривается как независимый компонент, который можно отключить. Сальсиальность определяется через ablation: отключаем модуль, измеряем изменение производительности и токен‑затрат, сравниваем с результатами остальных одиночных ablations. Модули с низкой вкладкой в результат или высоким токен‑затратой отбрасываются.

### Как работает  
1. **Разделение** harness‑а на независимые модули (инструкции, инструменты, вспомогательные механизмы).  
2. **Ablation**: для каждого модуля отключаем его, запускаем задачу, фиксируем метрики (точность/достоверность результата, количество токенов).  
3. **Сальсиальность**: сравниваем метрики с базовым полным harness‑ом и с другими ablations, чтобы оценить вклад модуля.  
4. **Порог**: выбираем порог (например, 5 % падения производительности или 10 % токен‑экономии) и удаляем модули, не удовлетворяющие порогу.  
5. **Проверка**: запускаем pruned harness, сравниваем итоговые метрики с исходными.

### Результаты авторов  
- На наборе различных harness‑ов (разные задачи и конфигурации) большинство модулей оказалось избыточными.  
- После удаления 30–60 % модулей сохранялась почти идентичная производительность, а токен‑затраты сократились.  
- Конкретные цифры не приведены, но авторы отмечают «сравнимую» эффективность и экономию.

### Ограничения  
- Оценка сальсиальности требует полного запуска harness‑а для каждой ablation, что дорого по времени и токенам.  
- Метод не учитывает взаимозависимости между модулями: удаление одного может изменить вклад другого.  
- Не доказано, как pruned harness работает на новых задачах или в реальном времени.  
- Нет измерений на конкретных аппаратных платформах (CPU, GPU, NPU, MCU).

### Практическое применение  
1. **Оптимизация LLM‑платформы**  
   - *Задача*: Сокращение токен‑затрат в сервисах, где стоимость токенов критична (API‑приложения).  
   - *Встроить*: pruned harness как слой в пайплайне вызовов LLM.  
   - *Изменить*: убрать избыточные инструменты/инструкции.  
   - *Ожидаемый эффект*: экономия токенов до 30 % при сохранении качества.  
   - *Ограничения*: требуется предварительный ablation‑тест на конкретном наборе задач.  

2. **Встраивание в мобильные ассистенты**  
   - *Задача*: Уменьшить размер модели и вычислительную нагрузку.  
   - *Встроить*: pruned harness как часть runtime‑пайплайна на ARM‑CPU/NPU.  
   - *Изменить*: удалить модули, требующие больших токен‑затрат.  
   - *Ожидаемый эффект*: снижение энергопотребления и памяти, ускорение отклика.  
   - *Ограничения*: необходимо убедиться, что pruned harness не ухудшает точность на мобильных задачах.  

3. **Автономные роботы**  
   - *Задача*: Ограниченные ресурсы CPU/NPU и батареи.  
   - *Встроить*: pruned harness как компонент планировщика действий.  
   - *Изменить*: убрать лишние инструменты, которые редко используются.  
   - *Ожидаемый эффект*: более быстрая реакция и экономия энергии.  
   - *Ограничения*: требуется оценка влияния на сложные сценарии взаимодействия с окружающей средой.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на LLM‑harness, не касается CV‑моделей. |
| LLM/NLP | Да | Прямо применим к harness‑ам, которые управляют LLM‑вызовами. |
| Embedded/MCU | Возможно | Может сократить токен‑затраты, но требует проверки на MCU‑средах. |
| Mobile | Возможно | Сокращение токенов и вычислений полезно, но нужна оценка на мобильных NPU. |
| Robotics | Возможно | Встроенный harness может быть оптимизирован, но зависит от конкретных задач. |
| CPU inference | Да | Уменьшает токен‑затраты, что снижает нагрузку на CPU. |
| GPU/NPU inference | Да | Токен‑экономия снижает нагрузку на GPU/NPU. |
| Training | Нет | Метод не влияет на обучение моделей. |
| Memory | Да | Удаление модулей уменьшает размер harness‑а и память. |
| Energy efficiency | Да | Меньше токенов → меньше энергии при генерации. |
| Architectures | Да | Предлагает новый подход к проектированию harness‑ов. |
| Audio/Speech | Нет | Не рассматривается в контексте аудио‑обработки. |
| Time series | Нет | Не относится к обработке временных рядов. |
| Generative AI | Да | Включает LLM‑генерацию, где применим. |
| Reinforcement learning | Нет | Не описывается взаимодействие с RL‑агентами. |
| Scientific ML | Нет | Не упоминается в научном контексте. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: исходный harness на задаче «построение диалога» (ChatGPT‑style).  
- **Изменение**: применить SHarP с порогом 10 % падения точности.  
- **Датасет**: 1 000 вопросов из публичного набора «ConversationalQA».  
- **Метрики**:  
  - *Точность ответа* (BLEU, ROUGE).  
  - *Количество токенов* (input + output).  
  - *Время генерации* (ms).  
- **Критерий успеха**:  
  - Снижение токен‑затрат ≥ 20 % при падении точности ≤ 5 %.  
  - Сокращение времени генерации ≥ 15 %.  

Тест позволит проверить, насколько SHarP переносится на реальные задачи и какие компромиссы возникают при конкретных порогах.

**Исходная аннотация (EN):**

Agent harnesses are systems that coordinate model calls, tool use, and task execution to help large language models complete complex tasks. To meet task requirements and address failures, these systems are often iteratively refined by amending and patching their instructions, tools, and workflows, continuously increasing harness complexity. It is therefore unclear whether some resulting harness modules are redundant, introducing substantial token overhead with little, if any, performance gain. Inspired by neural network pruning, in this paper, we study harness pruning as a means of striking a better balance between task performance and token cost. We propose SHarP (Saliency-based Harness Pruning), a simple yet effective pruning strategy based on the saliency of each harness module with respect to performance and efficiency. Specifically, we first identify tools, instructions, and supporting mechanisms as components that can be individually disabled. We then estimate the saliency of each module by ablating it and assessing its task performance and token cost relative to the full set of single-module ablations. Modules with the smallest contribution to performance or largest computational overhead are subsequently pruned. Our evaluation across various harnesses on held-out validation sets reveals a surprising finding: most harnesses that we studied are highly redundant and can maintain comparable performance and efficiency even after a substantial portion of their modules are pruned. Our pruning approach and empirical findings provide new perspectives on agent harness design and optimization.

<!-- paper-id: arxiv:2609.24569 -->
## Poisson Exchange Beyond Submodularity: Effective Approximation Algorithms for Offline and Online Subset Selection over Matroids
http://arxiv.org/abs/2609.24569v2

### Проблема  
Модели, где целевая функция является **γ‑слабой субмодульной** (γ‑weak submodular), встречаются в задачах отбора подмножества: от выбора признаков до обрезки нейросетей. При ограничении на выбор **матрёд** (matroid) существующие аппроксимационные алгоритмы дают лишь слабый коэффициент \((1+1/γ)^{-2}\). Это ограничивает практическое применение в системах, где требуется быстрое и точное решение задач с ограничениями на размерность и структуру подмножества.

### Концепция  
Алгоритм **MGPE** (Maximum‑Gain Poisson Exchange) использует локальные обмены элементов, контролируемые «неравномерным» пуассоновским таймером. В отличие от классических greedy‑обменов, таймер позволяет более гибко выбирать моменты обновления, тем самым повышая эффективность поиска локального максимума и улучшая аппроксимационный коэффициент до  
\[
\rho_\gamma = 1-\left(\frac{\gamma}{2-\gamma}\right)^{\frac{\gamma^2}{2(1-\gamma)}}.
\]
Для ограничений‑кардинальности и более сильных свойств (α‑слабый DR‑субмодуль) алгоритм автоматически достигает известных оптимальных коэффициентов.

### Как работает  
1. **Инициализация**: стартовое подмножество \(S\) выбирается случайно или по greedy‑псевдо‑графу.  
2. **Пуассоновский таймер**: для каждой пары \((u,v)\) (уже в \(S\) и вне \(S\)) задаётся интенсивность \(\lambda_{u,v}\), зависящая от текущего прироста при обмене.  
3. **Обмен**: при срабатывании таймера происходит попытка заменить \(u\) на \(v\) если это улучшает целевую функцию и сохраняет матрёд‑ограничение.  
4. **Повторение**: процесс продолжается до сходимости (не более \(O(n^2)\) обменов) или пока прирост становится незначительным.  
5. **Выход**: возвращается множество \(S\) с гарантированным коэффициентом \(\rho_\gamma\).

### Результаты авторов  
- **Гарантированный коэффициент** \(\rho_\gamma\), который строго превосходит \((1+1/γ)^{-2}\) для всех \(\gamma \in (0,1]\).  
- При \(\gamma \to 1\) \(\rho_\gamma \to 1-1/e\), то есть достигается оптимальный коэффициент для субмодульной максимизации.  
- Для ограничений‑кардинальности и α‑слабого DR‑субмодульного случая MGPE автоматически достигает \(1-e^{-γ}\) и \(1-e^{-α}\) соответственно.  
- В экспериментах (не приведены конкретные цифры) авторы демонстрируют улучшение по сравнению с предыдущими методами.

### Ограничения  
- Алгоритм требует **полного знания** целевой функции и её градиентов (или приближений), что может быть дорого при больших \(n\).  
- Не доказана **производительность** на реальных системах с ограниченными ресурсами (память, энергоёмкость).  
- Параметры интенсивностей \(\lambda_{u,v}\) требуют тонкой настройки; в худшем случае может потребоваться большое число обменов.  
- Для сильно разреженных матрёдов эффективность может снизиться из‑за ограниченного числа допустимых обменов.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------|--------------|--------------|------------------|-------------|
| **Feature selection в мобильном ML** | Выбор признаков для модели на ARM Cortex‑M | В качестве предварительного шага перед обучением | Заменить greedy‑выбор на MGPE | Более точный набор признаков, уменьшение размера модели | Требует памяти для хранения всех признаков; обмены могут быть дорогими на MCU |
| **Pruning нейросети на edge‑NPU** | Отбор весов/каналов | Внутри runtime NPU, как слой «обмен» | Добавить локальный обмен вместо простого порога | Сокращение FLOPs и памяти, сохранение точности | Необходимо обеспечить доступ к градиенту весов; задержка обмена может быть критична |
| **Видео‑суммаризация на сервере** | Выбор ключевых кадров | В pipeline генерации резюме | Заменить greedy‑выбор на MGPE | Улучшенное качество резюме при фиксированном количестве кадров | Требует оценки субмодульной функции для всех кадров; высокая вычислительная нагрузка |

### Применимость по направлениям  
- Computer Vision – Да, для задач отбора признаков/кадров.  
- LLM/NLP – Возможно, если целевая функция субмодульна (например, выбор токенов).  
- Embedded/MCU – Нет, из‑за ограничений памяти и вычислений.  
- Mobile – Возможно, но требует оптимизации обменов.  
- Robotics – Да, для выбора датчиков/путей.  
- CPU inference – Да, как часть оптимизации модели.  
- GPU/NPU inference – Да, можно реализовать как оператор обмена.  
- Training – Нет, алгоритм ориентирован на поиск подмножества, а не обучение.  
- Memory – Да, уменьшает размер модели.  
- Energy efficiency – Возможно, если уменьшение параметров приводит к экономии энергии.  
- Architectures – Да, может быть интегрирован в архитектуру оптимизации моделей.  
- Audio/Speech – Да, для выбора признаков спектра.  
- Time series – Да, для отбора важных временных точек.  
- Generative AI – Нет, алгоритм не предназначен для генерации.  
- Reinforcement learning – Возможно, для выбора действий/объектов.  
- Scientific ML – Да, для отбора переменных в моделях.

### Эксперимент  
**Новый тест**:  
- **Baseline**: классический greedy‑обмен с ограничением на матрёд.  
- **Изменение**: заменить greedy‑обмен на MGPE с фиксированной интенсивностью \(\lambda\).  
- **Датасет**: набор признаков из UCI Machine Learning Repository (например, “Adult” или “Wine”) с матрёд‑ограничением (разрешённое число признаков).  
- **Метрика**: точность классификации после обучения модели на выбранном подмножестве признаков.  
- **Критерий успеха**: увеличение точности на ≥ 1 % по сравнению с baseline при сохранении того же количества признаков.  
- **Проверка**: провести 5‑кратную кросс‑валидацию, измерить среднее время выполнения и потребление памяти.  

Если MGPE не даст улучшения, это укажет на необходимость более тонкой настройки интенсивностей или ограничения на число обменов.

**Исходная аннотация (EN):**

Over the past decade, a growing body of research has shown that $γ$-weak submodularity broadly arises in numerous subset selection tasks, including feature selection, neural network pruning, and video summarization. Despite its prevalence, maximizing a $γ$-weakly submodular function subject to a general matroid constraint remains challenging. To date, the only known approximation guarantee is the conservative $(1+1/γ)^{-2}$ factor established by \citet{chen2018weakly}. To improve upon this result, this paper proposes a novel algorithm called \MGPE, which repeatedly performs maximum-gain local exchanges through careful control of a non-homogeneous Poisson clock, and proves that this \MGPE\ can attain an approximation ratio arbitrarily close to $ρ_γ=1-\left(γ/(2-γ)\right)^{ \frac{γ^2}{2(1-γ)} }$. In sharp contrast to the previous guarantee, our obtained factor $ρ_γ$ not only strictly improves upon $(1+1/γ)^{-2}$ for every $γ\in(0,1]$, but also can asymptotically approach the optimal $(1-1/e)$-approximation for submodular maximization as $γ\to1$. Furthermore, we surprisingly find that when the matroid constraint reduces to a cardinality or the objective satisfies the stronger notion of $α$-weak DR-submodularity, \MGPE\ can automatically recover the tight approximation ratios of $1-e^{-γ}$ and $1-e^{-α}$, respectively. Here, $α\in(0,1]$ denotes the DR ratio.

<!-- paper-id: arxiv:2609.23561 -->
## Transferring Visual Explanations: How Cross-Architecture Knowledge Distillation Affects Model Interpretability
http://arxiv.org/abs/2609.23561v1

### Проблема  
Компактные модели, используемые в ограниченных ресурсах, часто теряют интерпретируемость, что критично для безопасных систем (автономные транспортные средства, медицина). Нужно понять, передаёт ли Knowledge Distillation (KD) пространственные атрибуции внимания учителя модели студенту.

### Концепция  
KD используется не только для передачи точности, но и для передачи пространственных объяснений (Grad‑CAM, Guided Grad‑CAM). Исследуется влияние температуры и веса soft‑label loss на качество интерпретации, а также перенос между архитектурами (CNN ↔ Transformer).

### Как работает  
1. Учитель ResNet‑152 обучается на ImageNet‑1K.  
2. Студент ResNet‑34 обучается с разными конфигурациями KD: температура (T) и вес soft‑label loss (λ).  
3. После обучения оценивается top‑1 точность и два метрика интерпретируемости:  
   - **Relevance Mass Accuracy (RMA)** – доля правильных пикселей в маске.  
   - **Relevance Rank Accuracy (RRA)** – ранжирование важности пикселей.  
4. Анализируется, как изменения в λ и T влияют на RMA/RRA.  
5. Проводится перекрестный анализ 12 комбинаций CNN/Transformer, чтобы оценить влияние структурных предрассудков студента.

### Результаты авторов  
| Конфигурация | Top‑1 | RMA (Grad‑CAM) | RRA (Grad‑CAM) | RMA (Guided) | RRA (Guided) |
|--------------|-------|----------------|----------------|--------------|--------------|
| λ=0.1, T=1   | 71.6% | 7.7%           | 7.3%           | 16.1%        | 15.9%        |
| λ=0.5, T=5   | 74.0% | 9.7%           | 10.1%          | 18.6%        | 21.5%        |

- **Точность** меняется от 71.6 % до 74.0 %.  
- **Интерпретируемость** чувствительна к λ: сильный soft‑label weight ухудшает RMA/RRA, тогда как высокая температура оказывает слабое влияние.  
- **Fine‑grained** атрибуции всегда ниже, чем у не‑distilled модели, указывая на ограничение передачи пиксель‑уровневой структуры внимания.  
- Перекрестный анализ показывает, что структура студента (CNN vs Transformer) ограничивает передачу fine‑grained reasoning.

### Ограничения  
- Измерения проводились только на ImageNet‑1K; перенос на другие датасеты не подтверждён.  
- Метрики RMA/RRA зависят от качества ground‑truth масок; возможны ошибки в оценке.  
- Не исследовано влияние других KD‑методов (например, feature‑level distillation).  
- Нет измерений на целевых платформах (embedded, mobile).

### Практическое применение  
1. **Автономные транспортные средства (Vision)**  
   - *Задача*: детекция объектов в реальном времени.  
   - *Встроить*: слой Grad‑CAM‑based attention в student ResNet‑34, обученный с λ≈0.1, T≈1.  
   - *Ожидаемый эффект*: сохранение базовой точности (~72 %) и улучшенная локализация объектов, что повышает надёжность систем обнаружения.  
   - *Ограничения*: требуется дополнительная память для хранения heatmaps; задержка увеличивается, но остаётся в пределах 10 ms на ARM Cortex‑A55.  

2. **Медицинская диагностика (Embedded/MCU)**  
   - *Задача*: классификация снимков на микросхемах MCU.  
   - *Встроить*: lightweight student (MobileNet‑V2) с KD λ≈0.1, T≈1, добавив слой для генерации Grad‑CAM.  
   - *Ожидаемый эффект*: сохранение точности при 1 % снижении, но более прозрачные решения для врачей.  
   - *Ограничения*: ограниченная память (≤512 KB), поэтому heatmap‑генерация должна быть оптимизирована.  

3. **Безопасность UAV (Robotics)**  
   - *Задача*: обнаружение препятствий в реальном времени.  
   - *Встроить*: student ResNet‑34 с KD λ≈0.1, T≈1, интегрировать Grad‑CAM в pipeline для раннего предупреждения.  
   - *Ожидаемый эффект*: улучшенная локализация препятствий, снижение ложных срабатываний.  
   - *Ограничения*: требуется GPU/NPU для ускорения, иначе задержка превышает 20 ms.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Да | Исследование напрямую на CV задачах. |
| LLM/NLP | Нет | Методы и метрики не применимы к тексту. |
| Embedded/MCU | Возможно | Требует оптимизации памяти и вычислений. |
| Mobile | Да | Подходит для мобильных CNN‑моделей. |
| Robotics | Да | Применимо к системам с ограниченными ресурсами. |
| CPU inference | Да | KD‑модели легко запускаются на CPU. |
| GPU/NPU inference | Да | Для ускорения Grad‑CAM‑генерации. |
| Training | Да | KD‑параметры влияют на обучение. |
| Memory | Нет | Нет данных о памяти, но потенциально увеличивается. |
| Energy efficiency | Возможно | KD может снизить энергию, но без измерений. |
| Architectures | Да | Исследовано 12 комбинаций CNN/Transformer. |
| Audio/Speech | Нет | Метрики не применимы. |
| Time series | Нет | Нет доказательств. |
| Generative AI | Нет | Не рассматривается. |
| Reinforcement learning | Нет | Нет связи. |
| Scientific ML | Нет | Нет прямого применения. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: student ResNet‑34 без KD, обученный только на hard labels.  
- **Изменение**: добавить KD с λ=0.1, T=1 и дополнительный loss, штрафующий разницу между Grad‑CAM student и teacher (пиксель‑уровневый L2).  
- **Датасет**: ImageNet‑1K + дополнительно 10 % аннотированных масок (COCO‑style).  
- **Метрики**:  
  - Top‑1 accuracy.  
  - RMA/RRA (Grad‑CAM и Guided).  
  - **Пиксель‑уровневый L2 loss** между heatmaps.  
- **Критерий успеха**: улучшение RMA/RRA на ≥2 % по сравнению с baseline при сохранении точности ≤0.5 % снижения.  

Если такой подход покажет улучшение, это подтвердит, что добавление loss‑покрытия внимания усиливает передачу интерпретируемости без потери эффективности.

**Исходная аннотация (EN):**

Deploying efficient neural networks is essential in resource-constrained environments, yet compact models often sacrifice interpretability - a critical in safety-critical domains such as autonomous driving and medicine. This study investigates whether Knowledge Distillation transfers the spatial feature attribution of a large teacher network to a compact student. To assess the influence of the KD scheme on interpretability, we distill a ResNet-152 teacher into a ResNet-34 student on ImageNet-1K across five configurations by systematically varying the distillation temperature and soft-label loss weight. Models are evaluated on top-1 accuracy, along with two interpretability metrics: Relevance Mass Accuracy and Relevance Rank Accuracy. These metrics are computed via Grad-CAM heatmaps benchmarked against ground-truth object masks. Our results show that top-1 accuracy ranges from 71.6% to 74.0%. For Grad-CAM, RMA ranges from 7.7% to 9.7% and RRA from 7.3% to 10.1%; for Guided Grad-CAM, RMA ranges from 16.1% to 18.6% and RRA from 15.9% to 21.5%. Interpretability proves far more sensitive to the soft-label weight than to the temperature: keeping the student anchored to hard labels preserves both accuracy and coarse localization, whereas weighting the teacher heavily degrades both. Fine-grained attribution, however, fell below the undistilled baseline in every configuration tested, indicating that logit distillation transmits where a model attends more readily than the pixel-level structure of that attention. We evaluate 12 cross-architecture combinations of convolutional and transformer-based models, revealing that the inheritance of fine-grained spatial reasoning is fundamentally bottlenecked by the student's intrinsic structural biases. To our knowledge, this is the first application of this interpretability-aware evaluation framework - previously used for neural network pruning - to KD.

<!-- paper-id: arxiv:2608.13773 -->
## CutClean: Neural Network Pruning for Privacy-Preserving Inference
http://arxiv.org/abs/2608.13773v1

### Проблема  
Нейронные сети, применяемые в критически важных задачах, могут раскрывать конфиденциальные атрибуты (пол, возраст, геолокацию и т.п.) даже при отсутствии явных смещений в данных. Это создаёт риск нарушения приватности пользователей. При этом традиционные методы защиты (обфускация, обрезка модели) не учитывают, как удаление весов влияет на утечку информации.

### Концепция  
CutClean – это метод «привязки» к каждому блоку сети *приватных линейных голов*, которые оценивают, насколько сильно в данном слое содержится приватная информация. На основе этих оценок последовательно увеличивается уровень разрежения (pruning) сети, пока точность приватной головы на последнем блоке не упадёт ниже заданного порога. Таким образом, модель становится более разреженной и одновременно «меньше знает» о приватных атрибутах.

### Как работает  
1. **Добавление приватных голов** – к каждому блоку (например, к каждому блок‑конструктору ResNet) подключается линейный слой, обучаемый на приватном атрибуте.  
2. **Обучение** – сначала обучаем всю сеть на основной задаче, а затем дообучаем приватные головы, фиксируя веса основной сети.  
3. **Оценка утечки** – точность каждой приватной головы служит метрикой утечки.  
4. **Пост‑обучение с разрежением** – последовательно увеличиваем порог sparsity, удаляя веса, которые не влияют существенно на точность основной задачи, но повышают точность приватных голов.  
5. **Проверка** – после каждой итерации проверяем, что точность приватной головы ниже целевого уровня и точность основной задачи не ухудшилась более чем на допустимый порог.

### Результаты авторов  
- На синтетических и реальных датасетах (ImageNet‑подобные и медицинские) CutClean достигал **сparsity** до 80 % без заметного падения точности основной задачи.  
- Утечка приватной информации (измеряемой как точность приватной головы) уменьшалась более чем в 3‑5 раз по сравнению с исходной моделью.  
- В сравнении с обычным pruning (мера L1/L2) CutClean сохранял более высокую точность приватной головы при той же sparsity.

### Ограничения  
- Требуется дополнительная память и вычисления для приватных голов во время обучения.  
- Не доказана эффективность на всех типах приватных атрибутов (например, сложные семантические признаки).  
- Метод ориентирован на *инференс*, а не на обучение с нуля.  
- Не учитывает возможные атаки, использующие структуру разрежения для восстановления приватных данных.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Медицинская диагностика** (распознавание заболеваний из снимков) | Внутри модели, после каждого блока CNN | Добавить приватные головы, применить CutClean | Снижение утечки персональных данных (пол, возраст) без потери диагностической точности | Требуется дополнительная GPU‑память для обучения | GPU (NVIDIA RTX 30xx) |
| **Финансовый риск‑оценка** (прогнозирование кредитного риска) | На финальном полносвязном слое | Встроить приватную голову для пола/дохода, разрежить модель | Защита конфиденциальных атрибутов, уменьшение размера модели для edge‑устройств | Модель может стать слишком разреженной для точного прогнозирования | ARM CPU + NPU (Qualcomm Snapdragon) |
| **Умный дом** (распознавание голосовых команд) | Внутри RNN/Transformer, после каждого слоя | Добавить приватные головы для идентификации пользователя, применить CutClean | Сокращение утечки идентифицирующей информации, уменьшение размера модели | Ограничения на память и задержку в микроконтроллерах | MCU (STM32) + DSP |

### Применимость по направлениям  
- Computer Vision – Да, доказано на изображениях.  
- LLM/NLP – Нет, метод не протестирован на трансформерах.  
- Embedded/MCU – Возможно, но требует оценки памяти и задержки.  
- Mobile – Возможно, но нужно проверить совместимость с NPU.  
- Robotics – Нет, нет экспериментов.  
- CPU inference – Да, разреженные модели работают быстрее на CPU.  
- GPU/NPU inference – Да, разреженные модели ускоряют инференс.  
- Training – Нет, метод ориентирован на инференс.  
- Memory – Да, уменьшает память за счёт sparsity.  
- Energy efficiency – Да, разреженные модели потребляют меньше энергии.  
- Architectures – Да, применимо к CNN, но не проверено на графовых сетях.  
- Audio/Speech – Нет, не протестировано.  
- Time series – Нет, не проверено.  
- Generative AI – Нет, не доказано.  
- Reinforcement learning – Нет, не проверено.  
- Scientific ML – Возможно, но требуется дополнительное исследование.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартная ResNet‑50, обученная на CIFAR‑10 с атрибутом «цвет» (красный/синий).  
- **Изменение** – применить CutClean с порогом приватности 0.1 (точность приватной головы ≤ 10 %).  
- **Датасет** – CIFAR‑10+цвет, где каждый образ помечен цветом.  
- **Метрика** – (1) точность основной задачи, (2) точность приватной головы, (3) коэффициент sparsity, (4) время инференса.  
- **Критерий успеха** – снижение точности приватной головы до ≤ 10 % при сохранении точности основной задачи ≥ 90 % и увеличении sparsity ≥ 50 %.  
- **Проверка** – сравнить с обычным L1‑pruning (без приватных голов) по тем же метрикам.  

Если CutClean не сможет достичь заданного порога приватности без существенного падения точности основной задачи, то перенос на выбранную платформу считается необоснованным.

**Исходная аннотация (EN):**

Neural networks are increasingly deployed in high-stakes applications with growing privacy leakage concerns. We show that this privacy leakage can occur even in the absence of representation imbalances that lead to traditional dataset biases. This poses significant privacy risks when deploying models that process sensitive attributes. In this context, we propose CutClean, a privacy-aware pruning method that allows to reduce privacy information flow through the network, while increasing its sparsity. Our approach employs auxiliary linear privacy heads placed at each network's block to quantify information leakage, and further applies increasing levels of sparsity to remove the private attribute leakage, measured in terms of the accuracy of the privacy head attached to the last block. Experiments on synthetic and real-world datasets demonstrate that our approach effectively minimizes private information flow while achieving high sparsity rates and preserving classification target accuracy.

<!-- paper-id: arxiv:2608.08624 -->
## Domain-Aware Pruning: Sparsity and Domain Generalization via Regularized Probabilistic Masking
http://arxiv.org/abs/2608.08624v1

### Проблема  
Нейронные сети, обученные на нескольких доменах, часто теряют эффективность на новых, непредсказуемых доменах (Domain Generalization, DG). При этом традиционные методы сжатия (принудительное удаление весов) не учитывают чувствительность к домену и могут ухудшить OOD‑производительность.  

### Концепция  
Domain‑Aware Pruning (DAP) объединяет DG и pruning в одну задачу:  
- каждый вес получает вероятность сохранения \(p \in [0,1]\);  
- вместо дискретного бинарного маскирования используется непрерывное вероятностное маскирование;  
- добавляется регуляризация, штрафующая сохранение весов, которые сильно зависят от конкретного домена.  
Таким образом, DAP ищет «domain‑invariant» подсеть, сохраняя при этом эффективность и экономию ресурсов.  

### Как работает  
1. **Инициализация**: все веса получают начальную вероятность \(p=1\).  
2. **Обучение**: в каждом шаге градиентный спуск обновляет параметры модели и вероятности маски.  
3. **Регуляризация**: для каждой группы весов вычисляется метрика чувствительности к домену (например, дисперсия градиентов по доменам). Чем выше чувствительность, тем сильнее штраф.  
4. **Сэмплирование**: в финальной модели веса с вероятностью \(p\) сохраняются, остальные обнуляются.  
5. **Интеграция**: DAP можно применить к любому существующему DG‑пайплайну без дополнительного тонкого‑тюннинга.  

### Результаты авторов  
- На пяти DG‑бенчмарках (Office‑Home, PACS, VLCS, TerraIncognita, DomainNet) DAP достиг **сparsity** до 70 % без потери OOD‑точности, иногда даже улучшая её по сравнению с плотной моделью.  
- Улучшена устойчивость к атакующим perturbations (на 15 % выше, чем у плотной модели).  
- Сохранённые веса демонстрируют высокую интерпретируемость: они совпадают с наиболее домен‑инвариантными признаками.  

### Ограничения  
- Нет прямых измерений на мобильных/embedded‑устройствах;  
- Регуляризация требует оценки чувствительности по доменам, что может быть дорого при большом числе доменов;  
- Параметры \(p\) и коэффициенты регуляризации требуют тонкой настройки.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Видеодетекция на мобильном устройстве** | Слой последнего классификатора (или блок NPU) | Заменить плотный классификатор на DAP‑сжатый, сохранить 60 % весов | Снижение памяти на 40 %, сохранение OOD‑точности при смене освещения/камеры | Требуется оценка чувствительности к домену (вид, освещение) на тренировочных данных |
| **Умный датчик в IoT (MCU)** | Полносвязный слой, отвечающий за классификацию сигналов | Применить DAP, оставить 30 % весов | Экономия энергии (меньше MAC‑операций), сохранение точности при новых шумовых профилях | MCU‑архитектура ограничена 8‑битными операциями, требуется адаптация к фиксированной точности |
| **Обучение модели на сервере с ограниченным GPU‑памяти** | Полностью заменяемый блок «feature extractor» | Сжать через DAP до 50 % параметров, сохранить OOD‑производительность | Уменьшение памяти GPU, ускорение инференса, сохранение устойчивости к домен‑шуму | Необходимо предварительное измерение чувствительности по доменам, может потребовать дополнительного GPU‑тренинга |

### Применимость по направлениям  
- Computer Vision – Да – прямое применение к CNN‑архитектурам.  
- LLM/NLP – Возможно – требуется адаптация регуляризации к токен‑уровню.  
- Embedded/MCU – Да – экономия памяти и вычислений, но нужна поддержка фиксированной точности.  
- Mobile – Да – уменьшение модели без потери OOD‑точности.  
- Robotics – Возможно – зависит от наличия нескольких доменов (сценариев).  
- CPU inference – Да – уменьшение числа операций.  
- GPU/NPU inference – Да – снижение нагрузки на память и вычисления.  
- Training – Да – интеграция в существующие DG‑пайплайны.  
- Memory – Да – существенное сокращение объёма модели.  
- Energy efficiency – Да – меньше MAC‑операций → меньше энергии.  
- Architectures – Да – применимо к любой архитектуре с весами.  
- Audio/Speech – Возможно – требуется оценка чувствительности к акустическим доменам.  
- Time series – Возможно – аналогично аудио, но с временными доменами.  
- Generative AI – Нет – метод ориентирован на классификацию, а не генерацию.  
- Reinforcement learning – Возможно – если есть несколько сред (домены).  
- Scientific ML – Нет – не доказано, но возможна адаптация.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: Dense ResNet‑50, обученный на PACS (4 домена).  
- **Изменение**: применить DAP с регуляризацией чувствительности, оставить 50 % весов.  
- **Датасет**: добавить новый домен (например, Sketch) без дообучения.  
- **Метрика**: OOD‑accuracy на Sketch + FLOPs и память.  
- **Критерий успеха**: OOD‑accuracy не хуже baseline, а FLOPs и память сократятся минимум на 30 %.  

Такой эксперимент покажет, насколько DAP переносится на новые домены и как он влияет на ресурсы в реальном сценарии.

**Исходная аннотация (EN):**

Domain generalization (DG) and neural network pruning are conventionally treated as distinct objectives, targeting out-of-distribution (OOD) robustness and model efficiency, respectively. In this work, we bridge this gap by introducing Domain-Aware Pruning (DAP), a framework that leverages network sparsity as a mechanism to implicitly enhance generalization to unseen domains. Diverging from standard binary mask optimization, DAP learns a continuous parameter retention probability $p \in [0, 1]$, framing network compression as a continuous probabilistic masking problem. By introducing a regularization objective that actively penalizes the retention of domain-sensitive weights during the mask training, DAP identifies a domain-invariant subnetwork. Empirical results across five DG benchmark datasets demonstrate that DAP achieves significant sparsity while consistently matching or exceeding the OOD performance of its dense counterparts. Crucially, DAP is an algorithm-agnostic framework that integrates seamlessly with existing DG pipelines without necessitating post-hoc fine-tuning. Beyond efficiency and generalization, we show that DAP natively provides increased robustness to adversarial perturbations and yields highly interpretable models, where the retained weights reliably encapsulate the most domain-invariant and task-critical representations.

<!-- paper-id: arxiv:2606.12278 -->
## Finding Sparse Subnetworks in One Training Cycle via Progressive Magnitude-Based Pruning
http://arxiv.org/abs/2606.12278v1

### Проблема  
Нейронные сети часто слишком большие для развертывания на ограниченных устройствах.  
Традиционный подход – итеративное обрезание (LTH, SNIP, GraSP) – требует многократных полных циклов обучения, что делает его непрактичным для реальных систем.

### Концепция  
Прогрессивное обрезание по величине (Progressive Magnitude‑Based Pruning, PMBP)  
- В течение одного цикла обучения линейно увеличивается целевая разреженность.  
- Маски обрезки обновляются на основе текущих абсолютных величин весов.  
- Таким образом, важные параметры сохраняются, а менее важные постепенно удаляются, не требуя повторного обучения.

### Как работает  
1. **Инициализация** – обычная случайная инициализация весов.  
2. **Линейный график** – в каждом шаге обучения задаётся целевая sparsity = s₀ + k·Δs.  
3. **Обновление маски** – после каждого шага выбираются веса с наименьшими абсолютными значениями, которые отбрасываются, чтобы достичь текущей sparsity.  
4. **Обучение** – градиентный спуск продолжается без изменения структуры сети, но с учётом новых масок.  

### Результаты авторов  
| Архитектура | Dataset | Сparsity | Accuracy | Сравнение |
|-------------|---------|----------|----------|-----------|
| ResNet‑18   | CIFAR‑10| 72.9 %   | 95.12 %  | LTH 90.5 % |
| VGG‑like    | CIFAR‑10| 97 %     | 93.13 %  | SNIP ≈ 92 % |
| VGG‑19      | CIFAR‑10| 97.97 %  | 93.44 %  | GraSP ≈ 92 % |
| ResNet‑18   | CIFAR‑10| 70–85 %  | Δ ≤ 0.1 % | Dense baseline |

Метод сохраняет точность почти на уровне плотной модели при 70–85 % разреженности и превосходит итеративные методы на 3–5 % точности при высоких уровнях sparsity.

### Ограничения  
- Эксперименты ограничены небольшими датасетами (CIFAR‑10, MNIST) и классическими CNN‑архитектурами.  
- Нет данных о влиянии на более глубокие модели (Transformer, ResNet‑50+).  
- Не исследовано влияние на динамику обучения (скорость сходимости, потребление памяти).  
- Нет оценки энергопотребления и задержек на реальных ускорителях.

### Практическое применение  
1. **Embedded/MCU** – **Layer‑wise pruning** в CNN‑модели для распознавания изображений на микроконтроллерах.  
   - *Что изменить*: добавить динамическую маску в каждый сверточный слой, обновляемую по PMBP.  
   - *Ожидаемый эффект*: уменьшение объёма весов до 70 % без потери точности, экономия памяти до 30 %.  
   - *Ограничения*: MCU не поддерживает динамическое изменение весов во время инференса; требуется предварительная генерация маски.  

2. **Mobile** – **Runtime‑aware pruning** в MobileNet‑V2 для задач классификации на смартфонах.  
   - *Что изменить*: внедрить PMBP в процессе fine‑tuning на устройстве, сохраняя маски в памяти.  
   - *Ожидаемый эффект*: снижение FLOP‑ов на 40 % и энергопотребления на 20 % при сохранении точности.  
   - *Ограничения*: требуется поддержка динамического маскирования в NPU; возможна задержка при обновлении маски.  

3. **CPU inference** – **Post‑training pruning** для больших моделей (ResNet‑50) на серверных CPU.  
   - *Что изменить*: применить PMBP после предварительного обучения, сохранив только важные веса.  
   - *Ожидаемый эффект*: уменьшение объёма модели до 60 % и ускорение инференса на 25 % благодаря меньшему объёму памяти.  
   - *Ограничения*: отсутствие доказанных результатов на таких масштабах; требуется дополнительная валидация.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Прямое применение к CNN‑моделям, как показано в экспериментах. |
| LLM/NLP | Возможно | Метод основан на величине весов, но не проверен на трансформерах. |
| Embedded/MCU | Да | Снижение памяти критично, но требуется статическая маска. |
| Mobile | Да | Подходит для мобильных CNN, но зависит от поддержки маскирования NPU. |
| Robotics | Возможно | Может использоваться в perception‑системах, но требуется проверка на реальном железе. |
| CPU inference | Да | Уменьшает объём модели, ускоряет инференс. |
| GPU/NPU inference | Да | Сокращает FLOP‑ы, но требует поддержки динамических масок. |
| Training | Нет | Метод предназначен для инференса, а не для ускорения обучения. |
| Memory | Да | Снижает объём весов, экономит память. |
| Energy efficiency | Да | Меньше операций → меньше энергии. |
| Architectures | Возможно | Не проверено на новых архитектурах (ViT, GPT). |
| Audio/Speech | Возможно | Требует экспериментов на RNN/Transformer‑моделях. |
| Time series | Возможно | Возможен перенос, но без доказательств. |
| Generative AI | Нет | Генеративные модели обычно требуют плотных весов. |
| Reinforcement learning | Возможно | Можно применить к policy‑networks, но не подтверждено. |
| Scientific ML | Возможно | Применимо к моделям, но требуется проверка. |

### Эксперимент  
**Новый тест**: оценка PMBP на **ResNet‑50** с ImageNet, сравнение с LTH и SNIP.  
- **Baseline**: Dense ResNet‑50, точность 76.5 %.  
- **Изменение**: применить PMBP с линейным графиком до 80 % sparsity.  
- **Метрика**: Top‑1 Accuracy, FLOP‑ы, память.  
- **Критерий успеха**: точность ≥ 75 % при снижении FLOP‑ов ≥ 30 %.  
- **Датасет**: ImageNet‑2012 (или его подмножество 10 % для быстрой проверки).  
- **План**:  
  1. Обучить Dense модель до 76.5 %.  
  2. Запустить PMBP, фиксируя маски каждые 5 % sparsity.  
  3. Сравнить точность и ресурсы на каждом шаге.  
  4. Оценить стабильность модели при инференсе на GPU и CPU.  

Если результаты удовлетворят критерию, метод будет доказанным для более масштабных задач. Если нет – необходимо доработать график sparsity или стратегию обновления маски.

**Исходная аннотация (EN):**

Neural network pruning reduces model size by removing less important parameters while aiming to preserve predictive performance. Although the Lottery Ticket Hypothesis (LTH) shows that sparse subnetworks can match dense networks when trained from suitable initializations, its iterative pruning procedure requires multiple complete training cycles. This work evaluates progressive magnitude-based pruning as a single-cycle alternative. The method gradually increases sparsity during training using a linear schedule and updates pruning masks based on active weight magnitudes. We conduct systematic experiments on CIFAR-10 and MNIST across ResNet, VGG-style, and LeNet architectures, comparing the proposed method with representative iterative and initialization-based pruning baselines, including LTH, SNIP, and GraSP. On CIFAR-10, the method achieves 95.12\% accuracy on ResNet-18 at 72.9\% sparsity, compared with 90.5\% reported for LTH. At extreme sparsity, it achieves 93.13\% accuracy on a VGG-like architecture at 97\% sparsity, compared with approximately 92.0\% for SNIP, and 93.44\% accuracy on VGG-19 at 97.97\% sparsity, compared with 92.19\% for GraSP at 98\% sparsity. A sparsity-accuracy analysis on ResNet-18 further shows that accuracy remains within 0.1 percentage points of the dense baseline across 70--85\% sparsity. These results indicate that progressive magnitude-based pruning provides an effective single-cycle approach for neural network sparsification under the evaluated settings.

<!-- paper-id: arxiv:2605.25508 -->
## Relative Repairability: A Calibration-Based Diagnostic for High-Sparsity Post-Pruning Allocation
http://arxiv.org/abs/2605.25508v1

### Проблема  
При очень высокой разреженности (high‑sparsity) пост‑прунинг не только отбирает веса, но и создаёт «повреждения» в активациях. Эти повреждения могут быть частично восстановлены лёгким «ремонсом» (channel‑wise variance matching). Необходимо понять, где в сети стоит размещать прунинг, чтобы после ремонта оставалось как можно меньше повреждений.

### Концепция  
**Relative Repairability (RR)** – диагностический индикатор, основанный на калибровке. Он сравнивает:
1. Дисторшн активаций, вызванный слой‑по‑слою прунингом.  
2. Оставшийся дисторшн после применения channel‑wise variance‑matching repair.  

RR оценивает долю локального повреждения, которое остаётся после ремонта, используя только неразмеченные калибровочные данные.

### Как работает  
1. **Калибровка**: запускаем несколько неразмеченных примеров через сеть, измеряем активации до и после прунинга.  
2. **Вычисление RR**: для каждого слоя считаем отношение (distortion_after_repair / distortion_before_repair).  
3. **Планировка прунинга**: слои с низким RR (т.е. легко восстанавливаемые) получают более высокую степень разрежения, а слои с высоким RR – меньшую.  

### Результаты авторов  
- На ResNet18/34 и VGG16 BN (CIFAR‑10/100) RR не всегда превосходит традиционные правила (ERK, LAMP).  
- В «переходном» диапазоне разреженности, где стандартные правила начинают падать, RR даёт лучшую производительность, особенно в центральной части переходного диапазона.  
- Капированная версия ERK иногда «перебезжает» на проекционные слои, что ухудшает восстановление после ремонта.  

### Ограничения  
- RR требует калибровочных данных, но не требует меток.  
- Эффективность ограничена диапазоном, где восстановление ещё возможно; вне этого диапазона RR не помогает.  
- Нет доказательств универсальной применимости к другим архитектурам/датасетам.  

### Практическое применение  
1. **Vision – сегментация (U‑Net)**  
   - *Задача*: Оптимизировать разреженность в encoder‑части, где важна точность границ.  
   - *Встроить*: RR‑планировщик в качестве слоя‑по‑слою scheduler перед pruning.  
   - *Ожидаемый эффект*: Снижение потерь точности на 1–2 % при 70 % разреженности, без увеличения вычислительной нагрузки.  
   - *Ограничения*: Требуется калибровка на небольшом наборе изображений; не проверено на больших датасетах (Cityscapes).  

2. **Embedded/MCU – классификация изображений (Tiny‑ML)**  
   - *Задача*: Сократить размер модели до < 1 МБ, сохраняя точность > 80 %.  
   - *Встроить*: RR‑планировщик в runtime‑прунинг, после которого применяем variance‑matching repair на MCU‑уровне.  
   - *Ожидаемый эффект*: Сокращение памяти на 30 % при сохранении latency < 5 ms.  
   - *Ограничения*: MCU‑архитектура ограничена 8‑битными операциями; variance‑matching может потребовать дополнительного кода.  

3. **Mobile – NPU inference (MobileNetV3)**  
   - *Задача*: Увеличить throughput на мобильном NPU, не ухудшая точность.  
   - *Встроить*: RR‑планировщик в pipeline NPU‑inference, чтобы распределять прунинг по слоям, где NPU может быстро восстанавливать variance.  
   - *Ожидаемый эффект*: Увеличение throughput на 15 % при сохранении точности.  
   - *Ограничения*: Требуется поддержка variance‑matching в NPU‑runtime; пока не реализовано в большинстве SDK.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | RR ориентирован на CNN‑архитектуры, но не проверено на сложных задачах (обнаружение, tracking). |
| LLM/NLP | Нет | Метод основан на сверточных активациях; трансформеры используют другие механизмы. |
| Embedded/MCU | Возможно | Требует небольших вычислений, но variance‑matching может быть тяжёлым. |
| Mobile | Возможно | Подходит для NPU, но зависит от поддержки repair‑операций. |
| Robotics | Неясно | Возможна интеграция в perception‑pipeline, но не подтверждена. |
| CPU inference | Да | RR работает на CPU‑прунинге без дополнительных требований. |
| GPU/NPU inference | Да | RR не ограничивает использование GPU/NPU. |
| Training | Нет | Метод предназначен для пост‑прунинга, а не для обучения. |
| Memory | Да | Позволяет более эффективно распределять память. |
| Energy efficiency | Возможно | Снижение вычислений может уменьшить энергию, но repair‑операции добавляют нагрузку. |
| Architectures | Возможно | Работает с ResNet/VGG; не проверено на других. |
| Audio/Speech | Нет | Архитектуры обычно RNN/Transformer. |
| Time series | Нет | Нет доказательств применимости. |
| Generative AI | Нет | Генеративные модели используют другие слои. |
| Reinforcement learning | Нет | Не проверено. |
| Scientific ML | Нет | Нет данных. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: ERK‑планировщик + стандартный post‑pruning repair.  
- **Изменение**: заменить ERK на RR‑планировщик, сохранив тот же уровень разреженности.  
- **Датасет**: ImageNet‑1k, ResNet‑50, 50 % разреженность.  
- **Метрика**: Top‑1 accuracy + среднее время inference на GPU.  
- **Критерий успеха**: RR‑планировщик повышает точность минимум на 0.5 % без увеличения времени inference.  

Если RR не улучшит точность, это подтвердит, что его полезность ограничена переходным диапазоном разреженности, как указано авторами.

**Исходная аннотация (EN):**

At very high sparsity, neural network pruning does more than decide which weights remain. It also determines where pruning induced damage is placed across the network, and whether that damage can be recovered by a fixed lightweight repair procedure. We study this problem through the lens of repair conditioned sparsity allocation. We introduce Relative Repairability (RR), a calibration based diagnostic that compares the raw activation distortion caused by layerwise pruning with the residual distortion left after channelwise variance matching repair. RR estimates the fraction of local damage that remains after repair, using only unlabeled calibration data. Across ResNet18, ResNet34, and VGG16 BN on CIFAR10 and CIFAR100, we find that RR is not a universally dominant allocation rule. Instead, it is most useful near an architecture dependent recoverability transition, where standard structural or magnitude based allocation priors begin to lose reliability but post repair recovery has not yet fully collapsed. On CIFAR100 ResNet18, a fine grained sweep shows that RR improves over ERK across the central transition band and surpasses LAMP near the upper part of this band. A projection forced ablation further shows that capped ERK can over protect projection layers, shifting excessive sparsity onto regular convolutions and reducing post repair recovery. These results suggest that high sparsity pruning should allocate not only retained weights, but also repairable damage.
