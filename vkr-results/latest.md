# Neural Network Research Searcher
2026-12-12T12:57:35

Abstract-based analysis; hypotheses are unverified.
[('analyzed', 1), ('pending', 119)]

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

