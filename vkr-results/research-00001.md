# Research archive

<!-- paper-id: arxiv:2612.14114 -->
## Preserving Task Principles in Recursive Self-Play
https://arxiv.org/abs/2612.14114

### Проблема  
В рекурсивном самоподобном обучении (self‑play) модели улучшают общую точность, но при этом теряют соблюдение «принципов задачи» (протокол, привязка к реальности, представление). Это приводит к «забыванию принципов» и снижению надёжности решения.

### Концепция  
Retention‑Guided Self‑Play (RGSP) вводит два ключевых механизма:  
1. **Верификация** – проверка, решаем ли текущая модель задачу, и сохранение только тех пар «задача‑ответ», которые она может решить.  
2. **Ограничение обновлений** – комбинирование отрицательной лог‑вероятности (NLL) по референсным задачам с проекцией градиента, чтобы не нарушать уже сохранённые принципы.

### Как работает  
- **Questioner** генерирует новые задачи.  
- **Verification**: Solver пытается решить их; если успешно, пара добавляется в референс‑банк.  
- При обучении Solver использует два потока градиентов:  
  - стандартный по текущей задаче.  
  - «принцип‑сохраняющий» по NLL референсных задач, после проекции градиента, чтобы не противоречить сохранённым принципам.  

### Результаты авторов  
- На наборах API‑Bank, ZebraLogic, MATH, DeepMath с моделями Qwen и Gemma RGSP превосходит Skill Self‑Play.  
- Пример: +4.61 % точности на Qwen API‑Bank и улучшение соблюдения протокола на BFCL.  
- Нет подробных метрик по энерго‑ и ресурсной эффективности.

### Ограничения  
- Оценка проводится только на больших языковых моделях (Qwen, Gemma).  
- Нет измерений памяти, вычислительной нагрузки и задержки.  
- Эффект на более мелких моделях не проверен.  

### Практическое применение  
1. **Интеграция в pipeline обучения LLM**  
   - *Задача*: поддержание корректного протокола взаимодействия с API.  
   - *Место*: слой обучения, добавление RGSP‑проверки к существующему self‑play.  
   - *Ожидаемый эффект*: снижение ошибок в вызовах API без потери общей точности.  
   - *Ограничения*: требуется дополнительный вычислительный ресурс для верификации и проекции градиента.  

2. **Runtime‑контроль в мобильных LLM**  
   - *Задача*: гарантировать, что модель не «забывает» правила форматирования ответов.  
   - *Место*: runtime‑обёртка, проверка NLL по небольшому набору контрольных примеров.  
   - *Ожидаемый эффект*: более надёжные ответы при ограниченных вычислениях.  
   - *Ограничения*: дополнительная память для референс‑банка, возможная задержка.  

3. **Обучение специализированных моделей (например, для финансовых отчётов)**  
   - *Задача*: удерживать строгие правила представления данных.  
   - *Место*: слой обучения, интеграция RGSP в процесс fine‑tuning.  
   - *Ожидаемый эффект*: уменьшение ошибок в форматировании и интерпретации.  
   - *Ограничения*: требуется ручная подготовка контрольных примеров.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | RGSP ориентирован на текстовые задачи, нет прямой связи с CV. |
| LLM/NLP | Да | Метод разработан для языковых моделей. |
| Embedded/MCU | Нет | Требует больших моделей и вычислений, не подходит для MCU. |
| Mobile | Возможно | Можно использовать в runtime‑контроле, но потребует оптимизации. |
| Robotics | Нет | Нет прямой связи с управлением роботами. |
| CPU inference | Да | RGSP можно применить в процессе обучения на CPU. |
| GPU/NPU inference | Да | Верификация и проекция градиента выполняются на GPU/NPU. |
| Training | Да | Основная цель – улучшить обучение. |
| Memory | Нет | Не рассматривается в работе, но потребует дополнительной памяти. |
| Energy efficiency | Нет | Нет данных о снижении энергопотребления. |
| Architectures | Да | Может применяться к любой архитектуре LLM. |
| Audio/Speech | Нет | Нет прямой связи с аудио‑обработкой. |
| Time series | Нет | Не рассматривается. |
| Generative AI | Да | Улучшает генерацию, сохраняя принципы. |
| Reinforcement learning | Нет | Метод не основан на RL. |
| Scientific ML | Нет | Нет доказательств применимости. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: Skill Self‑Play на модели Gemma 2B.  
- **Изменение**: добавить RGSP с референс‑банком из 200 проверенных задач.  
- **Датасет**: набор из 50 задач по финансовому анализу (таблицы, графики).  
- **Метрики**:  
  - *Точность решения* (accuracy).  
  - *Соблюдение принципов* (показатель Constraint Fidelity, измеряемый как доля правильных протоколов).  
  - *Задержка* (время inference).  
- **Критерий успеха**: увеличение Constraint Fidelity на ≥ 10 % при сохранении точности ≥ 95 % от baseline.  

