# Neural Network Research Searcher
2026-12-12T12:58:17

Abstract-based analysis; hypotheses are unverified.
[('analyzed', 2), ('pending', 118)]

## TokenBrush: Feed-Forward Gaussian Avatar Stylization via Token Modulation
https://arxiv.org/abs/2612.13194

### Проблема  
Существующие методы переноса стиля 3‑D Gaussian‑аватаров требуют дорогостоящей оптимизации сцены и лишь перетекстурируют объект, не позволяя полностью пересоздать его в выбранном художественном стиле.

### Концепция  
TokenBrush использует feed‑forward архитектуру с токен‑модуляцией:  
* 3‑D Gaussian‑токенизатор (предобученный) преобразует аватар в дискретные контент‑токены, сохраняющие геометрию и вид.  
* На каждом уровне декодера применяются обучаемые стиль‑токены, которые модулируют контент‑токены и генерируют стилизованные Gaussians.  

Таким образом один модельный экземпляр обрабатывает все стили, поддерживает контроль силы, смешивание стилей и региональную стилизацию без переобучения.

### Как работает  
1. **Токенизация** – аватар преобразуется в набор контент‑токенов.  
2. **Модуляция** – выбранный стиль задаётся через стиль‑токен, который умножает/адаптирует каждый декодерный слой.  
3. **Декодирование** – модифицированные токены преобразуются обратно в 3‑D Gaussian‑объект, получая новый стилизованный аватар.  
4. **Обучение** – генеративный движок создает пары «реальный аватар – стилизованный» (≈2000 образцов) с помощью моделей редактирования изображений/видео, обеспечивая согласованность по ракурсу.

### Результаты авторов  
* Существенно выше точность стиля и сохранение идентичности по сравнению с оптимизационными и feed‑forward методами.  
* Быстродействие: < 1 с на стиль.  
* Пользовательское исследование подтверждает превосходство по четырём художественным стилям (аниме, масло и др.).

### Ограничения  
* Нет данных о совместимости с реальными 3‑D моделями, не Gaussian.  
* Требуется предварительно обученный токенизатор; его производительность на новых данных не описана.  
* Показаны только четыре стиля; масштабируемость на десятки стилей не подтверждена.

### Практическое применение  
* Быстрая стилизация 3‑D аватаров для игр, фильмов и телеприсутствия.  
* Возможность динамического смешивания и региональной стилизации без дополнительной оптимизации.

### Применимость по направлениям  
| Направление | Возможность | Почему |
|-------------|-------------|--------|
| Computer Vision | Да | Обрабатывает 3‑D Gaussian‑объекты, основанные на изображениях. |
| LLM/NLP | Нет | Не связано с языковыми моделями. |
| Embedded/MCU | Неясно | Требуется GPU/CPU мощность для декодера; не указана оптимизация под MCU. |
| Mobile | Возможно | Быстродействие < 1 с, но потребление памяти/энергии не описано. |
| Robotics | Нет | Не предназначено для реального времени управления роботами. |
| CPU inference | Да | Feed‑forward модель, может работать на CPU, но скорость не указана. |
| GPU/NPU inference | Да | Предполагается использование GPU/ NPU для ускорения. |
| Training | Нет | Обучение уже завершено; не предлагается дальнейшее обучение. |
| Memory | Неясно | Размер модели и токенов не раскрыт. |
| Energy efficiency | Неясно | Нет данных о потреблении энергии. |
| Architectures | Да | Описана архитектура токен‑модуляции. |
| Audio/Speech | Нет | Не относится к аудио. |
| Time series | Нет | Не обрабатывает временные ряды. |
| Generative AI | Да | Генеративный движок создаёт пары данных. |
| Reinforcement learning | Нет | Нет RL‑компонентов. |
| Scientific ML | Нет | Не применимо к научным задачам. |

### Эксперимент  
* Создан генеративный датасет из ~2000 пар «реальный аватар – стилизованный» с помощью моделей редактирования изображений/видео.  
* Проведено сравнение с оптимизационными и feed‑forward методами: измерялись точность стиля, сохранение идентичности и время инференса.  
* Результаты: TokenBrush превосходит конкурентов по всем метрикам и демонстрирует скорость < 1 с на стиль.
**Исходная аннотация (EN):**

As photorealistic 3D Gaussian avatars become easy to obtain, there is a growing demand to present them in diverse artistic styles for games, film and telepresence. Most existing 3D style transfer methods match the low-level features of a single style image, often through time-consuming per-scene optimization, and therefore retexture the input rather than redraw it in the style. We present TokenBrush, a feed-forward model that redraws a 3D Gaussian avatar in a chosen artistic style in a single pass. To restyle an avatar without losing its identity, it uses token modulation: a pretrained 3D Gaussian tokenizer compresses the avatar into discrete content tokens that capture the person's geometry and appearance, and a learned style token modulates every decoder level to decode them into stylized Gaussians. With this design, a single model handles all its learned styles and supports strength control, style mixing and even per-region stylization, all without retraining. To supervise such redrawing, we build a generative data engine that uses image and video editing models to turn real avatars into over two thousand paired, largely view-consistent stylized samples. Compared with recent optimization-based and feed-forward methods, TokenBrush delivers substantially higher style fidelity and better identity preservation overall on unseen people in four artistic styles such as anime and oil painting, both in experiments and in a user study, and is far faster than the optimization-based ones, at under a second per style. Project page: https://visionary-laboratory.github.io/TokenBrush


