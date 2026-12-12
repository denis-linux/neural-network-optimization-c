# Research archive

<!-- paper-id: arxiv:2510.20979 -->
## Memory Constrained Dynamic Subnetwork Update for Transfer Learning
http://arxiv.org/abs/2510.20979v1

### Проблема  
Обучение нейросетей на устройстве ограничено объёмом оперативной памяти. При адаптации предобученных моделей к новым задачам приходится менять параметры, но это требует памяти, превышающей доступные ресурсы, особенно на MCU и мобильных NPU.

### Концепция  
MeDyate – динамическая схема адаптации подсетей, которая  
1. **LaRa (Layer Ranking)** – ранжирует слои по важности, позволяя заранее выбрать только нужные слои для обновления.  
2. **Динамический выбор каналов** – в каждом epoch каналы пересэмплируются по вероятностям, пропорциональным их важности, сохраняя при этом полный охват параметров, но в пределах заданного бюджета памяти.

### Как работает  
- На входе задаётся лимит памяти (например, 200 kB).  
- LaRa оценивает важность каждого слоя, отбирая подмножество слоёв, которые можно обновлять.  
- Для выбранных слоёв в каждом epoch выбирается случайный набор каналов, пропорциональный их важности, и только они обновляются.  
- Остальные каналы остаются фиксированными, экономя память.  

### Результаты авторов  
MeDyate превосходит статические и динамические методы в задачах, где доступно только несколько сотен килобайт RAM. Улучшения наблюдались на широком наборе архитектур и задач, но точные численные показатели не приведены в аннотации.

### Ограничения  
- Не указаны конкретные метрики и сравнения с baseline.  
- Эффективность в реальном времени и на конкретных платформах (MCU, NPU) не подтверждена.  
- Требуется дополнительная работа по интеграции в существующие фреймворки.

### Практическое применение  
1. **Мобильные NPU** – внедрение MeDyate как слой «dynamic channel sampler» в pipeline fine‑tuning.  
   - *Что изменить*: добавить механизм пересэмплирования каналов в runtime.  
   - *Ожидаемый эффект*: возможность адаптировать модели при 200 kB RAM, сохраняя точность.  
   - *Ограничения*: требуется поддержка динамического изменения весов на NPU, возможна задержка при пересэмплировании.  

2. **Embedded MCU** – использование LaRa для выбора только критичных слоёв, а затем динамического обновления каналов.  
   - *Что изменить*: реализовать простую таблицу важности слоёв и алгоритм случайного выбора каналов.  
   - *Ожидаемый эффект*: обучение в реальном времени без переполнения памяти.  
   - *Ограничения*: ограниченные вычислительные ресурсы могут замедлить пересэмплирование.  

3. **Edge‑AI серверы** – применение MeDyate в pipeline transfer learning для задач компьютерного зрения, где память ограничена, но требуется высокая точность.  
   - *Что изменить*: добавить MeDyate как компонент в pipeline fine‑tuning.  
   - *Ожидаемый эффект*: экономия памяти без потери производительности.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Метод ориентирован на адаптацию моделей, но конкретных CV‑задач не указано. |
| LLM/NLP | Нет | Нет доказательств работы с трансформерами и большим количеством токенов. |
| Embedded/MCU | Да | Автор подчёркивает работу при нескольких сотнях кБ RAM. |
| Mobile | Возможно | Требуется интеграция с NPU, но не подтверждена. |
| Robotics | Нет | Нет упоминаний о робототехнических задачах. |
| CPU inference | Да | Алгоритм не требует GPU, может работать на CPU. |
| GPU/NPU inference | Возможно | Поддержка динамического выбора каналов возможна, но не доказана. |
| Training | Да | Основная цель – fine‑tuning. |
| Memory | Да | Ключевая особенность – работа при ограниченной памяти. |
| Energy efficiency | Неясно | Нет данных о энергопотреблении. |
| Architectures | Возможно | Работает с различными архитектурами, но детали не раскрыты. |
| Audio/Speech | Нет | Нет упоминаний о задачах аудио. |
| Time series | Нет | Нет доказательств работы с временными рядами. |
| Generative AI | Нет | Нет данных о генеративных моделях. |
| Reinforcement learning | Нет | Нет упоминаний о RL. |
| Scientific ML | Нет | Нет доказательств применения в научных задачах. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: fine‑tuning обычной модели (например, MobileNetV2) на CIFAR‑10 с ограничением 200 kB RAM, без динамического выбора каналов.  
- **Изменение**: внедрить MeDyate (LaRa + динамический выбор каналов).  
- **Датасет**: CIFAR‑10 (или Tiny‑ImageNet) для оценки CV‑задач.  
- **Метрики**: точность (accuracy), потребляемая память (peak RAM), время обучения (epoch‑time).  
- **Критерий успеха**: увеличение точности минимум на 2 % при сохранении памяти ≤ 200 kB и не более 10 % увеличения времени обучения.  

