# Research archive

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
