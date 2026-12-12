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
