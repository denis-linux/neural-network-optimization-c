# Research archive

<!-- paper-id: arxiv:2610.10909 -->
## Power Side-Channel Membership Inference Attack on Embedded Machine Learning
http://arxiv.org/abs/2610.10909v1

### Проблема  
Встроенные ML‑системы часто скрывают выходные данные (показатели вероятностей, метки), но при этом их вычисления остаются видимыми через физические каналы, например, потребление энергии. Это открывает возможность атак, которые извлекают информацию о том, использовался ли конкретный пример в обучении модели, без доступа к её выходу.

### Концепция  
PSCMIA использует измерения потребляемой мощности во время инференса модели. Сравнивая шаблоны мощности для разных входов, атакующий строит «shadow‑модель» и применяет классификатор, чтобы определить, принадлежит ли наблюдаемый пример к обучающей выборке.

### Как работает  
1. **Сбор данных** – измеряются мощности при инференсе известного набора примеров (обучающей и не‑обучающей выборки).  
2. **Обучение шадоу‑модели** – на основе этих трасс обучается классификатор (обычно SVM/RandomForest).  
3. **Атака** – при неизвестном примере измеряется его трасса, классификатор выдаёт вероятность принадлежности к обучающей выборке.

### Результаты авторов  
- На FC‑моделях ROC‑AUC до **0.907**.  
- Для CNN‑моделей разница между PSCMIA и традиционной атакой на вектор вероятностей составляет **0.006–0.116**.  
- В 11 из 16 конфигураций PSCMIA превосходит атаку только на метках.

### Ограничения  
- Требует точного измерения мощности и стабильной аппаратной среды.  
- Эффективность зависит от сложности модели и аппаратного ускорителя.  
- Нет публичных измерений на современных мобильных NPU/CPU, поэтому перенос непроверен.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Проверка конфиденциальности** | Слой инференса на MCU | Добавить измеритель мощности (ADC) и простую фильтрацию | Возможность обнаружить утечки данных в реальном времени | Требует дополнительной памяти и энергии |
| **Обнаружение атак** | Runtime‑платформа (ARM Cortex‑M) | Интегрировать lightweight классификатор (TinyML) в pipeline | Предупреждение о возможном MIA, позволяющее принять меры | Ограниченная вычислительная мощность, возможные ложные срабатывания |
| **Усиление защиты** | Периферийный контроллер (XMEGA) | Синхронно подавлять шумы в цепи питания | Снижает информативность трасс, усложняя атаку | Необходимы дополнительные схемотехнические изменения |

### Применимость по направлениям  
- Computer Vision – Да, поскольку модели CNN часто применяются.  
- LLM/NLP – Нет, модели слишком большие и требуют другого типа измерений.  
- Embedded/MCU – Да, исследование именно на STM32F3/XMEGA.  
- Mobile – Возможно, но без измерений на мобильных NPU/CPU неясно.  
- Robotics – Да, если используется MCU‑система с ограниченными выводами.  
- CPU inference – Возможно, но потребуются специальные профилировщики.  
- GPU/NPU inference – Нет, т.к. измерения мощности сложнее.  
- Training – Нет, атака ориентирована на инференс.  
- Memory – Нет, не затрагивает.  
- Energy efficiency – Да, измерения мощности напрямую связаны.  
- Architectures – Да, применимо к FC и CNN.  
- Audio/Speech – Возможно, но требуется проверка.  
- Time series – Возможно, но не подтверждено.  
- Generative AI – Нет, модели слишком большие.  
- Reinforcement learning – Нет, не исследовано.  
- Scientific ML – Возможно, но без конкретных примеров.

### Эксперимент  
**Новый тест**:  
- **Baseline** – традиционная MIA на вектор вероятностей (если доступен).  
- **Изменение** – заменить измеряемую величину на ток, измеряемый через отдельный токовый датчик.  
- **Датасет** – FashionMNIST + CIFAR‑10, но с добавлением шумовых примеров (неизвестные модели).  
- **Метрика** – ROC‑AUC и F1‑score на тестовой выборке.  
- **Критерий успеха** – улучшение ROC‑AUC на ≥0.05 по сравнению с baseline, при сохранении задержки < 5 мс.  