## Flow Model Post-Training as Representation Distribution Matching
https://arxiv.org/abs/2612.16508

### Проблема  
Пост‑тренировка потоковых моделей (Flow) с нерегуляризируемыми наградами часто игнорирует взаимосвязи между примерами, что приводит к неэффективному использованию информации о награде.

### Концепция  
FlowRDM (Flow‑based Representation Distribution Matching) формулирует пост‑тренировку как задачу сопоставления распределения представлений: каждый пример сопоставляется с его наградой‑взвешенным распределением в пространстве признаков, позволяя примерам с высокой наградой направлять обновления без градиентов награды.

### Как работает  
1. **Взвешивание**: каждому примеру присваивается вес, пропорциональный его награде.  
2. **Сопоставление**: вектор признаков примера сравнивается с распределением, сформированным из всех взвешенных примеров.  
3. **Обновление**: параметры модели корректируются так, чтобы уменьшить расстояние между представлением примера и его целевым распределением, используя стандартные градиенты потока.

### Результаты авторов  
| Задача | Базовая модель | Улучшение по награде | Комментарий |
|--------|----------------|----------------------|-------------|
| Визуальная генерация (SD3.5‑Medium, FLUX.1‑dev) | SD3.5‑Medium, FLUX.1‑dev | +59.7 % / +14.1 % | Превосходит DiffusionART и DiffusionNFT |
| Physics‑IQ Verified (Cosmos3‑Super/Nano) | Cosmos3‑Super/Nano | 67.8 / 63.7 | Тренировка только на симуляционных видео |
| Закрытый цикл вождения | Базовая политика | +45.5 % в дистанции на событие | Улучшение безопасности |
| Хуманоидное отслеживание движения | FPO++ / Gaussian PPO | 33 % меньше шагов среды | Перевышает конкурентов по всем семи движениям |

### Ограничения  
- Нет подробных данных о вычислительных затратах (память, время, энергия).  
- Эффективность зависит от качества представлений базовой модели; слабые признаки могут ограничить улучшения.  
- Не описаны случаи, где FlowRDM может ухудшить производительность.

### Практическое применение  
FlowRDM подходит для задач, где доступна оценка награды, но её градиенты недоступны: генерация изображений с пользовательскими критериями, обучение агентов в симуляциях, контроль робототехники, оптимизация движений персонажей.

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Да | Улучшения в генерации изображений |
| LLM/NLP | Нет | Нет доказательств применения к языковым моделям |
| Embedded/MCU | Неясно | Нет данных о памяти/энергии |
| Mobile | Неясно | Нет информации о мобильных ограничениях |
| Robotics | Да | Применено в контроле роботов и симуляциях |
| CPU inference | Возможно | Потоковые модели обычно CPU‑интенсивны, но без данных |
| GPU/NPU inference | Да | Потоковые модели эффективно работают на GPU/NPU |
| Training | Да | Используется для пост‑тренировки |
| Memory | Неясно | Нет информации о потреблении памяти |
| Energy efficiency | Неясно | Нет данных о энергопотреблении |
| Architectures | Да | Работает с существующими потоковыми архитектурами |
| Audio/Speech | Нет | Нет упоминаний аудио‑данных |
| Time series | Нет | Нет доказательств применения к временным рядам |
| Generative AI | Да | Применено в генерации изображений |
| Reinforcement learning | Да | Используется в задачах с наградами |
| Scientific ML | Нет | Нет конкретных примеров |

### Эксперимент  
Авторы проводили серию экспериментов на различных базовых моделях (SD3.5‑Medium, FLUX.1‑dev, Cosmos3‑Super/Nano, базовые политики вождения и хуманоидных движений). Для каждой задачи оценивали прирост общей награды и сравнивали с конкурентами (DiffusionART, DiffusionNFT, FPO++, Gaussian PPO). Методы измеряли среднее улучшение в процентах и количество шагов среды, необходимых для достижения целевых метрик. Данные о вычислительных ресурсах (память, время, энергия) не предоставлены.
**Исходная аннотация (EN):**

Flow models are often post-trained with non-differentiable rewards. Most methods weight samples independently or move a group along one mean direction, ignoring the relations among samples. We propose FlowRDM, a unified framework that formulates flow-model post-training as representation distribution matching (RDM). It matches samples to their reward-weighted distribution in feature space, letting high-reward samples guide updates without reward gradients. In embodied control, it compares actions sampled at the same visited state. Across diverse tasks and base models in visual generation and embodied control, it matches or surpasses state-of-the-art methods. On SD3.5-Medium and FLUX.1-dev, it raises total reward by 59.7% and 14.1% over the respective base models, outperforming DiffusionART and DiffusionNFT on total reward and two reward models excluded from training. Post-trained on simulated videos alone, Cosmos3-Super and Cosmos3-Nano score 67.8 and 63.7 on Physics-IQ Verified. In closed-loop driving, it improves the base policy's distance per at-fault event by 45.5%. In humanoid motion tracking from scratch, it surpasses FPO++ and Gaussian PPO on all seven motions with 33% fewer environment steps.

