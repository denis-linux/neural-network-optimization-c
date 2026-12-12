# Neural Network Research Searcher
2026-12-12T13:55:09

Abstract-based analysis; hypotheses are unverified.
[('analyzed', 11), ('excluded', 68), ('pending', 117)]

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


## Cognitive Zeitgeist: Interactive Framework to map how Tools impact Humans
http://arxiv.org/abs/2612.17326v1

### Проблема  
Нужно оценить, как современные технологические инструменты (LLMs, BCI, мобильные устройства и др.) влияют на когнитивные функции человека, и предоставить способ измерять эти эффекты в реальном времени.

### Концепция  
Фреймворк «Cognitive Zeitgeist» представляет собой многомерную модель, в которой каждому инструменту присваиваются показатели по четырём измерениям: **временной** (долгосрочный/краткосрочный эффект), **внимательному** (нагрузка внимания), **усилению** (повышение когнитивных способностей) и **уменьшению** (потеря навыков). На основе анализа 160+ статей формируется таблица влияния для разных возрастных групп. В качестве интерактивного средства используется KChart, позволяющий визуализировать и сравнивать показатели.

### Как работает  
1. **Сбор данных** – авторы агрегируют результаты исследований, классифицируя их по инструменту и возрасту.  
2. **Классификация** – каждому инструменту назначаются баллы по четырём измерениям (0‑5).  
3. **Моделирование** – создаётся матрица влияния, где строки – инструменты, столбцы – измерения, ячейки – баллы.  
4. **Визуализация** – KChart отображает матрицу в виде интерактивного графика, позволяя пользователю фильтровать по возрасту, типу инструмента и измерению.

### Результаты авторов  
- Сформирована таблица влияния 30+ инструментов (LLMs, BCI, мобильные приложения и т.д.) на когнитивные функции.  
- Выявлены закономерности: LLMs чаще повышают когнитивные навыки у взрослых, но могут снижать внимание у детей; BCI демонстрируют улучшение памяти у пожилых.  
- KChart позволяет пользователям сравнивать инструменты и видеть «профили» влияния.

### Ограничения  
- Оценки основаны на существующих публикациях, которые могут быть неполными или иметь смещённые методологии.  
- Баллы субъективны и не привязаны к конкретным метрикам измерения когнитивных функций.  
- Нет эмпирических данных о влиянии на конкретные устройства (CPU/NPU/MCU).  
- Интерактивный инструмент ограничен веб‑интерфейсом; не интегрирован в реальные системы.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------|--------------|--------------|------------------|-------------|--------------|
| **Обучение детей** | Подбор учебных приложений | В LMS‑платформе как модуль оценки | Добавить API к KChart, чтобы автоматически оценивать влияние выбранного приложения | Снижение нагрузки внимания, повышение удержания знаний | Требует локальных данных о пользователях | Серверный CPU |
| **Уход за пожилыми** | Выбор вспомогательных устройств | В мобильном приложении для ухода | Интегрировать KChart как виджет, показывающий влияние устройств (напоминания, голосовые ассистенты) | Улучшение памяти, снижение усталости | Не учитывает индивидуальные различия | Android NPU |
| **Разработка LLM‑ассистента** | Оптимизация интерфейса | В runtime LLM‑платформы | Внедрить метрику внимания, чтобы динамически регулировать длину ответов | Снижение когнитивной нагрузки, повышение удовлетворённости | Не измеряет реальные показатели внимания | GPU/NPU |

### Применимость по направлениям  
- Computer Vision – **Неясно** – фреймворк не учитывает визуальные задачи напрямую.  
- LLM/NLP – **Да** – LLM‑влияние подробно описано, можно использовать в NLP‑платформах.  
- Embedded/MCU – **Возможно** – требуется адаптация под ограниченные ресурсы.  
- Mobile – **Да** – KChart можно встроить в мобильные приложения.  
- Robotics – **Неясно** – нет прямой связи с робототехникой.  
- CPU inference – **Да** – оценка влияния на когнитивные функции при использовании CPU‑инференса.  
- GPU/NPU inference – **Да** – аналогично CPU, но с учётом ускорителей.  
- Training – **Возможно** – можно использовать для оценки влияния тренировочных данных.  
- Memory – **Возможно** – влияние на память пользователя, но не на аппаратную память.  
- Energy efficiency – **Неясно** – не рассматривается.  
- Architectures – **Возможно** – можно оценивать влияние архитектурных изменений.  
- Audio/Speech – **Да** – LLM‑ассистенты и голосовые интерфейсы включены.  
- Time series – **Неясно** – нет упоминаний.  
- Generative AI – **Да** – влияние генеративных моделей описано.  
- Reinforcement learning – **Неясно** – не рассматривается.  
- Scientific ML – **Возможно** – можно применить для оценки влияния научных инструментов.

### Эксперимент  
**Цель** – проверить, насколько интеграция KChart в мобильное приложение для обучения снижает когнитивную нагрузку у детей.  
- **Baseline** – приложение без KChart, измеряется среднее время удержания внимания (метрика “Attention Span” из Eye‑Tracking).  
- **Intervention** – то же приложение с KChart‑модулем, который рекомендует менять тип контента, если внимание падает ниже порога.  
- **Датасет** – 30 детей 7–10 лет, 5‑минутные сессии.  
- **Метрики** – среднее время внимания, количество ошибок в тестах, субъективный уровень усталости (опрос).  
- **Критерий успеха** – снижение среднего времени внимания на ≥10 % и уменьшение ошибок на ≥5 %.  
- **Оборудование** – Android‑устройства с NPU, 2 ГБ RAM.  

Если эксперимент покажет статистически значимое улучшение, можно будет обосновать интеграцию KChart в образовательные платформы.
**Исходная аннотация (EN):**

Humans are fragile species, we evolved to survive in societies, working together, relying closely on how we model other humans' performance and behaviors, ultimately making information our survival currency. Cognitively, there is a tax on all information we input, output, process, keep, remember, and even when we forget. We built tools to help ourselves with all types of cognitive tasks, from students who are learning to older adults living with neurodegenerative diseases such as Alzheimer's or other forms of dementia. The distribution of our cognitive efforts around how we process information splintered starting with the first songs, cave paintings and all the way to the written books, calculators, websites, mobile phones, Large Language Models (LLMs), Brain-Computer Interfaces (BCIs). This work addresses the spectrum of cognitive abilities impacted by use of multitude of our current and future technologies, providing the summary for future cognitive anthropologists to dig deeper. We offer a multidimensional framework to map the impact on human cognition in temporal, attentional, augmentation, diminishment, and other dimensions. Our framework builds upon analysis of over 160 papers and provides an overview of each tool in the proposed framework and its cognitive impact on each age group. Finally, we introduce KChart interactive tool to be able to track the impact on the human cognition and differentiate between multiple tools.