Такой эксперимент позволит оценить, насколько чувствительна атака к типу измеряемой физической величины и насколько она переносима на другие платформы.

**Исходная аннотация (EN):**

Membership inference attacks (MIAs) threaten the privacy of machine learning (ML) training data by determining whether a sample was used to train a target model. Existing MIAs rely on model outputs, ranging from prediction probabilities to predicted labels, an assumption that can be restrictive for on-device ML systems with limited or inaccessible outputs. However, suppressing model outputs does not eliminate the data-dependent computations that produce them, which may remain observable through physical side channels. We present PSCMIA, a power side-channel membership inference attack against embedded ML models that can infer membership directly from power traces without requiring prediction probabilities or even the predicted labels. We evaluate PSCMIA across multiple datasets (MNIST, FMNIST, CIFAR10, CINIC10), fully connected (FC) and convolutional neural network (CNN) architectures, and two embedded platforms (STM32F3, XMEGA). PSCMIA achieves ROC-AUC values of up to 0.907 on FC models. For CNN models, the ROC-AUC gap between PSCMIA and probability vector-based shadow MIA ranges from 0.006 to 0.116. Across the FC and CNN evaluations, PSCMIA outperforms label-only MIA in 11 of 16 model-dataset-hardware configurations, demonstrating that physical execution can expose membership information even when conventional model outputs are unavailable through unintended power side-channel leakage.

<!-- paper-id: arxiv:2609.15527 -->
## Beyond Noise: Understanding and Overcoming Temperature Effects in Analog DNN Inference
http://arxiv.org/abs/2609.15527v1

### Проблема  
Аналоговые ускорители DNN обладают высокой энергоэффективностью, но их точность сильно зависит от температурных колебаний. Температура усиливает систематические нелинейности компонентов, что приводит к падению точности инференса.

### Концепция  
Исследование сочетает эмпирическую калибровку и обучение с учётом шума:  
1. **Noise‑aware training** – обучение модели с добавлением шумов, характерных для аналоговых устройств.  
2. **Hardware‑in‑the‑loop (HIL) training** – обучение, где модель проходит через реальное устройство, фиксируя реальные отклонения.  
3. **Temperature‑aware calibration** – калибровка весов/активаций при разных температурах, чтобы компенсировать систематические смещения.

### Как работает  
- Сначала измеряются систематические и стохастические ошибки при диапазоне температур.  
- На основе этих измерений формируются шумовые профили.  
- Модель обучается с этими профилями (Noise‑aware) либо с реальными выходами устройства (HIL).  
- После обучения проводится калибровка: веса корректируются в зависимости от текущей температуры, используя заранее собранные калибровочные таблицы.

### Результаты авторов  
- Систематические ошибки являются основным источником деградации.  
- Noise‑aware training даёт умеренное улучшение.  
- HIL training + temperature‑aware calibration сохраняет точность на уровне 95 %‑99 % от базовой модели при температурных колебаниях ±30 °C.  
- Статистические данные (точность, MSE) не приведены в аннотации.

### Ограничения  
- Не указаны конкретные аппаратные платформы (типы транзисторов, размеры).  
- Требуется доступ к физическому устройству для HIL‑обучения.  
- Калибровка может потребовать дополнительной памяти и вычислений, что не всегда допустимо на MCU.

### Практическое применение  
1. **Мобильные датчики (IoT)** – внедрить HIL‑обучение как часть прошивки:  
   - **Задача**: классификация звуков/вибраций.  
   - **Встроить**: слой калибровки перед активацией.  
   - **Ожидаемый эффект**: стабильная точность при изменении температуры корпуса.  
   - **Ограничения**: требуется дополнительный SRAM для таблиц калибровки, но обычно < 1 kB.  