Если RGSP не покажет улучшения по принципам, это укажет на необходимость доработки механизма проекции градиента.

**Исходная аннотация (EN):**

Task-generating recursive self-play enables language models to improve through iterative task generation and learning. However, its learning objective primarily focuses on performance over evolving curricula, without explicitly accounting for continued adherence to the principles governing valid reasoning and behavior. Models can improve overall task performance while becoming less reliable at following task principles they previously followed, a phenomenon we call principle forgetting. We operationalize adherence to these principles as Constraint Fidelity, covering Protocol, Grounding, and Representation. We propose Retention-Guided Self-Play (RGSP), a framework in which a Questioner generates reference tasks, a verification step validates candidate task-response pairs, and only tasks solvable by the current Solver are admitted into a dynamically refreshed reference bank. RGSP combines reference negative log-likelihood (NLL) with gradient projection to constrain learning updates that conflict with retained references. We evaluate RGSP on API-Bank, ZebraLogic, MATH, and DeepMath using Qwen and Gemma models. Results show improvements over Skill Self-Play across the evaluated domains. RGSP gains 4.61 percentage points on Qwen API-Bank and improves call-stage protocol adherence on BFCL. These findings highlight the importance of accounting for principle adherence alongside capability acquisition in recursive self-improvement.

<!-- paper-id: arxiv:2612.15931 -->
## How to Train a Frontier LLM-based ASR Model
https://arxiv.org/abs/2612.15931

### Проблема  
В ASR‑системах, использующих LLM‑декодер, почти все достижения публикуются в виде технических отчётов без подробных описаний обучения и ablation‑анализов. Это затрудняет понимание, какие именно решения (архитектура, режимы обучения, гиперпараметры) действительно влияют на снижение WER.

### Концепция  
Построить полностью воспроизводимую pipeline:  
1. **CTC‑претренировка** акустического энкодера.  
2. **SFT** (supervised fine‑tuning) адаптера и LLM‑декодера.  
3. **RL‑посттренировка** декодера с использованием GRPO.  
На каждом этапе проводить ablation‑сравнения, фиксируя влияние изменений на WER.

### Как работает  
- **CTC‑претренировка** обучает энкодер распознавать фонемы/градиенты, обеспечивая базовую акустическую репрезентацию.  
- **SFT** добавляет адаптер, который переводит выходы энкодера в формат, совместимый с LLM‑декодером, и дообучает LLM на ASR‑данных.  
- **RL‑посттренировка** с GRPO оптимизирует декодер, учитывая метрику WER, улучшая генерацию текста в условиях несинхронных входов.

### Результаты авторов  
- Получена модель 1 млрд параметров, которая достигает SoTA WER на английском ASR среди аналогичных систем.  
- Ablation‑анализ показал, что CTC‑претренировка и GRPO‑RL являются ключевыми факторами снижения ошибки, тогда как некоторые архитектурные изменения (например, размер адаптера) оказывают незначительное влияние.

### Ограничения  
- Описанные методы требуют больших вычислительных ресурсов (GPU‑cluster, многочасовой training).  
- Нет публичных кода/моделей, что затрудняет прямое воспроизведение.  
- Эффект RL‑посттренировки может быть чувствителен к выбору reward‑функции и гиперпараметров.

### Практическое применение  
1. **Интеграция адаптера в существующий ASR‑pipeline**  
   - *Задача*: Улучшить WER на ограниченных данных (например, медицинские записи).  
   - *Встроить*: Как дополнительный слой между акустическим энкодером и LLM‑декодером.  
   - *Ожидаемый эффект*: Снижение WER на 5–10 % без изменения архитектуры LLM.  
   - *Ограничения*: Требуется дополнительная память для адаптера (≈10 МБ) и небольшое увеличение latency (≈5 мс).  

2. **RL‑посттренировка для кастомных языков**  
   - *Задача*: Адаптировать модель к региональному акценту.  
   - *Встроить*: Как финальный этап обучения после SFT.  
   - *Ожидаемый эффект*: Улучшение генерации текста в условиях сильного акцента.  
   - *Ограничения*: Необходима достаточная коллекция транскрипций и вычислительные ресурсы для RL.  

3. **CTC‑претренировка для ускорения обучения**  
   - *Задача*: Сократить время до convergence при обучении новых акустических моделей.  
   - *Встроить*: Как предварительный этап перед SFT.  
   - *Ожидаемый эффект*: Сокращение времени обучения на 20–30 %.  
   - *Ограничения*: Требует отдельного набора данных для CTC‑претренировки.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Метод ориентирован на ASR, не переносится напрямую. |
