# Research archive

<!-- paper-id: arxiv:2612.14377 -->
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