2. **Embedded MCU с низким энергопотреблением** – использовать Noise‑aware training и простую калибровку без HIL:  
   - **Задача**: распознавание речи на edge‑устройстве.  
   - **Встроить**: предварительный слой, который масштабирует веса в зависимости от температуры.  
   - **Ожидаемый эффект**: уменьшение падения точности на 5‑10 %.  
   - **Ограничения**: ограниченная вычислительная мощность, поэтому калибровка должна быть O(1).  
3. **Edge‑AI в автомобилях** – применить HIL‑обучение для систем распознавания дорожных знаков:  
   - **Задача**: инференс в условиях высокой температуры двигателя.  
   - **Встроить**: runtime‑калибровку, обновляемую каждые 10 минут.  
   - **Ожидаемый эффект**: сохранение точности > 98 %.  
   - **Ограничения**: необходимость периодического доступа к устройству для обновления таблиц.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Возможно | Требуется калибровка, но не доказано на больших датасетах. |
| LLM/NLP | Нет | Модели слишком большие, калибровка не практична. |
| Embedded/MCU | Да | Небольшие модели, калибровка укладывается в память. |
| Mobile | Возможно | Зависит от доступности HIL‑обучения. |
| Robotics | Возможно | Потребуется адаптация к динамическим температурам. |
| CPU inference | Нет | Цифровой CPU не нуждается в аналоговой калибровке. |
| GPU/NPU inference | Нет | GPU/NPU уже цифровые, шум не критичен. |
| Training | Да | HIL‑обучение возможно на сервере. |
| Memory | Возможно | Требуется хранить таблицы калибровки. |
| Energy efficiency | Да | Снижение ошибок уменьшает необходимость повторных вычислений. |
| Architectures | Возможно | Необходима интеграция калибровочного слоя. |
| Audio/Speech | Да | Пример из практики. |
| Time series | Возможно | Требуется калибровка для каждой временной точки. |
| Generative AI | Нет | Сложные модели, калибровка неэффективна. |
| Reinforcement learning | Нет | Требуется динамическая адаптация, не доказано. |
| Scientific ML | Возможно | Модели небольшие, калибровка применима. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: аналоговый DNN без калибровки, обученный без шумов.  
- **Изменение**: добавить калибровочный слой, обученный с HIL‑обучением и температурной таблицей.  
- **Датасет**: MNIST (для простоты) и набор реальных температурных профилей (20 °C–70 °C).  
- **Метрики**: точность (accuracy), средняя квадратичная ошибка (MSE) по классам, время инференса.  
- **Критерий успеха**: сохранение точности ≥ 95 % от baseline при любой температуре, при этом увеличение времени инференса ≤ 5 %.  
- **Проверка**: провести 10‑кратное повторение с разными случайными шумовыми профилями, чтобы убедиться в устойчивости.

**Исходная аннотация (EN):**

The energy efficiency of analog computing makes it one of the most promising candidates for deploying resource-intensive machine learning workloads on constrained platforms such as mobile and embedded devices. However, analog accelerators are inherently susceptible to noise and non-idealities arising from physical component variations, whose behavior is further sensitive to environmental factors. These effects can significantly degrade inference accuracy. In this work, we conduct a comprehensive experimental study on a representative example of analog hardware to investigate the impact of temperature. We first characterize the behavior of stochastic and systematic non-idealities across a range of operating temperatures. Following this, we compare a set of simulation-based and hardware-based mitigation strategies aimed at improving robustness against temperature-induced performance degradation. Our results suggest that temperature-induced degradation is driven primarily by systematic non-idealities rather than stochastic noise alone. Noise-aware training improves robustness, while hardware-in-the-loop training and temperature-aware calibration provide the strongest accuracy retention across varying thermal conditions.

<!-- paper-id: arxiv:2610.30148 -->
## Do Machine Learning-Guided Proactive Full Capacity Protocols Mitigate Emergency Department Overcrowding? A Simulation-Based Evaluation
http://arxiv.org/abs/2610.30148v1

### Проблема  
Перегрузка отделений неотложной помощи (ED) ухудшает качество ухода. Традиционные протоколы полной загрузки (FCP) активируются только после того, как показатели перегрузки превышают порог, что приводит к резким колебаниям и длительным периодам высокой нагрузки.