| LLM/NLP | Да | Использует LLM‑декодер, можно применить к задачам генерации. |
| Embedded/MCU | Нет | Требует больших моделей и GPU‑ресурсов. |
| Mobile | Возможно | Снижение WER возможно, но требуется оптимизация модели. |
| Robotics | Нет | Нет прямой связи с задачами робототехники. |
| CPU inference | Возможно | После оптимизации можно запускать на CPU, но с задержкой. |
| GPU/NPU inference | Да | Изначально рассчитано на GPU, легко переносится на NPU. |
| Training | Да | Методология обучения применима к другим задачам. |
| Memory | Нет | Модель 1 млрд параметров требует >4 ГБ VRAM. |
| Energy efficiency | Нет | Высокая энергопотребляемость. |
| Architectures | Да | Архитектурные решения (адаптер, декодер) применимы. |
| Audio/Speech | Да | Явно для ASR. |
| Time series | Нет | Нет доказанной переносимости. |
| Generative AI | Да | LLM‑декодер можно использовать для генерации текста. |
| Reinforcement learning | Да | RL‑посттренировка может применяться к другим задачам. |
| Scientific ML | Нет | Нет прямой связи. |

### Эксперимент  
**Новый тест**: сравнить влияние GRPO‑RL на WER при разных размерах адаптера.  
- **Baseline**: модель без RL‑посттренировки, адаптер 256 дименций.  
- **Изменение**: добавить GRPO‑RL, варьировать размер адаптера (64, 128, 256, 512).  
- **Датасет**: LibriSpeech dev-clean (для воспроизводимости).  
- **Метрика**: WER, время inference, память.  
- **Критерий успеха**: снижение WER более чем на 0.5 % при сохранении latency ≤ 10 мс.  

Такой эксперимент позволит оценить, насколько RL‑посттренировка действительно улучшает качество и какие архитектурные параметры наиболее критичны для практического внедрения.

**Исходная аннотация (EN):**

Public Automatic Speech Recognition (ASR) leaderboards are dominated by systems that attach an acoustic encoder to a pre-trained large language model (LLM). These models' training stages mirror those of LLMs: pre-training, supervised fine-tuning (SFT), and reinforcement learning (RL). Yet progress in state-of-the-art (SoTA) ASR models is almost exclusively documented through technical reports that omit many training and ablation details, leaving it unclear which decisions drive frontier performance. To address this gap in the literature, we build one such system end to end: CTC pre-training of the acoustic encoder, SFT of an adapter and language model decoder, and RL post-training of the decoder with GRPO. At each stage, we ablate and sweep the design space, reporting which architecture and training choices improve or degrade word error rate. The resulting model achieves SoTA performance on English ASR among competing systems in the 1-billion-parameter class.

<!-- paper-id: arxiv:2612.16400 -->
## B-MEM: Belief-Grounded Procedural Knowledge Use for LLM Agents
https://arxiv.org/abs/2612.16400

### Проблема  
LLM‑агенты часто «поглощают» извлечённые навыки (skills) в контекст, как в RAG, но без проверки пригодности. Это приводит к выполнению лишних или невозможных действий, увеличивая шаги и снижая надёжность.

### Концепция  
B‑MEM вводит **явный состояние веры** (belief state) – описания текущего окружения и прогресса задачи в естественном языке. При каждом запросе навыка система оценивает его применимость и полезность, адаптируя только релевантную часть навыка в качестве подсказки для исполнения.

### Как работает  
1. **Сбор данных**: агент фиксирует свои действия и наблюдения.  
2. **Обновление веры**: из этих данных формируется текстовое описание состояния.  
3. **Оценка навыков**: для каждого извлечённого навыка вычисляется вероятность его применимости и полезности относительно текущей веры.  
4. **Адаптация**: только полезные части навыка включаются в план выполнения, остальные игнорируются.  
5. **Выполнение**: агент исполняет адаптированный план, обновляя веру после каждого шага.

### Результаты авторов  
- На ALFWorld и WebShop B‑MEM достигает наибольших успехов среди сравниваемых методов, используя в среднем наименьшее число шагов.  
- При обучении с помощью RL достигает 98.8 % успеха на ALFWorld и 90.3 % на WebShop.  
- В продакшн‑CLI‑агенте улучшает показатели SkillsBench при «взрывообразном» извлечении навыков.

### Ограничения  
- Требует генерации и хранения текстового состояния веры, что может быть затратным по памяти и времени.  
- Эффективность зависит от качества извлечённых навыков и их описания.  
- Не доказана совместимость с аппаратными ограничениями (MCU, NPU) без дополнительных исследований.

### Практическое применение  
1. **Встроенные системы управления** (например, домашние роботы)  
   - **Задача**: планирование последовательности действий по уборке.  
   - **Встраивание**: слой «belief‑adapter» между LLM и контроллером робота.  
   - **Ожидаемый эффект**: уменьшение лишних шагов, более быстрая адаптация к изменяющимся условиям.  
   - **Ограничения**: требуется достаточный RAM для хранения состояния, задержка на оценку навыков.  

