# Research archive

<!-- paper-id: arxiv:2506.19154 -->
## Lightweight RGB-T Tracking with Mobile Vision Transformers
http://arxiv.org/abs/2506.19154v2

### Проблема  
RGB‑трекинг страдает при низкой освещённости, плохой погоде и сильной окклюзии.  
Мультимодальный подход (RGB + Тепловизор) может компенсировать эти недостатки, но существующие Vision‑Transformer‑треки слишком большие для реального времени.

### Концепция  
Лёгкий трекер на базе MobileViT, использующий прогрессивную fузию:  
- **Intra‑modal** – отдельные слои MobileViT для RGB и Т.  
- **Inter‑modal** – separable mixed attention, объединяющая признаки без больших вычислительных затрат.  
Таким образом достигается компактность (< 4 M параметров) и высокая точность.

### Как работает  
1. **Feature extraction** – два независимых MobileViT‑backbones (RGB, T).  
2. **Progressive fusion** – на каждом уровне применяются separable mixed attention, которые сначала обрабатывают признаки внутри модальности, затем объединяют их.  
3. **Localization head** – простая регрессионная сеть, выдающая координаты целевого объекта.  
Параллельная обработка модальностей позволяет сохранить низкую задержку.

### Результаты авторов  
- **Параметры**: < 4 M.  
- **FPS**: 25.7 fps на CPU, 122 fps на GPU.  
- **Платформы**: поддержка embedded и mobile.  
Код и веса доступны в репозитории.

### Ограничения  
- Нет публичных измерений на конкретных MCU/NPU.  
- Эффективность при экстремальных погодных условиях не проверена.  
- Нет данных о памяти и энергопотреблении на мобильных устройствах.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Безопасный мониторинг в ночное время** | Слой feature‑extraction в видеорегистраторе | Заменить существующий CNN‑backbone на MobileViT‑RGB‑T | Улучшение точности трекинга при низкой освещённости, сохранение 25 fps на CPU | Требуется доступ к тепловизионной камере, ограничение памяти на MCU |
| **Управление беспилотником** | Runtime‑pipeline в контроллере UAV | Интегрировать MobileViT‑T как дополнительный модуль к существующему RGB‑tracker | Стабильность трекинга при ветре/облаках, сохранение 122 fps на GPU | Необходим GPU‑поддержка, увеличение энергопотребления |
| **Портативный охранный робот** | Слой localization head в роботе | Добавить separable mixed attention в существующую архитектуру | Быстрый отклик на перемещающиеся объекты, уменьшение ложных срабатываний | Ограничения по объёму памяти и вычислительной мощности MCU |

### Применимость по направлениям  
- Computer Vision – Да, прямое применение.  
- LLM/NLP – Нет, не связано.  
- Embedded/MCU – Возможно, но требуется проверка памяти/энергии.  
- Mobile – Да, авторы заявляют поддержку.  
- Robotics – Возможно, при наличии GPU/MCU‑поддержки.  
- CPU inference – Да, 25 fps.  
- GPU/NPU inference – Да, 122 fps.  
- Training – Нет данных, но модель малый размер.  
- Memory – Да, < 4 M.  
- Energy efficiency – Неясно, нет измерений.  
- Architectures – Да, MobileViT‑based.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – существующий RGB‑трекинг на MobileViT без тепловизора.  
- **Изменение** – добавить separable mixed attention и тепловизионный канал.  
- **Датасет** – VOT‑RGB‑T (синтетический набор с низкой освещённостью).  
- **Метрики** – success rate (IoU > 0.5), precision (distance < 20 px), FPS, память.  
- **Критерий успеха** – ≥ 5 % прирост success rate при сохранении FPS > 20 и памяти < 50 MB.  

Если эксперимент не даст прироста, можно заключить, что перенос не обоснован для данной платформы.

**Исходная аннотация (EN):**

Single-modality tracking (RGB-only) struggles under low illumination, weather, and occlusion. Multimodal tracking addresses this by combining complementary cues. While Vision Transformer-based trackers achieve strong accuracy, they are often too large for real-time. We propose a lightweight RGB-T tracker built on MobileViT with a progressive fusion framework that models intra- and inter-modal interactions using separable mixed attention. This design delivers compact, effective features for accurate localization, with under 4M parameters and real-time performance of 25.7 FPS on the CPU and 122 FPS on the GPU, supporting embedded and mobile platforms. To the best of our knowledge, this is the first MobileViT-based multimodal tracker. Model code and weights are available in the GitHub repository.

<!-- paper-id: arxiv:2411.07834 -->
## Towards Vision Mixture of Experts for Wildlife Monitoring on the Edge
http://arxiv.org/abs/2411.07834v1

### Проблема  
Edge‑устройства в дикой природе ограничены по памяти, вычислительной мощности и энергии.  
Традиционные Vision Transformer (ViT) требуют больших ресурсов, что делает их непрактичными для мониторинга животных в реальном времени.