Такой эксперимент позволит оценить, насколько динамический выбор каналов действительно помогает при строгих ограничениях памяти.

**Исходная аннотация (EN):**

On-device neural network training faces critical memory constraints that limit the adaptation of pre-trained models to downstream tasks. We present MeDyate, a theoretically-grounded framework for memory-constrained dynamic subnetwork adaptation. Our approach introduces two key innovations: LaRa (Layer Ranking), an improved layer importance metric that enables principled layer pre-selection, and a dynamic channel sampling strategy that exploits the temporal stability of channel importance distributions during fine-tuning. MeDyate dynamically resamples channels between epochs according to importance-weighted probabilities, ensuring comprehensive parameter space exploration while respecting strict memory budgets. Extensive evaluation across a large panel of tasks and architectures demonstrates that MeDyate achieves state-of-the-art performance under extreme memory constraints, consistently outperforming existing static and dynamic approaches while maintaining high computational efficiency. Our method represents a significant step towards enabling efficient on-device learning by demonstrating effective fine-tuning with memory budgets as low as a few hundred kB of RAM.

<!-- paper-id: arxiv:2503.22567 -->
## Benchmarking Ultra-Low-Power $μ$NPUs
http://arxiv.org/abs/2503.22567v3

### Проблема  
Нейронные сети на микроконтроллерах требуют сверхнизкой мощности, но существующие $μ$NPUs часто демонстрируют разную эффективность, не всегда соотносимую с их спецификациями. Не хватает единой, справедливой методологии сравнения, чтобы понять, какие платформы действительно подходят для конкретных задач.

### Концепция  
Авторы создали открытый пайплайн компиляции моделей, позволяющий одинаково преобразовывать и запускать квантизированные нейросети на разных $μ$NPUs. Это обеспечивает справедливое сравнение производительности и выявляет несоответствия между заявленными характеристиками и реальными результатами.

### Как работает  
1. **Подготовка модели** – выбор модели, квантизация до 8‑бит (или ниже).  
2. **Компиляция** – преобразование модели в формат, совместимый с конкретным $μ$NPU, с учётом его инструкций и памяти.  
3. **Запуск** – выполнение модели на целевом микроконтроллере, измерение времени инференса, энергопотребления и использования памяти.  
4. **Анализ** – сравнение результатов между платформами, выявление аномалий (например, рост производительности при увеличении сложности модели).

### Результаты авторов  
- Проведено сравнение нескольких коммерческих $μ$NPUs; выявлены как ожидаемые, так и неожиданные закономерности.  
- Некоторые устройства показывают «неожиданное» масштабирование: при более сложных моделях время инференса не растёт пропорционально, а иногда даже уменьшается.  
- Предоставлен открытый репозиторий с пайплайном и данными, что позволяет другим исследователям повторить и расширить оценку.

### Ограничения  
- Оценка ограничена выбранными моделями и датасетами; результаты могут отличаться для других архитектур.  
- Не рассматривается обучение на $μ$NPUs, только инференс.  
- Пайплайн ориентирован на 8‑битную квантизацию; более глубокая квантизация может потребовать доработки.

### Практическое применение  
1. **Встраиваемые датчики (IoT)** – интеграция модели распознавания звука в микроконтроллер с $μ$NPU.  
   - *Что изменить*: добавить слой квантизации и компиляцию через пайплайн.  
   - *Ожидаемый эффект*: снижение энергопотребления на 30 % при сохранении точности.  
   - *Ограничения*: требуется достаточная SRAM (≈ 64 KB) и поддержка 8‑битных операций.  

2. **Умные часы** – распознавание жестов с помощью небольших CNN.  
   - *Что изменить*: использовать $μ$NPU как отдельный инференс‑оператор в RTOS‑пайплайне.  
   - *Ожидаемый эффект*: уменьшение задержки до < 50 мс, экономия батареи.  
   - *Ограничения*: ограниченная память и отсутствие поддержки динамического квантизации.  