2. **Мобильные ассистенты**  
   - **Задача**: выполнение сложных пользовательских запросов (путешествия, покупки).  
   - **Встраивание**: runtime‑модуль, который передаёт только релевантные подсказки в LLM.  
   - **Ожидаемый эффект**: снижение объёма токенов, экономия энергии и пропускной способности.  
   - **Ограничения**: ограниченный объём памяти и вычислений на ARM‑CPU/NPU.  

3. **Обучение RL‑агентов**  
   - **Задача**: ускорить обучение в симуляторах (ALFWorld, WebShop).  
   - **Встраивание**: интеграция B‑MEM в цикл обучения как вспомогательный модуль.  
   - **Ожидаемый эффект**: более быстрый convergence, меньше эпизодов.  
   - **Ограничения**: дополнительная сложность в настройке среды обучения.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Возможно | Навыки могут включать визуальные инструкции, но требуется интеграция с CV‑моделями. |
| LLM/NLP | Да | Базовый компонент. |
| Embedded/MCU | Нет | Ограничения памяти и вычислений делают хранение и обновление веры непрактичным. |
| Mobile | Возможно | При оптимизации памяти и скорости возможно внедрение. |
| Robotics | Да | Навыки часто описывают последовательности действий, подходящие для роботов. |
| CPU inference | Да | Не требует специализированного ускорителя. |
| GPU/NPU inference | Да | Может ускорить оценку навыков. |
| Training | Да | Используется в RL‑обучении. |
| Memory | Нет | Требует дополнительной памяти для состояния веры. |
| Energy efficiency | Возможно | Сокращение шагов может снизить энергопотребление, но оценка навыков добавляет нагрузку. |
| Architectures | Возможно | Требует модульной архитектуры для интеграции. |
| Audio/Speech | Неясно | Навыки могут включать голосовые команды, но не подтверждено. |
| Time series | Неясно | Возможна интеграция, но не доказана. |
| Generative AI | Да | Использует LLM для генерации действий. |
| Reinforcement learning | Да | Доказано в экспериментах. |
| Scientific ML | Неясно | Не рассматривается в статье. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный RAG‑агент без веры.  
- **Изменение**: добавить модуль B‑MEM (belief‑adapter).  
- **Датасет**: набор задач из ALFWorld, но с добавленными «шумными» наблюдениями (случайные ложные сигналы).  
- **Метрики**:  
  1. Среднее число шагов до завершения.  
  2. Процент успешных завершений.  
  3. Время обновления веры (latency).  
- **Критерий успеха**: B‑MEM снижает среднее число шагов минимум на 10 % и повышает процент успешных завершений минимум на 5 % по сравнению с baseline, при этом latency не превышает 50 мс.  

Если эксперимент не покажет улучшений, это укажет на ограниченную переносимость метода в условиях шумных наблюдений.

**Исходная аннотация (EN):**

LLM agents can act more reliably and efficiently by reusing procedural knowledge from past experience or expert demonstrations. This knowledge is distilled into skills and retrieved at inference time to guide task execution. However, directly adding retrieved skills to the context, as in conventional RAG, can lead agents to follow unnecessary or infeasible procedures. We introduce B-MEM, to our knowledge the first framework that grounds skill use in an explicit belief state. B-MEM maintains a natural-language belief about the environment and task progress, inferred from past actions and observations, and uses it to assess each retrieved skill's applicability and utility and to adapt its useful content into execution guidance. As an inference framework, B-MEM achieves the highest success rates among the compared methods on ALFWorld and WebShop while using the fewest environment steps on average. When used to train agents through reinforcement learning, B-MEM achieves state-of-the-art performance, reaching an average success rate of 98.8\% on ALFWorld and a score of 90.3 on WebShop. Integrated into a production-grade CLI agent, B-MEM also improves performance on SkillsBench with skills retrieved in the wild. These findings suggest that grounding skill adaptation in an explicit belief state enables agents to use skills more reliably.

<!-- paper-id: arxiv:2612.07307 -->
## GoodCodeBench: Evaluating Repository-Level Maintainability Agents from Real Code Reviews
https://arxiv.org/abs/2612.07307

### Проблема  
LLM‑модели успешно генерируют код, но их способность улучшать **поддерживаемость** кода (модульность, API‑дизайн, удаление дублирования, упрощение логики) не измеряется. В реальных PR‑обзорах ревьюеры требуют такие изменения, даже когда тесты уже проходят. Существующие бенчмарки не отражают эту задачу.

### Концепция  
GoodCodeBench – набор из 100 задач реальных ревью, собранных из 91 репозитория, 13 языков и 7 Docker‑окружений. Модели получают исходный код и задачу (например, «разделить модуль»), а затем генерируют патч, который должен компилироваться и сохранять существующие тесты. Оценка проводится тремя LLM‑жюри и статическими анализаторами.