### Концепция  
Введение *Vision Mixture of Experts* (V-MoE) для мобильных ViT:  
- каждый патч изображения маршрутизируется к одному из нескольких «экспертных» подмодулей;  
- только активный эксперт выполняет вычисления, остальные остаются без нагрузки;  
- параметры экспертов разделяются, что снижает общее число весов.

### Как работает  
1. **Patch‑routing** – небольшая сеть (router) оценивает важность каждого патча и выбирает эксперт.  
2. **Expert execution** – выбранный эксперт обрабатывает патч, остальные пропускаются.  
3. **Aggregation** – выходы всех активных экспертов объединяются в стандартный ViT‑pipeline.  
Таким образом, вычислительная нагрузка пропорциональна количеству активных экспертов, а общий размер модели уменьшается.

### Результаты авторов  
- На датасете Cornell Sap Sucker Woods 60 (SSW60) модель использует **4× меньше параметров** по сравнению с MobileViTV2‑1.0.  
- Потеря точности на тесте iNaturalist ’21 birds составляет **≈1 %**.  
- Нет данных о латентности, энергопотреблении и памяти на целевых устройствах.

### Ограничения  
- Нет измерений на реальном edge‑оборудовании (CPU/NPU).  
- Неизвестно, как роутер влияет на задержку и энергию.  
- Модель обучена только на изображениях; перенос на мультимодальные задачи пока не проверен.  

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Детекция и классификация птиц** | Слой классификации ViT | Заменить стандартный ViT на V‑MoE | Снижение объёма модели до 25 % без существенной потери точности | Требуется до‑тестирование роутера на MCU | ARM Cortex‑A55 + NPU |
| **Потоковое видео‑мониторинг** | Пайплайн обработки видео | Добавить V‑MoE в каждый кадр | Уменьшение пропускной способности сети (меньше данных для передачи) | Возможная задержка роутера | Edge‑NPU (e.g., Coral Edge TPU) |
| **Адаптивный мониторинг** | Runtime‑платформа | Включить динамическое переключение экспертов в зависимости от нагрузки | Экономия энергии при низкой активности | Неизвестна стабильность при частом переключении | Mobile CPU + Low‑power NPU |

### Применимость по направлениям  
- Computer Vision – Да, прямое применение.  
- LLM/NLP – Нет, метод ориентирован на изображения.  
- Embedded/MCU – Возможно, но требуется оценка роутера.  
- Mobile – Да, уменьшает размер модели.  
- Robotics – Возможно, если требуется локальная обработка.  
- CPU inference – Да, но роутер может добавить overhead.  
- GPU/NPU inference – Да, но эффективность зависит от реализации роутера.  
- Training – Нет, авторы не обсуждают ускорение обучения.  
- Memory – Да, уменьшает память.  
- Energy efficiency – Неясно, без измерений.  
- Architectures – Да, новый архитектурный подход.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Возможно, если данные изображений.

### Эксперимент  
**Новый тест**:  
- **Baseline** – MobileViTV2‑1.0 на ARM Cortex‑A55 с NPU.  
- **Изменение** – Замена ViT на V‑MoE с 4 экспертами.  
- **Датасет** – SSW60, дополнительно 10 % изображений с разной освещённостью.  
- **Метрики** –  
  - Точность (Top‑1).  
  - Память (MB).  
  - Время инференса (мс).  
  - Энергопотребление (мВт·ч).  
- **Критерий успеха** – Снижение памяти и энергопотребления минимум на 30 % при падении точности не более 2 %.  

Если эксперимент не покажет ожидаемых экономий, перенос будет признан необоснованным.

**Исходная аннотация (EN):**

The explosion of IoT sensors in industrial, consumer and remote sensing use cases has come with unprecedented demand for computing infrastructure to transmit and to analyze petabytes of data. Concurrently, the world is slowly shifting its focus towards more sustainable computing. For these reasons, there has been a recent effort to reduce the footprint of related computing infrastructure, especially by deep learning algorithms, for advanced insight generation. The `TinyML' community is actively proposing methods to save communication bandwidth and excessive cloud storage costs while reducing algorithm inference latency and promoting data privacy. Such proposed approaches should ideally process multiple types of data, including time series, audio, satellite images, and video, near the network edge as multiple data streams has been shown to improve the discriminative ability of learning algorithms, especially for generating fine grained results. Incidentally, there has been recent work on data driven conditional computation of subnetworks that has shown real progress in using a single model to share parameters among very different types of inputs such as images and text, reducing the computation requirement of multi-tower multimodal networks. Inspired by such line of work, we explore similar per patch conditional computation for the first time for mobile vision transformers (vision only case), that will eventually be used for single-tower multimodal edge models. We evaluate the model on Cornell Sap Sucker Woods 60, a fine grained bird species discrimination dataset. Our initial experiments uses $4X$ fewer parameters compared to MobileViTV2-1.0 with a $1$% accuracy drop on the iNaturalist '21 birds test data provided as part of the SSW60 dataset.