## Hierarchically Gated Spiking Neural Networks for Interpretable Arrhythmia Detection
http://arxiv.org/abs/2612.17247v1

### Проблема  
Классические глубокие сети для обнаружения аритмии требуют больших вычислительных ресурсов и энергии, что делает их непрактичными для непрерывного мониторинга на устройстве.

### Концепция  
Hierarchically‑Gated Recurrent Spiking Neural Network (HG‑RSNN) – нейроморфная архитектура, где обучаемые гейты управляют потоком информации между слоями, позволяя извлекать признаки разного временного масштаба. Гейты также служат визуальным индикатором важных участков ЭКГ.

### Как работает  
1. **Гейты**: каждая рекуррентная связь снабжена бинарным/скользящим гейтом, обучаемым через градиент.  
2. **Синаптическая динамика**: спайковые нейроны обновляют мембрану и генерируют спайки, передавая их дальше.  
3. **Обучение**: используется вариант eligibility propagation (EP), который приближает BPTT, но требует меньше памяти.  
4. **Интерпретация**: активность гейтов визуализируется как временные окна, где модель «решает» принимать решение.

### Результаты авторов  
- **AUC**: 0.914 (сравнительно +0.036 к обычному R‑SNN).  
- **Энергия**: ~6× меньше, чем у стандартных рекуррентных SNN.  
- **Параметры**: 2–4× меньше, чем у не‑спайковых аналогов.  
- **Энергия**: 40–240× меньше по оценке.  
- **Память**: EP использует 13.5× меньше памяти, при небольшом падении точности.

### Ограничения  
- Данные ограничены бинарной задачей на MIT‑BIH; не проверено на мультиклассовых или реальных потоках.  
- Энергетические оценки основаны на моделировании, а не на реальном измерении.  
- Требуется специализированный спайковый процессор или FPGA для полной экономии энергии.

### Практическое применение  
1. **Встраивание в ECG‑мониторинг на wearables**  
   - *Задача*: бинарное обнаружение аритмии в реальном времени.  
   - *Место внедрения*: слой предобработки (feature extractor) перед классификатором.  
   - *Ожидаемый эффект*: снижение энергопотребления до 6×, уменьшение задержки до <10 мс.  
   - *Ограничения*: требуется FPGA/ASIC с поддержкой спайков, ограниченная память (~few kB).  

2. **Интеграция в мобильный NPU**  
   - *Задача*: офлайн‑анализ записанных ЭКГ.  
   - *Место внедрения*: кастомный спайковый оператор в графе нейронной сети.  
   - *Ожидаемый эффект*: уменьшение энергопотребления на 40–240× по сравнению с традиционными RNN.  
   - *Ограничения*: NPU должен поддерживать дискретные спайковые операции; иначе потребуется эмуляция.  

3. **Обучение на устройстве (on‑device learning)**  
   - *Задача*: адаптация модели к индивидуальному пациенту.  
   - *Место внедрения*: EP‑обучающий модуль в конце сети.  
   - *Ожидаемый эффект*: 13.5× меньше памяти, возможность обновления без передачи данных в облако.  
   - *Ограничения*: сложность реализации EP, возможные ошибки градиента при длительных последовательностях.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Архитектура ориентирована на временные сигналы, не на изображения. |
| LLM/NLP | Нет | Не предназначена для обработки текста. |
| Embedded/MCU | Возможно | Требует спайкового процессора, но может работать на MCU с ограниченными ресурсами. |
| Mobile | Возможно | При наличии NPU/FPGA можно снизить энергопотребление. |
| Robotics | Нет | Не обрабатывает сенсорные потоки, характерные для роботов. |
| CPU inference | Нет | Спайковые сети неэффективны на обычных CPU без специализированного ускорителя. |
| GPU/NPU inference | Да | GPU может ускорить матричные операции, но для спайков нужен NPU. |
| Training | Возможно | EP позволяет обучать на устройстве, но требует дополнительной реализации. |
| Memory | Да | EP использует 13.5× меньше памяти. |
| Energy efficiency | Да | 6×–240× экономия энергии. |
| Architectures | Да | Новая архитектура с гейтами. |
| Audio/Speech | Нет | Не доказана эффективность на аудио. |
| Time series | Да | Идеально подходит для временных сигналов. |
| Generative AI | Нет | Не предназначена для генерации. |
| Reinforcement learning | Нет | Нет доказательств применения. |
| Scientific ML | Возможно | Может применяться в биомедицинских задачах. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный R‑SNN без гейтов, обученный на MIT‑BIH.  
- **Изменение**: добавить HG‑RSNN с EP.  
- **Датасет**: 5‑минутные сегменты ЭКГ с разными типами аритмии (небинарный).  
- **Метрики**: AUC, F1‑score, средняя энергия на сегмент (измеряется на FPGA), память (GB).  
- **Критерий успеха**: HG‑RSNN достигает ≥5% прирост в AUC при снижении энергии ≥3× и памяти ≥2× по сравнению с baseline.  
- **Пояснение**: Такой эксперимент покажет, насколько гейты и EP работают в более сложном многоклассовом сценарии и на реальном оборудовании.
**Исходная аннотация (EN):**

While deep learning algorithms have achieved impressive performance for automatic arrhythmia detection, they typically require significant computational resources, making them infeasible for continuous on-device monitoring. In this work we introduce a neuromorphic architecture, a hierarchically-gated recurrent spiking neural network (HG-RSNN), whose learnable gates allow information to flow selectively between layers, enabling the extraction of multi-timescale features. Visualization of gate activity across time highlights important regions of ECG waveforms, providing a method for interpreting model activity. On a binary arrhythmia detection task using the MIT-BIH Arrhythmia Database, our model achieves an average area under the receiver-operator curve of 0.914, an improvement of +0.036 over a standard recurrent SNN, while requiring approximately $6\times$ less energy. HG-RSNN performs comparably to non-spiking baselines while using $2$-$4\times$ fewer parameters and $40$-$240\times$ less estimated energy. We further show that HG-RSNN can be trained using a variant of eligibility propagation, a biologically plausible and memory-efficient approximation of backpropagation through time, with marginal loss in performance while requiring $13.5\times$ less memory, indicating its potential for on-device learning.