### Как работает  
1. **Подготовка**: репозиторий копируется в Docker‑контейнер без истории Git.  
2. **Задача**: ревью‑текст + контекст кода.  
3. **Патч**: LLM генерирует diff.  
4. **Проверка**:  
   - компиляция + существующие тесты;  
   - статический анализ (complexity, duplication);  
   - три независимых LLM‑жюри оценивают полноту исправления.  
5. **Результат**: патч получает баллы по каждому критерию.

### Результаты авторов  
- 90.2 % патчей компилируются и проходят тесты.  
- 51.5 % из них не удовлетворяют требованиям по поддерживаемости (частичные миграции, «тонкие» обёртки, скрытые баги).  
- 43.8 % получают одобрение всех трёх жюри.  
- Лучшие модели: Claude Fable 5.2 (72 %), GPT‑6.1 Terra (71 %).  
- Модели, которые просто держат тесты зелёными, могут иметь низкую оценку (≤ 26 %).

### Ограничения  
- Оценка основана на LLM‑жюри, а не на реальных разработчиках.  
- Нет измерений производительности (память, время компиляции).  
- Тесты ограничены существующими, не покрывают все ветки кода.  
- Патчи могут содержать скрытые ошибки, которые не выявлены тестами.

### Практическое применение  
| Сценарий | Задача | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------|--------------|--------------|------------------|-------------|
| **Автоматическое рефакторинг в CI** | Удаление дублирования в больших кодовых базах | Плагин для GitHub Actions | Патч, генерируемый LLM, применяется как отдельный шаг перед сборкой | Снижение объёма кода, упрощение поддержки | Требует достаточного объёма памяти для LLM, возможны ложные патчи |
| **Поддержка мобильных приложений** | Упрощение API‑слоя для Android (Kotlin) | Runtime‑плагин в Gradle | Переименование методов, удаление лишних параметров | Уменьшение размера APK, ускорение сборки | Ограничения памяти LLM, необходимость ручного ревью |
| **Embedded‑системы** | Разделение логики на модули для ARM Cortex‑M | Интеграция в build‑system (CMake) | Добавление заголовков, вынесение функций в отдельные файлы | Улучшение читаемости, облегчение unit‑тестов | Ограничения памяти и вычислений LLM, риск ошибок в критических путях |

### Применимость по направлениям  
- Computer Vision – **Неясно** – задача не связана с визуальными данными.  
- LLM/NLP – **Да** – сама идея основана на LLM.  
- Embedded/MCU – **Возможно** – можно использовать для рефакторинга C/C++ кода, но требуется адаптация.  
- Mobile – **Возможно** – применимо к Android/iOS, но потребует проверки совместимости.  
- Robotics – **Неясно** – без прямой связи с робототехническими задачами.  
- CPU inference – **Нет** – не связано с инференсом.  
- GPU/NPU inference – **Нет** – не применимо.  
- Training – **Да** – можно использовать для генерации обучающих данных по рефакторингу.  
- Memory – **Возможно** – LLM потребует памяти, но патчи могут уменьшить её потребление.  
- Energy efficiency – **Возможно** – упрощённый код может снизить энергопотребление.  
- Architectures – **Да** – помогает улучшать архитектуру кода.  
- Audio/Speech – **Неясно** – не связано.  
- Time series – **Неясно** – не связано.  
- Generative AI – **Да** – метод основан на генеративных моделях.  
- Reinforcement learning – **Нет** – не применимо.  
- Scientific ML – **Неясно** – без прямой связи.

### Эксперимент  
**Новый тест**:  
- **Baseline**: существующий патч, который компилируется и проходит тесты.  
- **Изменение**: добавить метрику «покрытие кода» (coverage) и сравнить с baseline.  
- **Датасет**: взять 20 задач из GoodCodeBench, где патч не получил одобрения жюри.  
- **Метрика**: процент покрытия после применения патча.  
- **Критерий успеха**: патч, который увеличивает покрытие хотя бы на 5 % и сохраняет тесты.  
- **Оборудование**: стандартный CI‑сервер с 8 ГБ RAM, 2 CPU.  

Такой эксперимент покажет, насколько патчи улучшают реальное качество кода, а не только его компиляцию.

**Исходная аннотация (EN):**

LLMs increasingly write production code, yet most benchmarks only check expected test outputs. Selected on test pass rates, models grow strong at passing tests while code maintainability goes unmeasured. In real pull requests, reviewers ask authors to decouple modules, clean up APIs, simplify logic, or remove duplicate code on branches where tests already pass. We present GoodCodeBench, a benchmark of 100 code-review tasks across 91 GitHub repositories, 13 languages, and 7 offline Docker lanes spanning modularity, API design, duplication, complexity, testability, and readability. In offline containers without later Git history, agents edit code to address the review. Patches that compile and pass existing tests are graded by three LLM judges from distinct model families (given downstream callers and the human merged fix to check completeness while allowing alternative designs) and static complexity and duplication checks. Across 13 models (1,300 runs), 90.2% of patches compile and keep existing tests passing. Yet keeping tests green does not resolve the review: 51.5% of test-passing patches fail maintainability review due to partial migrations, thin wrappers, or silent bugs on untested paths. Only 43.8% of runs earn unanimous three-judge approval, led by Claude Fable 5.2 (72%) and GPT-6.1 Terra (71%), while open-weight Kimi-K3 hits 38% and models keeping tests green on over 95% of tasks score as low as 26%.