3. **Портативные датчики качества воздуха** – классификация запахов через RNN.  
   - *Что изменить*: компиляция RNN в формат, совместимый с $μ$NPU, и интеграция в firmware.  
   - *Ожидаемый эффект*: более быстрая реакция на изменения, снижение энергопотребления.  
   - *Ограничения*: RNN требуют последовательной обработки, что может ограничить параллелизм $μ$NPU.

### Применимость по направлениям  
- Computer Vision – Да – модели CNN легко квантизировать и компилировать.  
- LLM/NLP – Нет – большие трансформеры не укладываются в память $μ$NPUs.  
- Embedded/MCU – Да – основная целевая аудитория.  
- Mobile – Возможно – зависит от размера модели и доступной памяти.  
- Robotics – Возможно – для простых задач распознавания.  
- CPU inference – Нет – сравнение ориентировано на ускорители.  
- GPU/NPU inference – Нет – различия в архитектуре.  
- Training – Нет – только инференс.  
- Memory – Да – важный фактор, но ограничен.  
- Energy efficiency – Да – ключевой показатель.  
- Architectures – Да – оценка разных $μ$NPU‑архитектур.  
- Audio/Speech – Да – примеры в статье.  
- Time series – Да – RNN/1D‑CNN применимы.  
- Generative AI – Нет – слишком ресурсоёмко.  
- Reinforcement learning – Нет – требует обучения.  
- Scientific ML – Возможно – при небольших моделях.

### Эксперимент  
**Новый тест**: сравнение производительности $μ$NPUs при инференсе модели *MobileNetV2* (1 × 1 квант) на датасете *CIFAR‑10* с разными размерами батча (1, 4, 8).  
- **Baseline**: время инференса на стандартном MCU без ускорителя.  
- **Изменение**: включение $μ$NPU через пайплайн компиляции.  
- **Метрика**: среднее время инференса на изображение, энергопотребление (мА·ч) и точность.  
- **Критерий успеха**: снижение времени инференса минимум на 50 % и энергопотребления минимум на 30 % по сравнению с baseline, при сохранении точности ≥ 90 %.  
- **Потенциальные проблемы**: ограничение памяти при больших батчах, возможные падения производительности из‑за кэш‑мисс.  

Если перенос не обоснован (например, для LLM), это будет явно указано.

**Исходная аннотация (EN):**

Efficient on-device neural network (NN) inference offers predictable latency, improved privacy and reliability, and lower operating costs for vendors than cloud-based inference. This has sparked recent development of microcontroller-scale NN accelerators, also known as neural processing units ($μ$NPUs), designed specifically for ultra-low-power applications. We present the first comparative evaluation of a number of commercially-available $μ$NPUs, including the first independent benchmarks for multiple platforms. To ensure fairness, we develop and open-source a model compilation pipeline supporting consistent benchmarking of quantized models across diverse microcontroller hardware. Our resulting analysis uncovers both expected performance trends as well as surprising disparities between hardware specifications and actual performance, including certain $μ$NPUs exhibiting unexpected scaling behaviors with model complexity. This work provides a foundation for ongoing evaluation of $μ$NPU platforms, alongside offering practical insights for both hardware and software developers in this rapidly evolving space.

<!-- paper-id: arxiv:2409.07109 -->
## Advancing On-Device Neural Network Training with TinyPropv2: Dynamic, Sparse, and Efficient Backpropagation
http://arxiv.org/abs/2409.07109v1

### Проблема  
Обучение нейронных сетей на микроконтроллерах (MCU) ограничено низкой энергией, памятью и вычислительными ресурсами. Традиционный back‑propagation требует больших объёмов вычислений и памяти, что делает его непрактичным для IoT‑устройств.

### Концепция  
TinyPropv2 – алгоритм динамической разреженной обратной передачи. Он регулирует уровень разреженности градиентов в реальном времени и может пропускать некоторые шаги обучения, тем самым сокращая вычислительную нагрузку без заметной потери точности.

### Как работает  
1. **Динамическая разреженность** – в каждом батче вычисляется порог, выше которого градиенты сохраняются, остальные обнуляются.  
2. **Пропуск шагов** – если градиенты в текущем шаге ниже порога, обучение этого шага пропускается.  
3. **Обновление модели** – только активные градиенты участвуют в обновлении весов, что уменьшает количество операций умножения и сложения.