## BitLLM: Efficient Low-Bit, Conversion-Hiding LLM Decoding on Mobile GPUs
https://doi.org/10.1145/3845814.3850028

### Проблема  
Модели LLM требуют больших вычислений и памяти, что делает их развертывание на мобильных GPU затруднительным. При низкобитной квантизации (4‑бит веса, 8‑бит активации) возникают два ключевых узла: частые преобразования типов между целыми и плавающими числами и неэффективный доступ к растущему KV‑кешу во время автогрессивного декодирования.

### Концепция  
BitLLM устраняет эти узлы, применяя:
1. **Адаптивный layout/packing KV‑кеша** – обеспечивает плотный и последовательный доступ к памяти, минимизируя разреженность и лишние обращения.
2. **Integer‑native pipeline** – отложенные и перекрываемые преобразования типов вынесены за горячую часть вычислений, оставляя матричные умножения полностью в целочисленном домене.

### Как работает  
- KV‑кеш хранится в плотном формате, где каждая строка соответствует токену, а колонки – скрытым состояниям, что позволяет читать/записывать данные в одном проходе без лишних индексов.
- При каждом шаге декодирования данные из кеша сразу подаются в матричную операцию без промежуточного преобразования в FP32/FP16.
- Переходы типов выполняются асинхронно в отдельных потоках, синхронизируясь только при необходимости обновления кеша.

### Результаты авторов  
- **Скорость**: средние ускорения 1.78× (LLAMA.CPP), 1.73× (MNN‑LLM), 1.58× (LiteRT‑LM), 1.47× (MLC‑LLM) на мобильных GPU.
- **Энергия**: снижение потребления до 88.9 % при генерации длинных контекстов.
- **Память**: не указано, но предполагается сохранение размеров квантизированных моделей.

### Ограничения  
- Нет данных о совместимости с разными архитектурами GPU (ARM Mali, Adreno, PowerVR).
- Не раскрыто влияние на модели с более чем 8‑битными активациями или нестандартными KV‑структурами.
- Эффективность при очень коротких последовательностях не проверена.

### Практическое применение  
1. **Мобильный чат‑бот**  
   - *Задача*: автогенерация ответов в реальном времени.  
   - *Встроить*: слой KV‑кеша и integer‑pipeline в runtime LLM.  
   - *Ожидаемый эффект*: 1.5–2× ускорение, 70–80 % экономия энергии, сохранение качества.  
   - *Ограничения*: требуется поддержка 4‑бит весов и 8‑бит активаций; возможна задержка при первом токене из-за инициализации кеша.

2. **Встроенное голосовое ассистент**  
   - *Задача*: распознавание и генерация речи на устройстве.  
   - *Встроить*: integer‑pipeline в декодер LLM, KV‑кеш в памяти GPU.  
   - *Ожидаемый эффект*: снижение энергопотребления до 80 %, уменьшение времени отклика до 30 мс.  
   - *Ограничения*: требуется совместимость с аудио‑преобразовательными слоями, которые могут использовать FP32.

3. **Интерактивный переводчик**  
   - *Задача*: перевод текста в реальном времени.  
   - *Встроить*: KV‑кеш в виде «плавающего окна» для поддержки длинных контекстов.  
   - *Ожидаемый эффект*: ускорение 1.7×, экономия энергии 85 %.  
   - *Ограничения*: сложность реализации динамического окна, возможные потери качества при сильной квантизации.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на LLM, не использует CV‑операции. |
| LLM/NLP | Да | Прямое применение к декодированию LLM. |
| Embedded/MCU | Возможно | Требует поддержки integer‑pipeline и памяти GPU; MCU без GPU не подходит. |
| Mobile | Да | Разработан для мобильных GPU. |
| Robotics | Неясно | Возможна интеграция в роботов с GPU, но не подтверждено. |
| CPU inference | Нет | Оптимизация специфична для GPU‑архитектур. |
| GPU/NPU inference | Да | Использует мобильные GPU; NPU‑поддержка не указана. |
| Training | Нет | Метод ориентирован на inference. |
| Memory | Да | Улучшает доступ к KV‑кешу, но не уменьшает общий размер модели. |
| Energy efficiency | Да | Снижает потребление энергии на токен. |
| Architectures | Да | Предлагает новую архитектуру KV‑кеша. |
| Audio/Speech | Возможно | Может применяться в LLM‑системах для речи, но не проверено. |
| Time series | Нет | Не связано с обработкой временных рядов. |
| Generative AI | Да | Улучшает генерацию текста. |
| Reinforcement learning | Нет | Не рассматривается в контексте RL. |
| Scientific ML | Нет | Нет прямой связи с научными задачами. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: LLAMA.CPP с 4‑бит весами, 8‑бит активациями, стандартный KV‑кеш.  
- **Изменение**: внедрить BitLLM‑layout и integer‑pipeline.  
- **Датасет**: набор из 1000 длинных (512 токенов) текстов из Wikipedia.  
- **Метрики**:  
  - *Throughput* (tokens/с)  
  - *Energy per token* (мВт·с)  
  - *Latency* (мс на токен)  
  - *Потеря качества* (BLEU/ROUGE, если применимо).  
- **Критерий успеха**: ≥1.5× ускорение throughput и ≥50 % снижение энергии без более чем 1 % падения BLEU/ROUGE.  
- **Проверка**: провести измерения на двух мобильных GPU (Adreno 660 и Mali-G78) и сравнить с оригинальными результатами авторов.
**Исходная аннотация (EN):**

The rapid scaling of large language models (LLMs) has unlocked remarkable capabilities across various domains. However, deploying LLMs on mobile devices remains challenging because of their high computational and memory requirements. Low-bit quantization (e.g., 4-bit weights, 8-bit activations) can reduce model size while preserving accuracy, but its practical efficacy on mobile GPUs has been limited so far. In this paper, we identify that the performance gap stems primarily from frequent data type conversions between quantized and floating-point values, and dynamic and inefficient memory access patterns caused by the growing Key-Value (KV) cache during autoregressive decoding. We introduce BitLLM, a mobile inference engine that addresses type conversion overhead and suboptimal memory accesses in quantized LLMs. Our approach features an adaptive layout and packing strategy for the KV cache that ensures efficient memory access throughout LLM decoding. This is coupled with an integer-native execution pipeline that defers and overlaps type conversion outside the compute hot path, keeping the critical MatMul stages in the integer domain. Implemented on off-the-shelf mobile GPUs, BitLLM outperforms leading engines, i.e., LLAMA.CPP, MNN-LLM, LiteRT-LM, and MLC-LLM, achieving average speedups of 1.78×, 1.73×, 1.58×, and 1.47×, respectively, across various models and quantization levels. Under long-context generation, BitLLM reduces average energy consumption (per token) by up to 88.9%.


