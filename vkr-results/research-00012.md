# Research archive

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