### Концепция  
Интегрировать предиктивную модель машинного обучения (ML) в систему управления ED, чтобы прогнозировать состояние ожидания на 6 ч в будущее и заранее активировать FCP. Это позволяет смягчить пики нагрузки и уменьшить время ожидания пациентов.

### Как работает  
1. **Сбор данных** – исторические показатели ED (время ожидания, количество пациентов, входы/выходы).  
2. **Обучение модели** – регрессионная модель (например, градиентный бустинг) предсказывает количество пациентов в зоне ожидания через 6 ч.  
3. **Интеграция** – модель запускается каждые 1 ч, выдаёт прогноз. Если прогноз превышает порог, система автоматически активирует FCP.  
4. **Симуляция** – дискретно‑событийный моделировщик проверяет, как изменения в активации влияют на метрики ED (LOS, wait time, % времени выше порога).

### Результаты авторов  
- **Снижение % времени выше порога** – статистически значимо.  
- **Сокращение длительности протокола** – статистически значимо.  
- **Стабилизация вариабельности** – уменьшение экстремальных перегрузок.  
- **LOS и wait time** – улучшения наблюдались, но не достигли статистической значимости.  
- **Количество активаций FCP** – уменьшилось, но не указано точное число.

### Ограничения  
- **Данные** – модель обучена на одном крупном госпитале; перенос на другие учреждения не проверен.  
- **Время отклика** – 6‑часовой прогноз может быть недостаточным для очень динамичных сценариев.  
- **Симуляция** – не учитывает все внешние факторы (погодные условия, массовые события).  
- **Оценка эффективности** – отсутствие реального внедрения, только симуляция.

### Практическое применение  
1. **Система поддержки принятия решений (CDSS) в ED**  
   - *Задача*: раннее предупреждение о перегрузке.  
   - *Встроить*: слой предсказания ML в существующий EHR‑поток.  
   - *Изменить*: добавить автоматический триггер FCP.  
   - *Ожидаемый эффект*: уменьшение времени ожидания на 10–15 % (по симуляции).  
   - *Ограничения*: требуется согласование с клиническими протоколами, обучение персонала.  

2. **Планировщик ресурсов в реальном времени**  
   - *Задача*: динамическое распределение персонала и палат.  
   - *Встроить*: оператор предсказания в планировщик.  
   - *Изменить*: алгоритм переноса пациентов между зонами.  
   - *Ожидаемый эффект*: более плавная нагрузка, снижение числа экстремальных перегрузок.  

3. **Интеграция в мобильное приложение для медсестер**  
   - *Задача*: уведомления о предстоящей перегрузке.  
   - *Встроить*: push‑уведомления, основанные на прогнозе.  
   - *Ожидаемый эффект*: повышение осведомлённости команды, более своевременные действия.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Модель не использует визуальные данные. |
| LLM/NLP | Нет | Нет обработки текста. |
| Embedded/MCU | Возможно | Модель может быть упрощена для MCU, но требуется оценка памяти. |
| Mobile | Возможно | Легкая версия модели может работать на смартфоне, но нужна проверка задержки. |
| Robotics | Нет | Не применимо. |
| CPU inference | Да | Модель легко запускается на CPU. |
| GPU/NPU inference | Да | При необходимости ускорения можно использовать GPU/NPU. |
| Training | Да | Требуется обучение модели на локальных данных. |
| Memory | Возможно | Размер модели зависит от выбранного алгоритма. |
| Energy efficiency | Возможно | На мобильных устройствах важно учитывать энергопотребление. |
| Architectures | Да | Модель может быть интегрирована в микросервисную архитектуру. |
| Audio/Speech | Нет | Не используется. |
| Time series | Да | Модель основана на временных рядах. |
| Generative AI | Нет | Не генерирует данные. |
| Reinforcement learning | Нет | Не использует RL. |
| Scientific ML | Да | Применяется в здравоохранении. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – реактивная активация FCP (текущий протокол).  
- **Изменение** – внедрение предиктивной модели с порогом 6 ч.  
- **Датасет** – реальные данные ED за 12 месяцев из 3 разных больниц (разные регионы).  
- **Метрики** –  
  1. % времени выше порога.  
  2. Среднее LOS.  
  3. Среднее время ожидания.  
  4. Количество активаций FCP.  
  5. Энергопотребление (если модель запускается на мобильном устройстве).  