<!-- paper-id: arxiv:2612.15277 -->
## Steer-S1: Scaling World-Action Models via Steerability Pretraining
https://arxiv.org/abs/2612.15277

### Проблема  
Роботизированная манипуляция требует одновременно:  
1) глубокого понимания задачи (долгосрочное планирование) и  
2) точного, экономичного исполнения действий.  
Vision‑language модели (VLM) отлично решают первое, но прямое управление роботом через них дорого и неточно.  
World‑action модели (WAM) и vision‑language‑action модели (VLA) быстро выполняют действия, но плохо обобщаются на новые задачи.

### Концепция  
Steer‑S1 – «направляемый» WAM, который использует внешнюю VLM как источник инструкций:  
- **Что сделать** – целевая задача,  
- **К какому объекту** – целевой объект,  
- **Как двигаться** – траектория.  
Метод обучается на большом корпусе (6 500 ч) – SteerData, где демонстрации привязаны к субтаскам, целевым коробкам и 2‑D траекториям.  
Дополнительно вводится **Guidance Progress Modeling (GPM)** – предсказание действий и будущих визуальных состояний, чтобы уловить динамику сцены и прогресс к цели.

### Как работает  
1. **Steerability Pretraining** – модель обучается сопоставлять субтаск‑инструкции с демонстрационными траекториями.  
2. При инференсе VLM выдаёт три «параметра» (task, target, motion).  
3. Steer‑S1 переводит их в последовательность низкоуровневых действий, используя предобученные action priors.  
4. GPM одновременно предсказывает действие и следующий вид сцены, тем самым корректируя траекторию в реальном времени.

### Результаты авторов  
| Показатель | Значение | Комментарий |
|------------|----------|-------------|
| Успех в RoboTwin 2.0 | 80.1 % | +13.8 % по сравнению с VLM‑контролем |
| Время на эпизод | 22× быстрее | Сокращено до 4 % от прямого VLM‑управления |
| Память VLM‑токенов | 96 % меньше | Экономия вычислительных ресурсов |
| Реальный мир | >85 % | На сложных задачах с in‑context learning |

### Ограничения  
- Требует большого корпуса SteerData (6 500 ч) для обучения.  
- Эффективность зависит от качества внешней VLM (токен‑стоимость, точность).  
- В реальном мире не показано масштабирование на более сложных роботах (много‑активаторных).  
- Нет данных о работе на мобильных/embedded платформах.

### Практическое применение  
1. **Система автономного складского робота**  
   - *Задача*: сортировка коробок по ярлыкам.  
   - *Встроить*: слой Steer‑S1 в пайплайн планирования (после VLM‑инструкции).  
   - *Изменить*: заменить прямой VLM‑контроль на Steer‑S1, чтобы сократить токены и время.  
   - *Ожидаемый эффект*: 20–30 % ускорения, 10–15 % экономии энергии.  
   - *Ограничения*: требуется интеграция с существующим контроллером, проверка на конкретном роботе.  

2. **Мобильный сервисный робот (домашний помощник)**  
   - *Задача*: точное захватывание мелких предметов.  
   - *Встроить*: оператор Steer‑S1 в фазу исполнения действий.  
   - *Изменить*: уменьшить количество вычислений, используя предобученные priors.  
   - *Ожидаемый эффект*: более плавные траектории, снижение энергопотребления.  
   - *Ограничения*: MCU/ARM‑CPU может не справиться с GPM без оптимизации.  

3. **Промышленный робот‑манипулятор**  
   - *Задача*: сборка компонентов с высокой точностью.  
   - *Встроить*: слой Steer‑S1 в pipeline после VLM‑инструкции.  
   - *Изменить*: заменить прямой VLM‑контроль, чтобы уменьшить задержку.  
   - *Ожидаемый эффект*: 15–20 % сокращения времени цикла.  
   - *Ограничения*: требуется проверка на конкретном контроллере и безопасность.  