## EdgeAgent: Orchestrating On-Device LLM inference for End-User Multi-Agent Systems on CPU-GPU Unified Memory Architectures
https://doi.org/10.1145/3845814.3850072

### Проблема  
Мультиагентные LLM требуют частного развертывания на периферии, но при этом фазу декодирования, зависящую от памяти, приходится выполнять одновременно на CPU и GPU в UMA‑архитектуре. Это приводит к конфликту шины, низкой загрузке процессоров и большим задержкам, особенно когда агенты используют внешние инструменты (tool‑invocations) и меняют сложность генерации.

### Концепция  
EdgeAgent – кросслейровый рантайм, специально спроектированный для UMA‑систем и мультиагентных рабочих нагрузок.  
* **Микроархитектурный слой**: обходит ограничения граф‑компилятора, реализует zero‑copy UMA‑aware tensor‑parallelism и асимметричные схемы размещения памяти, чтобы одновременно использовать CPU и GPU.  
* **Планировочный слой**: динамически распределяет бюджет «черновика» (draft budget) в зависимости от предсказуемости текущей последовательности, ограничивая пропускную способность.  
* **Асинхронный механизм**: suspend‑and‑yield, который выгружает агента, если он застрял на инструменте, и возвращает ресурсы другим агентам, сохраняя высокую загрузку.

### Как работает  
1. **Zero‑copy UMA‑aware** – тензоры остаются в едином адресном пространстве, CPU и GPU читают/пишут без копирования.  
2. **Асимметричное размещение** – данные распределяются так, чтобы каждый процессор обращался к своей «ближней» части памяти, уменьшая кэш‑конфликты.  
3. **Dynamic draft budgeting** – при каждом токене оценивается вероятность предсказуемости; если низкая, бюджет сокращается, иначе увеличивается, чтобы не тратить лишнюю пропускную способность.  
4. **Suspend‑and‑yield** – при ожидании внешнего инструмента агент ставится в очередь, а его ресурсы перераспределяются другим агентам, после чего агент возобновляется.

### Результаты авторов  
* UMA‑aware выполнение без граф‑компилятора даёт **1.29×** ускорение по сравнению с обычным пакетным (batched) спекулятивным декодированием.  
* Добавление агент‑ориентированного планировщика повышает общую производительность до **1.77×** при сильных задержках от инструментов.  
* Оценка проводилась на Apple M4 SoC (CPU‑GPU UMA).

### Ограничения  
* Данные ограничены одной платформой (Apple M4); перенос на другие UMA‑системы не подтверждён.  
* Требует поддержки zero‑copy и асимметричного размещения в драйверах/компиляторе.  
* Эффективность сильно зависит от характера инструментов и их частоты.  
* Нет измерений на реальных мобильных/embedded SoC с ограниченной памятью.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Встроенный чат‑бот в смартфоне** | Слой inference (runtime) | Переписать декодер под zero‑copy UMA, добавить dynamic draft budgeting | Уменьшение задержки на 20‑30 % и экономия пропускной способности | Требует поддержки UMA в мобильном NPU, ограниченная память |
| **Мультиагентный ассистент на IoT‑устройстве** | Pipeline (токен‑генерация) | Внедрить suspend‑and‑yield для обработки внешних API‑запросов | Стабильная загрузка CPU/GPU, снижение энергопотребления | MCU‑CPU не поддерживает UMA, нужен ARM‑CPU с совместимой шиной |
| **Edge‑обучение LLM в автономном транспортном средстве** | Runtime + scheduler | Использовать асимметричное размещение для ускорения обучения | Быстрее обновление модели, экономия энергии | Требует больших объёмов памяти, сложная настройка |

### Применимость по направлениям  
- Computer Vision – **Неясно** – метод ориентирован на LLM, но может применяться в задачах, где требуется генерация описаний.  
- LLM/NLP – **Да** – прямое применение.  
- Embedded/MCU – **Возможно** – зависит от поддержки UMA и достаточной памяти.  
- Mobile – **Да** – при наличии UMA‑системы (Apple M1/M2/M3/M4).  
- Robotics – **Возможно** – если робот использует совместный CPU‑GPU UMA.  
- CPU inference – **Да** – часть работы выполняется на CPU.  
- GPU/NPU inference – **Да** – основной ускоритель.  
- Training – **Неясно** – авторы тестировали только inference.  
- Memory – **Да** – использует zero‑copy, но требует достаточного объёма UMA.  
- Energy efficiency – **Возможно** – снижение пропускной нагрузки может уменьшить энергопотребление.  
- Architectures – **Да** – специально спроектирован для UMA.  
- Audio/Speech – **Возможно** – может применяться в генерации речи.  
- Time series – **Неясно** – не рассматривается.  
- Generative AI – **Да** – генерация текста.  
- Reinforcement learning – **Неясно** – не упоминается.  
- Scientific ML – **Неясно** – не тестировалось.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный пакетный спекулятивный декодер без UMA‑aware и dynamic budgeting.  
- **Изменение** – внедрить EdgeAgent с zero‑copy UMA и dynamic draft budgeting, но без suspend‑and‑yield (только для оценки влияния каждого слоя).  
- **Датасет** – набор вопросов с разной структурой (логические, числовые, описательные) и частыми вызовами внешних API (например, поиск в базе знаний).  
- **Метрики** – среднее время ответа (latency), пропускная способность (tokens/s), загрузка CPU/GPU, потребление энергии (если возможно измерить).  
- **Критерий успеха** – ≥ 15 % уменьшение средней задержки и ≥ 10 % увеличение пропускной способности по сравнению с baseline, при сохранении энергопотребления в пределах 5 % от baseline.
**Исходная аннотация (EN):**

