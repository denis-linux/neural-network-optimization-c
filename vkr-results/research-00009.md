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