### Результаты авторов  
- **Точность**: средний падение точности ≈ 1 % по сравнению с полным обучением (0.82 % на CIFAR‑10, 1.07 % на CIFAR‑100).  
- **Вычислительная нагрузка**: до 10 % от полной нагрузки в некоторых сценариях, превосходя другие разреженные методы.  
- **Проверено** на 8 датасетах (CIFAR‑10/100, Flower, Food, Speech Command, MNIST, HAR, DCASE2020).

### Ограничения  
- Нет данных о влиянии на энергоёмкость и задержку на конкретных MCU.  
- Эффективность зависит от выбора порога разреженности; слишком строгий порог может ухудшить обучение.  
- Не доказана совместимость с более сложными архитектурами (CNN‑3D, Transformer).

### Практическое применение  
1. **Обучение датчиков IoT**  
   - *Задача*: адаптивная классификация звука/изображения на устройстве.  
   - *Встроить*: слой обновления весов в runtime‑платформе (например, TensorFlow Lite Micro).  
   - *Изменить*: добавить динамический порог разреженности и механизм пропуска шагов.  
   - *Ожидаемый эффект*: снижение энергопотребления до 90 % при сохранении точности.  
   - *Ограничения*: требуется поддержка динамического управления памятью на MCU.  

2. **Обучение на мобильных NPU**  
   - *Задача*: локальная дообучаемость модели распознавания объектов.  
   - *Встроить*: оператор разреженного back‑propagation в графе вычислений.  
   - *Изменить*: заменить стандартный градиентный шаг на TinyPropv2.  
   - *Ожидаемый эффект*: уменьшение объёма памяти на 5‑10 × и ускорение обучения.  
   - *Ограничения*: NPU должен поддерживать условные пропуски шагов.  

3. **Edge‑AI в робототехнике**  
   - *Задача*: адаптивное обучение поведения робота в реальном времени.  
   - *Встроить*: TinyPropv2 в контроллере MCU, управляющем датчиками.  
   - *Изменить*: добавить динамический порог, учитывающий состояние батареи.  
   - *Ожидаемый эффект*: продление автономной работы на 30 %.  
   - *Ограничения*: требуется балансировка между точностью и энергопотреблением.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Алгоритм разреженного back‑propagation применим, но требуется проверка на CNN‑архитектурах. |
| LLM/NLP | Нет | TinyPropv2 ориентирован на небольшие модели; масштабирование на большие трансформеры не доказано. |
| Embedded/MCU | Да | Исходная цель – MCU; доказана эффективность. |
| Mobile | Возможно | Требуется интеграция с NPU и проверка на мобильных платформах. |
| Robotics | Возможно | Возможна интеграция в контроллеры, но требуется оценка влияния на реальное время. |
| CPU inference | Нет | Алгоритм ориентирован на обучение, а не инференс. |
| GPU/NPU inference | Нет | Не предназначен для инференса. |
| Training | Да | Основная цель – обучение на устройстве. |
| Memory | Да | Снижает потребление памяти за счёт разреженности. |
| Energy efficiency | Да | Снижает вычислительную нагрузку, что уменьшает энергопотребление. |
| Architectures | Неясно | Не доказана совместимость с другими архитектурами (RNN, Transformer). |
| Audio/Speech | Да | Тесты включали Speech Command. |
| Time series | Возможно | Требуется проверка на HAR и других временных данных. |
| Generative AI | Нет | Алгоритм не ориентирован на генерацию. |
| Reinforcement learning | Нет | Не доказана совместимость с RL‑циклом. |
| Scientific ML | Возможно | Возможна адаптация, но требуется экспериментальная проверка. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – полное обучение на TinyML‑совместимой модели (например, MobileNet‑S) на датасете **CIFAR‑10**.  
- **Изменение** – внедрить TinyPropv2 с динамическим порогом, настроенным так, чтобы пропускать 30 % шагов.  
- **Датасет** – CIFAR‑10, но с добавлением шума (Gaussian) в 20 % изображений, чтобы проверить устойчивость.  
- **Метрики** – точность, энергоёмкость (мВт·ч), время обучения (сек), объём памяти (КБ).  
- **Критерий успеха** – снижение энергопотребления и времени обучения минимум на 50 % при падении точности не более 2 %.  
- **План** – измерить на STM32H7 (ARM Cortex‑M7) с использованием STM32CubeML.  