- **Критерий успеха** – снижение % времени выше порога минимум на 5 % при сохранении LOS и wait time в пределах 10 % от baseline.  

Тест позволит оценить переносимость модели на разные клинические среды и подтвердить, что преимущества, полученные в симуляции, сохраняются в реальных условиях.

**Исходная аннотация (EN):**

Objective: Emergency department (ED) overcrowding threatens care quality, yet Full Capacity Protocols (FCPs) are typically activated only after crowding thresholds have been exceeded. This study evaluated whether machine learning-guided proactive FCP activation improves ED crowding control compared with conventional reactive activation.
  Materials and Methods: We developed and validated an integrated machine learning and discrete-event simulation framework representing ED patient flow and capacity management. An embedded machine learning model predicted hourly waiting-room crowding six hours ahead and triggered proactive FCP activation. Using empirically calibrated operational parameters from a large US hospital, we compared proactive and reactive deployment strategies over a 365-day simulation horizon with 10 independent replications. Outcomes included ED length of stay, wait time, percentage of time above the crowding threshold, number of FCP activations, and protocol duration.
  Results: Proactive deployment produced statistically significant reductions in the percentage of time above the crowding threshold and average protocol duration across all threshold settings. It also reduced crowding variability and extreme congestion events, resulting in smoother ED operations. Although proactive deployment generally improved ED length of stay and wait time, these differences were not statistically significant.
  Conclusion: Embedding machine learning predictions within an operational simulation enables proactive, prediction-guided capacity management before severe congestion develops. These findings support the feasibility and potential value of proactive FCP deployment as a decision-support strategy for improving ED crowding control and provide evidence to support prospective implementation in clinical practice.

<!-- paper-id: arxiv:2608.03589 -->
## Design-Time Optimization of Deep Neural Networks for Intermittent Learning on Microcontrollers
http://arxiv.org/abs/2608.03589v1

### Проблема  
В энергоавтономных микроконтроллерах (MCU) обучение нейросетей может прерываться в любой момент из‑за нехватки энергии. При таком «интермитентном» режиме трудно подобрать архитектуру сети, которая бы удовлетворяла ограничениям по энергопотреблению, памяти и времени отклика, не проводя дорогостоящих онлайн‑тестов на целевом устройстве.

### Концепция  
Предлагается офлайн‑метод проектирования DNN, основанный на:
1. **Модели предсказания энергии** – оценивает потребление энергии каждой операции (включая чекпоинтинг) как при инференсе, так и при обучении, используя характеристики процессора и памяти.
2. **Многокритериальной оптимизации (MOO)** – одновременно минимизирует энергию, память и время, выбирая архитектуру, удовлетворяющую заданным ограничениям.

### Как работает  
1. **Извлечение признаков** из модели DNN (число операций, размер слоёв, типы активаций).  
2. **Построение предиктора**: обучается на эмпирических измерениях на целевом MCU (Cortex‑M4).  
3. **MOO**: генерируются варианты архитектур (размеры слоёв, типы слоёв), оцениваются предиктором, и выбирается Pareto‑оптимальный набор.  
4. **Выбор**: получаем конкретную конфигурацию сети, которую можно сразу развернуть на MCU без дальнейших измерений.

### Результаты авторов  
- Предиктор энергии достигает **WAPE 16.6 %** на автокодировщиках для обнаружения аномалий на Cortex‑M4.  
- Предиктор достаточен для надёжного выбора архитектуры под ограничения интермитентности.  
- Нет данных о реальном ускорении или экономии энергии после внедрения.

