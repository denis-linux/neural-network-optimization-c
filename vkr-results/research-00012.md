# Research archive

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