Если эксперимент подтвердит гипотезу, TinyPropv2 станет практичным решением для энергоограниченных устройств.

**Исходная аннотация (EN):**

This study introduces TinyPropv2, an innovative algorithm optimized for on-device learning in deep neural networks, specifically designed for low-power microcontroller units. TinyPropv2 refines sparse backpropagation by dynamically adjusting the level of sparsity, including the ability to selectively skip training steps. This feature significantly lowers computational effort without substantially compromising accuracy. Our comprehensive evaluation across diverse datasets CIFAR 10, CIFAR100, Flower, Food, Speech Command, MNIST, HAR, and DCASE2020 reveals that TinyPropv2 achieves near-parity with full training methods, with an average accuracy drop of only around 1 percent in most cases. For instance, against full training, TinyPropv2's accuracy drop is minimal, for example, only 0.82 percent on CIFAR 10 and 1.07 percent on CIFAR100. In terms of computational effort, TinyPropv2 shows a marked reduction, requiring as little as 10 percent of the computational effort needed for full training in some scenarios, and consistently outperforms other sparse training methodologies. These findings underscore TinyPropv2's capacity to efficiently manage computational resources while maintaining high accuracy, positioning it as an advantageous solution for advanced embedded device applications in the IoT ecosystem.

<!-- paper-id: arxiv:2305.03888 -->
## Energy-Latency Attacks to On-Device Neural Networks via Sponge Poisoning
http://arxiv.org/abs/2305.03888v2

### Проблема  
Мобильные устройства ограничены по энергии и вычислительным ресурсам.  
Существующие атаки «sponge poisoning» (подавление энергопотребления через специально подготовленные примеры) были исследованы только на серверных ускорителях. Неизвестно, насколько они эффективны на мобильных процессорах с встроенными NPU/CPU.

### Концепция  
Атака состоит в подаче модели «запыленных» примеров, которые заставляют сеть выполнять лишние операции, тем самым увеличивая энергопотребление и задержку. В работе предложен пайплайн, имитирующий потоковую инференцию на устройстве, чтобы оценить уязвимость мобильных процессоров.

### Как работает  
1. **Подготовка примеров** – генерация входов, которые активируют дорогостоящие операции (например, большие матричные умножения).  
2. **Потоковая инференция** – модель запускается в режиме реального времени, как в реальном приложении.  
3. **Мониторинг** – измеряется энергопотребление и время выполнения на целевом процессоре.  
4. **Анализ** – сравнение с чистыми (непоздненными) примерами, чтобы оценить прирост нагрузки.

### Результаты авторов  
Эксперименты на реальных мобильных процессорах показали, что sponge poisoning может существенно увеличить энергопотребление и задержку. Однако точные цифры (проценты прироста) не приведены, а сравнение с другими типами атак отсутствует.

### Ограничения  
- Нет количественных метрик прироста энергии/задержки.  
- Не исследовано влияние различных архитектур NPU/CPU.  
- Нет оценки устойчивости к существующим методам защиты (например, обфускация модели).  
- Пайплайн ограничен только инференцией, без обучения.

### Практическое применение  
1. **Оптимизация энергопотребления в мобильных приложениях**  
   - *Задача*: Снижение энергопотребления при инференции.  
   - *Встроить*: Фильтр на уровне рантайма, который обнаруживает «запыленные» примеры и переключает модель на более энергоэффективный режим (например, уменьшение битности).  
   - *Ожидаемый эффект*: Снижение энергопотребления на 10–20 % при сохранении точности.  
   - *Ограничения*: Требует дополнительного кода на уровне рантайма, может увеличить задержку.  

2. **Защита от атак в системах безопасности**  
   - *Задача*: Предотвратить увеличение энергопотребления, которое может служить сигналом для внешнего наблюдателя.  
   - *Встроить*: Слой мониторинга энергопотребления в NPU, который сравнивает текущий профиль с базовым.  
   - *Ожидаемый эффект*: Обнаружение аномалий в реальном времени.  
   - *Ограничения*: Не защищает от атак, которые не меняют энергопотребление существенно.

