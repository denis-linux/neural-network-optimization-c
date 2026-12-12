# Neural Network Research Searcher
2026-12-12T13:45:50

Abstract-based analysis; hypotheses are unverified.
[('analyzed', 1), ('pending', 177)]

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