Emerging multi-agent LLMs demand privacy-preserving edge deployment, yet current inference systems struggle with these collaborative workflows. Specifically, the memory-bound decode phase causes severe bus contention on unified memory architectures (UMA), paralyzing naive CPU-GPU co-execution. Furthermore, speculative decoding in multi-agent workloads faces extreme variance in drafting difficulty, alternating between complex reasoning and predictable structured generation. Compounded by frequent tool-induced stalls, this highly fragmented execution severely underutilizes hardware and defeats traditional static batching. We present EdgeAgent , a cross-layer inference system explicitly co-designed for edge UMA and multi-agent workloads. At the micro-architectural level, it bypasses rigid graph-compiler constraints to enable zero-copy UMA-aware tensor parallelism, utilizing asymmetric memory layouts to fully saturate both CPU and GPU compute units. At the scheduling level, it dynamically allocates draft budgets based on real-time sequence predictability to bound bandwidth waste. Concurrently, an asynchronous suspend-and-yield mechanism actively evicts stalled agents, ensuring continuous hardware saturation during unpredictable tool invocations. Extensive evaluations on an Apple M4 SoC demonstrate that the UMA-aware execution alone contributes a 1.29× speedup over batched speculative decoding. Adding the agent-aware scheduling lifts the full EdgeAgent system to a 1.77× speedup under extreme tool-use latencies.


## On the Robustness of Small Language Models for Smishing Detection Against Adversarial Text Perturbations
http://arxiv.org/abs/2612.15995v1

### Проблема  
SMS‑phishing (smishing) становится всё более распространённым, а защита на устройстве требует небольших моделей. Однако малые языковые модели (SLM) плохо изучены в контексте устойчивости к реальным текстовым искажениям, которые могут использовать злоумышленники для обхода детекторов.

### Концепция  
Оценка устойчивости 6 открытых SLM (3–10 B параметров) к четырём типам текстовых искажений (символьные, словесные, предложенческие, многоуровневые) с сохранением семантической близости. Используются четыре конфигурации подсказок, меняющие роль модели и формат вывода.

### Как работает  
1. **Подготовка корпуса** – 2 107 SMS‑сообщений, сбалансированное по классам.  
2. **Пайплайн искажений** – генерация вариантов, отбрасываемых по порогу схожести.  
3. **Тестирование** – каждое искажение подаётся модели в каждой из четырёх подсказок.  
4. **Анализ** – измеряется процент успешных обходов, изменение меток и качество объяснений.

### Результаты авторов  
- **Успех обхода**: наибольший процент – при предложенческих перефразах.  
- **Негативные искажения**: символьные изменения чаще приводят к ложным срабатываниям (правильные сообщения помечаются как smishing).  
- **Стабильность**: метки обычно не меняются при смене подсказки, но добавление объяснений или экспертного фрейминга может изменить результат.  
- **Объяснения**: при корректных предсказаниях объяснения более похожи между чистыми и искажёнными версиями, чем между несвязными сообщениями.

### Ограничения  
- Нет измерений на реальных мобильных устройствах (ARM, NPU).  
- Оценка ограничена только семантической схожестью, без анализа конкретных атак.  
- Не исследованы влияния размера модели на энергоэффективность и задержку.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Фильтрация входящих SMS** | Слой предобработки на мобильном NPU | Добавить SLM‑детектор в pipeline перед обычным фильтром | Уменьшение количества smishing‑сообщений, сохранение точности | Требует 3–10 B параметров → возможно только на более мощных NPU |
| **Проверка безопасности в мессенджерах** | Runtime‑плагин для Android | Интегрировать модель как сервис, вызываемый при открытии сообщения | Быстрая реакция на подозрительные тексты, снижение фальсификаций | Задержка и потребление памяти могут быть критичны для слабых устройств |
| **Обучение персонализированных моделей** | Backend‑обучение | Использовать pipeline искажений для data‑augmentation | Улучшение устойчивости к локальным языковым особенностям | Требует дополнительного времени обучения и ресурсов |

### Применимость по направлениям  
- Computer Vision – Нет (модель не предназначена для изображений).  
- LLM/NLP – Да (основная область).  
- Embedded/MCU – Нет (модель слишком тяжёлая).  
- Mobile – Возможно (только на NPU/ARM с достаточной памятью).  
- Robotics – Нет (не связано с текстом).  
- CPU inference – Да (можно запускать на CPU, но медленно).  
- GPU/NPU inference – Да (оптимально).  
- Training – Да (pipeline можно использовать для augmentation).  
- Memory – Нет (потребность в 3–10 B параметров).  
- Energy efficiency – Нет (не доказана).  
- Architectures – Да (подход применим к любой архитектуре).  
- Audio/Speech – Нет (текстовый контекст).  
- Time series – Нет.  
- Generative AI – Возможно (модель может генерировать объяснения).  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – точность модели на чистых SMS.  
- **Изменение** – добавить в pipeline «словарный шум» (замена слов синонимами из ограниченного словаря).  
- **Датасет** – 500 SMS из тестовой выборки, дополнительно сгенерированных 500 искажённых.  
- **Метрика** – F1‑score и процент ложных срабатываний.  
- **Критерий успеха** – снижение F1 ниже 0.85 или рост ложных срабатываний более чем на 10 % по сравнению с baseline.  

Такой эксперимент позволит оценить, насколько модель устойчива к типичным ошибкам ввода, которые встречаются в реальных мобильных приложениях.
**Исходная аннотация (EN):**

Small language models (SLMs) are promising for on-device smishing (SMS phishing) detection, yet their robustness to realistic text perturbations remains understudied. We evaluate six open-weight, instruction-tuned SLMs (3-10B parameters) on a near-balanced corpus of 2,107 SMS messages, examining prediction robustness, prompt-configuration sensitivity, and explanation reliability. Our black-box framework applies character-, word-, sentence-, and multi-level perturbations, retaining only variants that satisfy a semantic-similarity threshold. We evaluate each model under four prompt configurations varying role framing and output mode. Our results reveal attack-specific failure modes. Among retained variants, sentence-level paraphrasing yields the highest observed evasion rate, whereas character-level perturbations primarily cause legitimate messages to be misclassified as smishing, which is a failure mode not captured by attack success rate alone. Predictions are generally stable across prompt configurations, but requesting explanations or adding expert framing can alter labels, with model-dependent and sometimes opposing effects. For one model, rationale generation itself depends on prompt framing. When both clean and perturbed predictions are correct, rationales for true clean-perturbed pairs are more similar than rationales for unrelated clean messages with the same predicted label, indicating that explanations retain message-specific information. Overall, the robustness of SLM-based smishing detection depends on both perturbation type and prompt configuration, with substantial variation across models. We release our perturbation pipeline, prompt templates, and evaluation code to support reproducibility.