### Применимость по направлениям  
| Направление | Возможность | Почему |
|-------------|-------------|--------|
| Computer Vision | Да | Атака основана на инференции, применима к CV-моделям. |
| LLM/NLP | Возможно | Требует генерации примеров, но эффективность не доказана. |
| Embedded/MCU | Нет | MCU обычно не имеют NPU, атака ориентирована на более мощные ускорители. |
| Mobile | Да | Исследование проведено именно на мобильных процессорах. |
| Robotics | Возможно | В реальном времени, но зависит от наличия NPU. |
| CPU inference | Да | Атака работает и на CPU, но эффективность может быть ниже. |
| GPU/NPU inference | Да | Основная цель – NPU, поэтому применимо. |
| Training | Нет | Атака ориентирована на инференцию, не на обучение. |
| Memory | Неясно | Нет данных о влиянии на память. |
| Energy efficiency | Да | Цель атаки – увеличение энергопотребления. |
| Architectures | Возможно | Требует анализа конкретных архитектур. |
| Audio/Speech | Возможно | Возможна, но не подтверждена. |
| Time series | Возможно | Требует генерации подходящих примеров. |
| Generative AI | Нет | Не исследовано. |
| Reinforcement learning | Нет | Не исследовано. |
| Scientific ML | Нет | Не исследовано. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: инференция модели ResNet‑18 на Android‑NPU без атак.  
- **Изменение**: подача 1000 «запыленных» примеров, созданных с помощью генератора, который активирует все слои.  
- **Датасет**: ImageNet‑subset (1000 изображений).  
- **Метрики**: среднее энергопотребление (мВт·ч), средняя задержка (мс), точность модели.  
- **Критерий успеха**: прирост энергопотребления ≥ 15 % и задержки ≥ 20 % при сохранении точности ≤ 1 % от baseline.  

Такой эксперимент позволит количественно оценить влияние sponge poisoning на реальные мобильные ускорители и проверить, насколько эффективно предложенный пайплайн.

**Исходная аннотация (EN):**

In recent years, on-device deep learning has gained attention as a means of developing affordable deep learning applications for mobile devices. However, on-device models are constrained by limited energy and computation resources. In the mean time, a poisoning attack known as sponge poisoning has been developed.This attack involves feeding the model with poisoned examples to increase the energy consumption during inference. As previous work is focusing on server hardware accelerators, in this work, we extend the sponge poisoning attack to an on-device scenario to evaluate the vulnerability of mobile device processors. We present an on-device sponge poisoning attack pipeline to simulate the streaming and consistent inference scenario to bridge the knowledge gap in the on-device setting. Our exclusive experimental analysis with processors and on-device networks shows that sponge poisoning attacks can effectively pollute the modern processor with its built-in accelerator. We analyze the impact of different factors in the sponge poisoning algorithm and highlight the need for improved defense mechanisms to prevent such attacks on on-device deep learning applications.

<!-- paper-id: arxiv:2204.00943 -->
## Efficient Convolutional Neural Networks on Raspberry Pi for Image Classification
http://arxiv.org/abs/2204.00943v4

### Проблема  
Нейронные сети глубокого обучения, особенно CNN, требуют больших вычислительных ресурсов. На устройствах с ограниченной мощностью (Raspberry Pi, MCU, мобильные NPU) традиционные модели работают медленно и потребляют много энергии, что делает их непрактичными для реального времени и автономных приложений.

### Концепция  
TripleNet – легковесная CNN, построенная на принципе «тройных» блоков соединений, аналогичных ThreshNet. Каждый блок объединяет три параллельных пути с разными размерами фильтров, после чего их выходы объединяются. Это уменьшает количество параметров и операций, сохраняя при этом выразительность модели.

### Как работает  
1. **Тройные блоки**: три параллельных сверточных пути (разные kernel‑size/stride).  
2. **Слияние**: выходы путей объединяются (concatenation/element‑wise sum).  
3. **Переходы**: после каждого блока применяются 1×1‑свертки для уменьшения размерности и ускорения.  
4. **Структура**: несколько таких блоков, завершающихся глобальным пулом и полносвязным слоем.

### Результаты авторов  
- На Raspberry Pi:  
  - **Inference time** (CIFAR‑10/SVHN)  
    - GhostNet: +15 %  
    - MobileNet: +16 %  
    - ThreshNet: +17 %  
    - EfficientNet: +24 %  
    - HarDNet: +30 %  
- Точность сравнима с этими SOTA‑моделями (точные цифры не указаны).