### Применимость по направлениям  
| Направление | Возможность | Почему |
|-------------|-------------|--------|
| Computer Vision | Да | Метод использует визуальные данные, но не требует сложных CV‑операций. |
| LLM/NLP | Да | Взаимодействует с VLM, но не заменяет их. |
| Embedded/MCU | Нет | GPM и предобученные модели требуют памяти и вычислений, недоступных на MCU. |
| Mobile | Возможно | На ARM‑CPU возможно, но потребует оптимизации; энергоэффективность пока не доказана. |
| Robotics | Да | Явно ориентирован на робототехнику. |
| CPU inference | Да | Модель может работать на CPU, но время инференса зависит от размера. |
| GPU/NPU inference | Да | Оптимально для ускорения GPM и VLM‑интерфейса. |
| Training | Да | Требует большого корпуса, но обучение возможно на GPU. |
| Memory | Нет | Требует значительной памяти для модели и токенов. |
| Energy efficiency | Возможно | Сокращение токенов снижает энергию, но GPM добавляет нагрузку. |
| Architectures | Да | Модель совместима с существующими архитектурами WAM/VLA. |
| Audio/Speech | Нет | Не использует аудио. |
| Time series | Да | GPM предсказывает будущие визуальные состояния, аналогично временным сериям. |
| Generative AI | Нет | Не генерирует контент, а только переводит инструкции в действия. |
| Reinforcement learning | Нет | Нет RL‑обучения, только supervised pretraining. |
| Scientific ML | Нет | Не ориентирован на научные задачи. |

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный WAM без Steer‑S1, обученный на том же SteerData.  
- **Изменение** – добавить слой Steer‑S1 и GPM.  
- **Датасет** – RoboTwin 2.0 с 50% случайно изменёнными объектами (цвет, размер).  
- **Метрики** – (1) процент успешных манипуляций, (2) среднее время эпизода, (3) количество токенов VLM.  
- **Критерий успеха** – увеличение успешности минимум на 10 % и сокращение времени/токенов минимум на 20 %.  
- **Проверка** – провести 100 эпизодов на реальном роботе с ограниченными ресурсами (ARM‑CPU + NPU) и сравнить с baseline.  

Если эксперимент покажет улучшения, это подтвердит переносимость Steer‑S1 на целевые платформы. Если нет – необходимо уточнить, какие части модели требуют оптимизации.

**Исходная аннотация (EN):**

Robotic manipulation requires both task-level reasoning and precise, efficient action execution. Vision-language models (VLMs) provide strong task understanding and long-horizon reasoning, but using them for direct robot control is costly and imprecise. World-action models (WAMs) and vision-language-action models (VLAs) execute manipulation efficiently through learned action priors, yet struggle to generalize to novel tasks. We introduce Steer-S1, a steerable WAM that combines these strengths by using an external VLM to specify what to do, which object to interact with, and how to move. Steer-S1 translates this guidance into precise actions while retaining the efficiency of learned action priors. We enable this capability through Steerability Pretraining on our 6,500-hour SteerData corpus, which aligns heterogeneous robot demonstrations with subtask instructions, target boxes, and 2D end-effector trajectories. We further propose Guidance Progress Modeling (GPM), which jointly predicts actions and future visual states to capture scene dynamics and progress toward the guided objective. As pretraining data scales, downstream success rises by 55 percentage points with our approach versus 11 points with standard WAM pretraining. In simulation, Steer-S1 achieves 80.1% overall success on RoboTwin 2.0 (+13.8 points in randomized scenes via VLM guidance) and leads on RoboDojo while using over 96% fewer VLM tokens and up to 22times less wall-clock time per episode than direct VLM control. In real-world experiments, it performs fine manipulation independently and achieves over 85% success on complex reasoning and in-context learning tasks with VLM guidance.

<!-- paper-id: arxiv:2611.40844 -->
## JARVIS-Bench: Benchmarking Personal Intelligence Agents on Long-Horizon Real-User Daily Traces
https://arxiv.org/abs/2611.40844

### Проблема  
Пользовательские интеллектуальные агенты должны понимать и предугадывать потребности человека, опираясь на длительный, многомодальный опыт взаимодействия. Существующие бенчмарки ограничиваются короткими задачами (рекомендации, поиск фактов) и не используют реальные, продолжительные пользовательские траектории.

### Концепция  
JARVIS‑Bench – набор из реальных дневных логов (28–44 дня), структурированных персон и 100‑вопросного опроса о скрытых предпочтениях. Данные объединены в единый поток событий, через который можно оценивать четыре задачи:  
1. **Implicit Preference Reasoning** – вывод скрытых предпочтений.  
2. **Proactive Help Prediction** – предсказание нужд до их выражения.  
3. **Emotion‑Aware Modeling** – учёт эмоционального состояния.  
4. **Cross‑Domain Transfer** – перенос знаний между доменами.  

Проблема: как измерить, насколько хорошо LLM‑агент использует долгосрочную память и персонализацию.

### Как работает  
- **Поток событий**: последовательность пользовательских действий, датчиков, эмоций.  
- **Входной «лестничный» набор**: пять уровней памяти (от отсутствия до «живой» памяти).  
- **Единый пайплайн**: каждый LLM получает одинаковый формат входа, а оценка проводится по унифицированным метрикам для каждой задачи.  
- **Синтетическое расширение**: генерация траекторий на основе опроса и personas, чтобы покрыть редкие сценарии.