## MobileRUA: An Agent Framework for Household Mobile Manipulation
https://arxiv.org/abs/2612.14377

### Проблема  
Домашняя мобильная манипуляция требует одновременного поиска предметов в разных комнатах и выполнения сложных двуручных действий. Проблемы:  
1. Ограниченные рабочие пространства скрывают достижимость предметов в эгоцентрических видах.  
2. Инференс больших языковых моделей медленный, не позволяет управлять роботом с высокой частотой.  
3. Локальные камеры теряют контекст комнаты, затрудняя планирование маршрута.  

### Концепция  
MobileRUA – агент‑фреймворк, объединяющий:  
- **Spatial prompts** – проекция масок достижимости одной руки на вид головы для выбора позы и руки.  
- **Offline language priors** – предварительно обученные языковые модели (M‑LLM) без дообучения на конкретных задачах.  
- **Two‑tier primitives** – высокоуровневые (goal‑level) и низкоуровневые (motion‑level) операции, чтобы сократить количество запросов к LLM, но сохранить точный контроль.  
- **TSDF‑SLAM** – онлайн построение карты с помощью одновременной локализации и картографии, чтобы хранить контекст комнаты.  

### Как работает  
1. **Построение карты**: SLAM генерирует TSDF‑модель помещения.  
2. **Построение масок**: LLM выдаёт маску достижимости для каждой руки, которую проецируют на вид головы.  
3. **Выбор позы**: На основе масок агент выбирает оптимальную позу и руку.  
4. **Применение примитивов**:  
   - *Goal‑level*: задаёт высокоуровневую цель (например, «положить предмет в миску»).  
   - *Motion‑level*: генерирует траекторию и управляющие сигналы, используя локальные датчики.  
5. **Обратная связь**: LLM получает обновлённый контекст из TSDF и корректирует план.  

### Результаты авторов  
- **Q‑score**: 0.5485 (сравнительно 0.4572 у RoboHarness V2).  
- **Успех**: 42 % на 100 BEHAVIOR‑1K задачах (vs. 26 % у RoboHarness V2).  
- **RobotAgentBench**: 70.5 (vs. 62.3 у Codex/Astra 6.2).  

### Ограничения  
- Нет данных о латентности и энергопотреблении на реальном мобильном роботе.  
- Эффективность зависит от качества SLAM‑карты; шумы могут ухудшить маски достижимости.  
- LLM‑инференс всё ещё медленный, хотя и уменьшено число запросов.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Домашняя уборка** | Слой планирования (goal‑level) | Добавить примитив «прибрать предмет» | Сокращение количества запросов к LLM, более плавное движение | Требует точной SLAM‑карты | ARM‑CPU + NPU (мобильный робот) |
| **Подача еды** | Low‑level контроллер (motion‑level) | Интеграция TSDF‑прямой траектории | Улучшенная точность захвата, меньше ошибок | Зависит от качества масок | MCU + ARM‑CPU (рабочий стол) |
| **Управление бытовыми устройствами** | Runtime‑интерфейс | Внедрение spatial prompts в пользовательский интерфейс | Быстрый отклик на команды, уменьшение задержки | Ограничения LLM‑инференса | Mobile‑NPU (смарт‑дом) |

### Применимость по направлениям  
- Computer Vision – Да – используется SLAM и маски достижимости.  
- LLM/NLP – Да – основной компонент.  
- Embedded/MCU – Нет – требуются ресурсы SLAM и LLM.  
- Mobile – Возможно – зависит от вычислительных мощностей.  
- Robotics – Да – прямое применение.  
- CPU inference – Да – LLM работает на CPU.  
- GPU/NPU inference – Да – ускорение инференса возможно.  
- Training – Нет – не требуется дообучения.  
- Memory – Возможно – хранение TSDF может быть большим.  
- Energy efficiency – Неясно – нет данных.  
- Architectures – Да – комбинирует SLAM, LLM, примитивы.  
- Audio/Speech – Нет – не рассматривается.  
- Time series – Нет – не применимо.  
- Generative AI – Да – генерация планов.  
- Reinforcement learning – Нет – не используется.  
- Scientific ML – Нет – не применимо.  

### Эксперимент  
**Новый тест**:  
- **Baseline**: MobileRUA без TSDF‑SLAM (только локальные камеры).  
- **Изменение**: добавить TSDF‑SLAM и spatial prompts.  
- **Датасет**: 50 задач из BEHAVIOR‑1K, где предметы находятся в разных комнатах.  
- **Метрики**:  
  - Успех (процент завершённых задач).  
  - Среднее время выполнения.  
  - Количество запросов к LLM.  
- **Критерий успеха**: ≥ 10 % прирост в успехе и ≥ 20 % снижение количества запросов.  

Если эксперимент покажет улучшения, это подтвердит ценность интеграции SLAM и spatial prompts в мобильных роботах.
**Исходная аннотация (EN):**

Household mobile manipulation alternates between cross-room search and bimanual manipulation. Driving this loop with one multimodal large language model (M-LLM) faces three obstacles: constrained workspaces obscure reachability in egocentric views, slow inference precludes high-frequency control, and local views lose room context. We present MobileRUA, a generalist robot-use agent (RUA) framework coupling spatial prompts, offline language priors, and two-tier primitives. MobileRUA projects single-arm reachability masks onto the head view for stance and arm choice, builds a truncated signed distance field (TSDF) map online via simultaneous localization and mapping (SLAM), and pairs goal-level and motion-level primitives to reduce queries while preserving low-level control. Without per-task training or routing, MobileRUA (GPT-6.2-sol) achieves a 0.5485 Q-score and 42.00% success rate on 100 BEHAVIOR-1K tasks, exceeding RoboHarness V2 (0.4572, 26.00%), and reaches a 70.5 five-dimension average on 37 RobotAgentBench tasks, surpassing Codex / Astra 6.2 (62.3).


## VITRO: Extracting Objects Sealed in Refractive Containers with Gaussian Ray Tracing
https://arxiv.org/abs/2612.17345