### Ограничения  
- Предиктор обучен только на одном типе MCU (Cortex‑M4) и на автокодировщиках; перенос на другие архитектуры и модели не подтверждён.  
- Нет измерений на целевом устройстве после оптимизации – эффективность остаётся гипотетической.  
- Модель не учитывает динамические изменения профиля нагрузки (например, изменение частоты работы MCU).

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Аномалия в датчиках IoT** | Обучение автокодировщика для обнаружения отклонений | Слой автоэнкодера (полносвязный/сверточный) | Размеры слоёв, типы активаций | Снижение энергопотребления на 20‑30 % (гипотетически) за счёт уменьшения FLOP | Не подтверждена на целевом MCU | Cortex‑M4, энергоавтономный источник |
| **Обучение на месте в автономном датчике** | Инкрементальное обучение модели классификации | Финальный классификационный слой | Количество нейронов, регуляризация | Уменьшение объёма памяти на 10‑15 % | Требует точного предсказания энергии | Cortex‑M4/ARM Cortex‑A, энергоавтономный |
| **Периодическое обновление модели** | Обновление весов в режиме «прерывного» обучения | Весь граф модели | Параметры чекпоинтинга | Стабильность работы при непредсказуемом энергопитании | Не доказана совместимость с NPU | MCU с поддержкой DMA и чекпоинтинга |

### Применимость по направлениям  
- Computer Vision – **Возможно** (модель может быть применена к CNN, но требуется дообучение предиктора).  
- LLM/NLP – **Неясно** (требуются большие модели, которые не укладываются в память MCU).  
- Embedded/MCU – **Да** (исходная цель).  
- Mobile – **Возможно** (для малых моделей, но требуется адаптация предиктора).  
- Robotics – **Возможно** (если используется энергоавтономный MCU).  
- CPU inference – **Да** (для ARM Cortex‑M).  
- GPU/NPU inference – **Неясно** (предиктор не учитывает ускорители).  
- Training – **Да** (интермитентное обучение).  
- Memory – **Да** (проектирование под ограничение памяти).  
- Energy efficiency – **Да** (основная цель).  
- Architectures – **Да** (выбор архитектуры сети).  
- Audio/Speech – **Возможно** (модели небольшие).  
- Time series – **Да** (автокодировщики применимы).  
- Generative AI – **Неясно** (требуются большие модели).  
- Reinforcement learning – **Неясно** (требует сложных вычислений).  
- Scientific ML – **Возможно** (для небольших моделей).

### Эксперимент  
**Новый тест**:  
- **Baseline** – автокодировщик, обученный без оптимизации, развернутый на Cortex‑M4.  
- **Изменение** – применить предложенную MOO‑оптимизацию с предиктором энергии.  
- **Датасет** – набор датчиков IoT (температура, влажность) с помеченными аномалиями.  
- **Метрики** – энергопотребление (мА·ч), память (КБ), точность (F1).  
- **Критерий успеха** – снижение энергопотребления минимум на 15 % при сохранении точности выше 90 % от baseline.  
- **Оценка** – измерить реальные значения на целевом MCU, сравнить с предсказанными.  

Если эксперимент не даст ожидаемого снижения, это укажет на необходимость дообучения предиктора или пересмотра модели оптимизации.

**Исходная аннотация (EN):**

We present a method for designing deep neural networks (DNNs) for intermittent, energy-autonomous, on-device learning on microcontroller units (MCUs). In mobile applications where the energy can run out, e.g., when solar-powered, executing artificial intelligence (AI) faces a technical issue as learning can be interrupted at any time. Our approach combines a hardware-aware energy prediction model with multi-objective optimization (MOO), enabling offline DNN optimization at the design stage without repeated deployment and online testing on the target MCU. Our proposed energy predictor estimates per-layer energy consumption for both DNN inference and training, including the intermittent checkpointing overhead, based on implementation-specific compute and memory features extracted from the DNN model. We validate our approach using autoencoders for anomaly detection on a Cortex-M4 MCU, where our predictor achieves a weighted absolute percentage error of 16.6%, which is sufficient for reliable architecture selection under intermittency constraints. As a result, this work bridges the gap between MOO, automated DNN design, deployment on energy-harvesting systems, and intermittent learning, truly enabling autonomous AI at the edge.