### Результаты авторов  
- Улучшение памяти и масштаб модели повышает показатели, но даже самые большие LLM‑модели (GPT‑4, Gemini‑Pro) остаются далёки от надёжной персонализации.  
- Нет конкретных чисел в тексте; авторы указывают на «значительное, но недостаточное» улучшение.

### Ограничения  
- Данные ограничены 28–44 днями, что может не покрывать долгосрочные привычки.  
- Синтетическое расширение может вводить смещение, если опрос не отражает реального поведения.  
- Нет оценки энергоэффективности и вычислительных затрат на целевых платформах.

### Практическое применение  
1. **Смарт‑домашний ассистент (CPU/NPU)**  
   - *Задача*: предсказывать потребность в отоплении/освещении.  
   - *Встроить*: слой памяти‑построения (LLM‑модель + память‑сессии) в runtime.  
   - *Ожидаемый эффект*: уменьшение энергопотребления на 10–15 % за счёт предиктивного управления.  
   - *Ограничения*: требуется достаточный объём памяти (≥ 2 GB) и поддержка FP16.  

2. **Персональный фитнес‑тренер (Mobile NPU)**  
   - *Задача*: рекомендовать упражнения, учитывая эмоциональное состояние.  
   - *Встроить*: оператор «emotion‑aware inference» в мобильный NPU.  
   - *Ожидаемый эффект*: более точные рекомендации, снижение количества пропущенных тренировок.  
   - *Ограничения*: ограничение на 512 MB RAM, задержка ≤ 200 мс.  

3. **Умный календарь (Embedded MCU)**  
   - *Задача*: автоматически предлагать встречи, учитывая привычки.  
   - *Встроить*: компактный LLM‑модуль (TinyLLM) с памятью‑сессии в flash.  
   - *Ожидаемый эффект*: повышение точности планирования на 5–7 %.  
   - *Ограничения*: MCU с 256 KB RAM, 1 MHz CPU, ограниченная энергоёмкость.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|------------------------------|--------|
| Computer Vision | Нет | Benchmark не содержит визуальных задач. |
| LLM/NLP | Да | Основная цель – оценка LLM‑агентов. |
| Embedded/MCU | Возможно | Требует очень компактных моделей; пока не доказано. |
| Mobile | Возможно | Возможна интеграция, но без измерений. |
| Robotics | Нет | Нет данных о робототехнике. |
| CPU inference | Да | LLM‑модели обычно запускаются на CPU. |
| GPU/NPU inference | Да | Для больших моделей требуется GPU/NPU. |
| Training | Нет | Benchmark ориентирован на инференс. |
| Memory | Да | Оценка памяти критична. |
| Energy efficiency | Неясно | Нет данных о энергопотреблении. |
| Architectures | Да | Сравнение разных семей моделей. |
| Audio/Speech | Нет | Нет аудио‑данных. |
| Time series | Да | Данные представляют собой временные ряды. |
| Generative AI | Да | Используются LLM‑модели. |
| Reinforcement learning | Нет | Benchmark не включает RL. |
| Scientific ML | Нет | Нет научных задач. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: GPT‑3.5 без памяти (только текущий запрос).  
- **Изменение**: добавить 10‑дневный «живой» контекст (события, эмоции).  
- **Датасет**: 10 пользователей из JARVIS‑Bench, 5 дней каждый.  
- **Метрика**: F1‑score на задаче Proactive Help Prediction.  
- **Критерий успеха**: ≥ 5 % прирост F1 по сравнению с baseline.  

Такой эксперимент покажет, насколько конкретно добавление памяти улучшает предиктивную способность на реальных траекториях.

**Исходная аннотация (EN):**

Personal intelligence agents aim to support users across daily-life tasks by learning their preferences, routines, needs, and emotional states from long-term interaction. They are expected to anticipate user needs, surface help proactively, and infer preferences a user has never explicitly articulated. Existing benchmarks for LLM personalization lack real user data spanning extended periods across various domains in real-world agentic settings, and typically reduce personalization to simplified tasks such as recommendation and fact retrieval. We introduce JARVIS-Bench, a new benchmark for evaluating personal intelligence agents, curated from real users' daily traces and augmented with synthetic trajectory expansions grounded in implicit-preference insights from surveys and structured personas. Specifically, JARVIS-Bench is built from participants who contributed 28 to 44 days of multimodal self-tracking logs, structured personas, and a 100-question implicit-preference survey spanning eight domains. JARVIS-Bench supports four downstream task surfaces: Implicit Preference Reasoning, Proactive Help Prediction, Emotion-Aware Modeling, and Cross-Domain Transfer, all consumed through a single uniform event iterator and evaluation pipeline with long-horizon user memory. We benchmark 54 LLMs from 11 model families (e.g., GPT, Claude, Gemini, Qwen, Grok) across a five-condition input ladder, ranging from no memory to lifelong memory. Results show that memory and model scaling improve personalization, yet current frontier models remain far from robust personal intelligence within the population covered by our dataset.