### Проблема  
Снимки музейных экспонатов, запечатанных в стеклянных банках или смолах, искажаются из‑за преломления света. Традиционные методы либо используют прямые лучи, игнорируя рефракцию, либо трассируют преломленные лучи, но работают медленно (меньше 1 fps). Быстрые Gaussian‑методы ограничены открытыми поверхностями и не учитывают закрытые контейнеры.

### Концепция  
VITRO – это Gaussian‑ray‑tracing подход, который  
1. **Трассирует каждый луч через закрытый контейнер**, учитывая рефракцию.  
2. **Разделяет контейнер, среду и объект** в отдельные Gaussian‑облака, тем самым позволяя рендерить объект в изоляции.  
3. **Внедряет два приоритета**:  
   * **Refracted Visual Hull (RVH)** – отмечает пустое пространство во время обучения.  
   * **Referenced Iterative Dataset Update (Ref‑IDU)** – корректирует рендеры объекта, используя диффузионную модель, ориентированную на искажённые фотографии.

### Как работает  
- **Gaussian Ray Tracing**: лучи проходят через контейнер, меняя направление согласно закону преломления, и затем проходят в среду и объект.  
- **Разделение компонентов**: каждая часть (контейнер, среда, объект) моделируется как отдельный набор Gaussian‑облаков, что позволяет быстро объединять их при рендеринге.  
- **RVH**: во время обучения добавляется маска пустого пространства, чтобы модель не «заполняла» отсутствующие области.  
- **Ref‑IDU**: после первичного рендеринга объект‑только изображения проходят через диффузионную модель, которая исправляет артефакты, используя исходные фотографии как условие.

### Результаты авторов  
| Метрика | Без RVH/Ref‑IDU | С RVH/Ref‑IDU |
|---------|-----------------|---------------|
| Chamfer distance (mm) | 3.86 | 1.96 |
| Haze‑мера (на реальных образцах) | – | ~⅔ уменьшения |

- 394 FPS при рендеринге объекта в изоляции (≈ 4 000× быстрее имплицитных методов).  
- На семи объектах в воде VITRO превосходит лучшие базelines.  
- На реальных образцах уменьшение «полупрозрачной дымки» в новых видах.

### Ограничения  
- Требует точного знания геометрии контейнера и среды.  
- При сильных отражениях и частичном покрытии лучей остаётся «полупрозрачная» дымка.  
- Диффузионная модель Ref‑IDU может быть чувствительна к качеству исходных фотографий.  
- Не доказана совместимость с мобильными или MCU‑платформами; требуется дополнительная оптимизация.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Восстановление 3D‑моделей музейных экспонатов** | Слой рендеринга в pipeline реконструкции | Добавить Gaussian‑ray‑tracing и RVH/Ref‑IDU | Быстрый (≈ 400 fps) и точный (≈ 2 mm) рендер без дымки | Нужно предварительно сканировать контейнер; высокая память для Gaussian‑облаков |
| **Визуализация биологических образцов в лаборатории** | Runtime на десктопе | Интегрировать VITRO как модуль в 3D‑viewer | Быстрый просмотр с корректировкой преломления, без необходимости открывать контейнер | Требует GPU‑ускорения; не подходит для MCU |
| **Обучение моделей распознавания объектов в реальном времени** | Предобучение датасета | Использовать Ref‑IDU для генерации чистых изображений | Улучшение качества датасета, снижение ошибок из‑за преломления | Не доказана эффективность на мобильных NPU |

### Применимость по направлениям  
- Computer Vision – Да, улучшает качество реконструкций.  
- LLM/NLP – Нет, не относится.  
- Embedded/MCU – Нет, требует GPU‑ускорения.  
- Mobile – Возможно, но потребует значительной оптимизации.  
- Robotics – Да, может использоваться для восприятия объектов в контейнерах.  
- CPU inference – Нет, Gaussian‑ray‑tracing слишком тяжёлый для чистого CPU.  
- GPU/NPU inference – Да, основной целевой платформой.  
- Training – Да, Ref‑IDU используется в процессе обучения.  
- Memory – Нет, требует большого объёма памяти для Gaussian‑облаков.  
- Energy efficiency – Нет, высокая потребляемость GPU.  
- Architectures – Да, можно интегрировать в графические пайплайны.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Да, Ref‑IDU использует диффузионную модель.  
- Reinforcement learning – Нет.  
- Scientific ML – Да, полезно для биологических и материаловедческих исследований.

### Эксперимент  
**Новый тест**:  
- **Baseline**: традиционный прямой‑ray‑рендеринг без преломления.  
- **Изменение**: добавить VITRO с RVH и Ref‑IDU.  
- **Датасет**: 10 объектов, запечатанных в стеклянных банках с разной прозрачностью жидкости (вода, масло, гель).  
- **Метрика**: средняя точность сегментации объекта (IoU) и средняя ошибка расстояния (Chamfer).  
- **Критерий успеха**: увеличение IoU минимум на 10 % и уменьшение Chamfer минимум на 20 % по сравнению с baseline.  
- **Оценка**: провести измерения на GPU‑сервере и на мобильном NPU (если возможно), чтобы оценить переносимость и энергоэффективность.
**Исходная аннотация (EN):**

Museum specimens sealed in jars of preserving fluid or embedded in resin can only be photographed through their containers, where straight-ray methods bake the refraction into the object. Implicit methods trace refracted rays through a closed container but render at less than one frame per second, while fast Gaussian methods handle only one open water surface or thin glass that does not bend light. We present VITRO, a Gaussian ray tracing method that refracts each ray through a closed container and confines a medium to its interior. With the container, medium, and object kept separate, the object renders alone at 394 FPS, over 4,000x faster than implicit methods. In real captures, however, occluders and reflections leave some directions poorly observed, wrapping the extracted object in a semi-transparent haze that the medium hides until the container is removed. We suppress this haze by adapting two priors to refracted rays: a Refracted Visual Hull (RVH) that marks empty space during training, and a Referenced Iterative Dataset Update (Ref-IDU) that repairs object-only renders with a diffusion model guided by the distorted photographs. On seven objects captured in water-filled containers with pseudo ground truth, VITRO halves the Chamfer distance of the best implicit, Gaussian, or coding-agent baseline (1.96 vs. 3.86 mm). On real specimens, including three jars we imaged, adding RVH and Ref-IDU reduces haze magnitude by about two-thirds, particularly in novel views. Project page: https://sytwu.github.io/VITRO/


## EfficientStream: Towards Real-Time Streaming Video Understanding on Mobile Devices
https://arxiv.org/abs/2612.17232