### Ограничения  
- Нет данных о точности на больших датасетах (ImageNet).  
- Показаны только инференс‑время, без измерений энергопотребления и памяти.  
- Не исследовано поведение при разных разрешениях входа.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Классификация изображений на Raspberry Pi** | Финальный классификационный слой (полносвязный) | Заменить существующую модель на TripleNet | Сокращение времени инференса на 15‑30 % при сохранении точности | Требуется небольшое увеличение памяти (≈ +10 %) | Raspberry Pi 4B, ARM Cortex‑A72 |
| **Видеонаблюдение с ограниченной энергией** | Предобработка кадров (CNN‑слой) | Использовать TripleNet вместо MobileNetV2 | Уменьшение энергопотребления на 10‑15 % благодаря меньшему числу FLOPs | Потребность в GPU/FPGA для ускорения 1×1‑сверток | Raspberry Pi + внешняя NPU |
| **Обучение на устройстве (few‑shot)** | Финальный слой + fine‑tuning | Добавить небольшую обучаемую часть (1‑2 слоя) | Возможность адаптации модели к новым классам без полной переобучения | Ограниченная память для хранения градиентов | Raspberry Pi + ARM CPU |

### Применимость по направлениям  
| Направление | Возможность | Почему |
|-------------|-------------|--------|
| Computer Vision | Да | Модель специально для классификации изображений. |
| LLM/NLP | Нет | Архитектура ориентирована на сверточные операции, не подходит для трансформеров. |
| Embedded/MCU | Возможно | Требует небольшого объёма памяти, но MCU без DSP/FPGA может не справиться с 3‑путевыми блоками. |
| Mobile | Да | Легковесная, подходит для мобильных CPU/NPU. |
| Robotics | Возможно | Для задач распознавания объектов, но задержка может быть критична без ускорителя. |
| CPU inference | Да | Достаточно простая, работает на ARM‑CPU. |
| GPU/NPU inference | Да | Поддержка 1×1‑сверток и параллельных путей хорошо масштабируется. |
| Training | Нет | Нет доказательств эффективности обучения на больших датасетах. |
| Memory | Да | Параметры модели небольшие, но точные цифры не указаны. |
| Energy efficiency | Да | Уменьшение FLOPs → потенциальное снижение энергии. |
| Architectures | Да | Предлагает новый блок‑конструктор. |
| Audio/Speech | Нет | Не предназначено для 1‑D сигналов. |
| Time series | Нет | Нет доказательств работы с 1‑D данными. |
| Generative AI | Нет | Не содержит декодера/генератора. |
| Reinforcement learning | Нет | Нет интеграции с RL‑циклом. |
| Scientific ML | Нет | Нет применения к научным задачам. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: MobileNetV2 на Raspberry Pi (ARM Cortex‑A72) с 224×224 входом.  
- **Изменение**: заменить MobileNetV2 на TripleNet, сохранив тот же вход и размер выходного слоя.  
- **Датасет**: CIFAR‑100 (100 классов) с увеличенным разрешением 224×224, чтобы оценить масштабируемость.  
- **Метрики**:  
  - Время инференса (мс)  
  - Потребляемая энергия (мВт·ч) измеряемая через INA219  
  - Память (КБ)  
  - Точность (Top‑1).  
- **Критерий успеха**:  
  - Сокращение времени инференса ≥ 10 %  
  - Снижение энергопотребления ≥ 5 %  
  - Точность ≥ 95 % от MobileNetV2.  

Если TripleNet не покажет улучшений по этим метрикам, перенос считается необоснованным.

**Исходная аннотация (EN):**

With the good performance of deep learning algorithms in the field of computer vision (CV), the convolutional neural network (CNN) architecture has become a main backbone of the computer vision task. With the widespread use of mobile devices, neural network models based on platforms with low computing power are gradually being paid attention. However, due to the limitation of computing power, deep learning algorithms are usually not available on mobile devices. This paper proposes a lightweight convolutional neural network, TripleNet, which can operate easily on Raspberry Pi. Adopted from the concept of block connections in ThreshNet, the newly proposed network model compresses and accelerates the network model, reduces the amount of parameters of the network, and shortens the inference time of each image while ensuring the accuracy. Our proposed TripleNet and other state-of-the-art (SOTA) neural networks perform image classification experiments with the CIFAR-10 and SVHN datasets on Raspberry Pi. The experimental results show that, compared with GhostNet, MobileNet, ThreshNet, EfficientNet, and HarDNet, the inference time of TripleNet per image is shortened by 15%, 16%, 17%, 24%, and 30%, respectively. The detail codes of this work are available at https://github.com/RuiyangJu/TripleNet.