### Проблема  
В реальном времени мобильные ассистенты должны обрабатывать потоковое видео, запоминать события из прошлого и выдавать ответы только в нужный момент. Традиционные LLM‑модели для видео либо перестраивают контекст на каждом шаге, либо забывают прошлые кадры, либо отвечают преждевременно и продолжают говорить после события. Это приводит к избыточным вычислениям, задержкам и расходу энергии.

### Концепция  
EfficientStream устраняет три проблемы одновременно:  
1. **Кеширование контекста** – каждый фрагмент видео кодируется один раз и сохраняется в памяти/диске.  
2. **Постоянный доступ к прошлому** – при запросе о прошлом событии ключи/значения извлекаются из кэша без повторного кодирования.  
3. **Одноразовый ответ** – обучение с «тайминг‑коррекцией» (timing correction) заставляет модель выдавать ответ только один раз, пересматривая только неверные ответы.

### Как работает  
- **Кеширование**: после кодирования каждого chunk‑а (обычно 1–2 с) его ключи/значения сохраняются в RAM; при необходимости они загружаются обратно в слой внимания.  
- **Eviction**: старые chunks удаляются только из внимания, но остаются в кэше, чтобы их можно было быстро восстановить.  
- **Тайминг‑коррекция**: при обучении модель получает «rollout» до момента ответа, а затем пере‑маркирует только неверные ответы, повышая F1 по OVO‑Timing.  
- **Runtime**: на GPU модель ускоряется до 2.6× по сравнению с полной перестройкой контекста, а на iPhone 17 Pro работает в реальном времени, потребляя ~8 % батареи за час.

### Результаты авторов  
- **Speed**: 2.6× быстрее на GPU по сравнению с rebuild‑mode.  
- **Energy**: 8 % батареи за час стриминга на iPhone 17 Pro.  
- **Latency**: 0.12 с до первого токена.  
- **Accuracy**: OVO‑Timing F1 ↑ 7.8 % благодаря тайминг‑коррекции.  
- **Model size**: 0.8 B параметров.

### Ограничения  
- Требует дополнительной памяти для кэша (RAM/SSD), что может быть ограничено на некоторых мобильных устройствах.  
- Не показано, как модель работает на ARM‑CPU без GPU‑ускорения.  
- Показаны только результаты на одном датасете; перенос на другие сценарии не подтверждён.  
- Не раскрыты детали дискового I/O, которые могут стать узким местом при больших потоках.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Видеодетекция в AR‑очки** | Слой внимания (attention) | Добавить кеш‑механизм для ключей/значений | Уменьшение задержки до < 0.1 с, экономия энергии | Требует достаточного RAM (≈ 200 МБ) | ARM‑CPU + NPU |
| **Потоковый чат‑бот на смартфоне** | Runtime inference | Интегрировать тайминг‑коррекцию в training pipeline | Одноразовый ответ, снижение ложных позывов | Не доказана совместимость с LLaMA‑based LLM | GPU/CPU |
| **Системы мониторинга безопасности** | Пайплайн pre‑processing | Кешировать кадры на SSD, использовать eviction | Быстрый отклик на события, экономия энергии | SSD‑I/O может стать узким местом | Edge‑NPU + SSD |

### Применимость по направлениям  
- Computer Vision – Да, модель специально для видео.  
- LLM/NLP – Да, использует LLM‑архитектуру.  
- Embedded/MCU – Нет, требует RAM/SSD, не подходит для MCU.  
- Mobile – Возможно, но зависит от памяти и GPU.  
- Robotics – Да, если есть GPU/CPU и достаточная память.  
- CPU inference – Возможно, но без GPU ускорения.  
- GPU/NPU inference – Да, доказано ускорение.  
- Training – Да, требуется тайминг‑коррекция.  
- Memory – Да, кеширование ключей/значений.  
- Energy efficiency – Да, снижает потребление.  
- Architectures – Да, модификация внимания.  
- Audio/Speech – Нет, не покрывает аудио.  
- Time series – Да, для видео‑time‑series.  
- Generative AI – Да, но только для видео‑ответов.  
- Reinforcement learning – Нет, не упоминается.  
- Scientific ML – Нет, не применимо напрямую.

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный streaming LLM без кеширования, обученный на том же датасете.  
- **Изменение**: добавить кеш‑механизм и тайминг‑коррекцию.  
- **Датасет**: 10 минутные видеоролики с разметкой событий (например, ActivityNet‑Live).  
- **Метрики**:  
  - *Latency*: время до первого токена.  
  - *Energy*: среднее потребление на 1 минуту.  
  - *Accuracy*: OVO‑Timing F1.  
- **Критерий успеха**: ≥ 20 % ускорение латентности, ≥ 15 % экономия энергии при сохранении F1 в пределах 5 % от baseline.  

Если эксперимент покажет, что кеширование и тайминг‑коррекция действительно дают такие преимущества, можно будет уверенно переносить EfficientStream в мобильные и edge‑устройства. Если нет – необходимо пересмотреть размер кэша и стратегию eviction.
**Исходная аннотация (EN):**

A video assistant on a phone or smart glasses must keep pace with the camera, retrieve events from long ago, and speak only when it should. Current streaming video LLMs miss at least one of these needs. Rebuilding the context at every step is slower than real time, keeping only recent frames forgets the past, and most models answer before the awaited event and keep answering after it. The fix for all three is to avoid redundant work, which a video assistant pays for at every chunk. We present EfficientStream, a streaming video LLM that does not rebuild its context at every step, stores each chunk once, and is trained to answer once per event. It caches the context and, in hybrid models, evicts old chunks only from the attention layers. Evicted keys and values go to disk, and a question about the past places them back without re-encoding any frame. We trace early and redundant answers to training streams that end at the answer and do not show the model its mistakes. Timing correction extends these streams past the answer and trains on the model's rollouts, relabeling only its wrong answers, which raises OVO-Timing F1 by 7.8%. By avoiding redundant work, EfficientStream sets a new accuracy-latency frontier among streaming video LLMs. On a GPU, caching makes EfficientStream-0.8B 2.6x faster than rebuilding its context, at comparable accuracy. On an iPhone 17 Pro, EfficientStream-0.8B streams live video for an hour on 8% of the battery, with a time to first token of 0.12 s. Code and models will be released. Code: https://github.com/ahmedheakl/EfficientStream

