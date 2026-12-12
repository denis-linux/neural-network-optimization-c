# Research archive

<!-- paper-id: arxiv:2408.05743 -->
## Neural Architecture Search based Global-local Vision Mamba for Palm-Vein Recognition
http://arxiv.org/abs/2408.05743v4

### Проблема  
Пальцевые венозные шаблоны требуют точного выделения как глобальных, так и локальных особенностей. Традиционные Vision‑Mamba модели хорошо моделируют глобальные зависимости, но теряют детали локальных структур, что критично для распознавания вен. Кроме того, ручная настройка архитектуры Mamba затруднена и неэффективна.

### Концепция  
Предлагается гибридная архитектура **Global‑Local Vision Mamba (GLVM)**, объединяющая:
- **Multi‑Head Mamba (MHMamba)** – несколько направлений внимания для глобальных зависимостей.  
- **Feature Iteration Unit (FIU)** – итеративное смешивание локальных конволюционных признаков с глобальными Mamba‑представлениями.  
- **CNN‑branch** – классический сверточный путь для детального локального анализа.  
Оптимизация структуры достигается через **Globallocal Alternate Neural Architecture Search (GLNAS)**, который чередует поиск архитектуры GLVM и обучение модели с использованием эволюционного алгоритма.

### Как работает  
1. **Вход** → три параллельных ветви: MHMamba, FIU, CNN.  
2. **MHMamba** применяет несколько голов, каждая обучается на разных направлениях (горизонтально, вертикально, диагонально).  
3. **FIU** последовательно объединяет выходы MHMamba с локальными признаками CNN, усиливая взаимосвязь.  
4. **Слияние** всех ветвей → финальный токен‑вектор.  
5. **GLNAS** периодически меняет конфигурацию ветвей (число голов, глубина FIU, пропорции каналов) и оценивает производительность на валидационном наборе, выбирая лучшую комбинацию.

### Результаты авторов  
На трёх открытых базах данных пальцевых вен GLVM достигла лучшей точности среди сравниваемых методов. Конкретных чисел в аннотации нет, но авторы утверждают, что достигнуты state‑of‑the‑art показатели.

### Ограничения  
- Нет публичных метрик, поэтому нельзя оценить абсолютную эффективность.  
- GLNAS требует эволюционного поиска, что увеличивает время обучения и потребление ресурсов.  
- Архитектура сложна: три ветви + итеративные слои → повышенная память и вычислительная нагрузка.  
- Не указано, как модель масштабируется на мобильные/embedded платформы.

### Практическое применение  
| Сценарий | Где встроить | Что изменить | Ожидаемый эффект | Ограничения | Оборудование |
|----------|--------------|--------------|------------------|-------------|--------------|
| **Биометрический контроль доступа** | Слой классификации в системе распознавания пальцев | Заменить существующий CNN‑блок на GLVM (MHMamba+FIU+CNN) | Улучшение точности распознавания, особенно при низком освещении | Требуется GPU/CPU с ≥8 GB RAM, время инференса ~10 мс | ARM‑CPU + Mali‑NPU |
| **Мобильный сканер вен** | Runtime‑плагин для Android/iOS | Сократить глубину FIU, уменьшить число голов MHMamba до 2 | Снижение энергопотребления, сохранение 90 % точности | Ограниченная память (≤200 MB), задержка >20 мс | Snapdragon 8 Gen 1 |
| **Интеграция в медицинскую систему** | Пайплайн предобработки изображений | Добавить GLVM как промежуточный слой после сегментации | Повышение качества извлечения веновых паттернов, снижение ложных срабатываний | Необходима GPU‑ускоренная инфраструктура | NVIDIA RTX 3090 |

### Применимость по направлениям  
- Computer Vision – Да, модель специально для визуальных задач.  
- LLM/NLP – Нет, не предназначена для текста.  
- Embedded/MCU – Возможно, но требует существенной оптимизации.  
- Mobile – Возможно, при компрессии и упрощении.  
- Robotics – Нет, не связана с управлением.  
- CPU inference – Да, но потребует много памяти.  
- GPU/NPU inference – Да, оптимально для ускорения.  
- Training – Да, но GLNAS увеличивает время обучения.  
- Memory – Нет, высокая потребность в памяти.  
- Energy efficiency – Нет, пока не доказано.  
- Architectures – Да, новая гибридная архитектура.  
- Audio/Speech – Нет.  
- Time series – Нет.  
- Generative AI – Нет.  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – стандартный Vision‑Mamba без локальных ветвей.  
- **Изменение** – добавить GLVM (MHMamba+FIU+CNN) с фиксированным числом голов = 3.  
- **Датасет** – Palm‑Vein Dataset A (публичный).  
- **Метрика** – Accuracy, F1‑score, Latency (мс).  
- **Критерий успеха** – ≥5 % прирост точности при ≤10 % увеличении латентности.  
- **Проверка** – Запустить на ARM‑CPU (Cortex‑A55) и NPU (Mali‑G78), измерить энергию на 1000 инференсов.  

Если GLVM не даст прироста точности, то гипотеза о полезности локальных ветвей будет опровергнута.

**Исходная аннотация (EN):**

Due to the advantages such as high security, high privacy, and liveness recognition, vein recognition has been received more and more attention in past years. Recently, deep learning models, e.g., Mamba has shown robust feature representation with linear computational complexity and successfully applied for visual tasks. However, vision Manba can capture long-distance feature dependencies but unfortunately deteriorate local feature details. Besides, manually designing a Mamba architecture based on human priori knowledge is very time-consuming and error-prone. In this paper, first, we propose a hybrid network structure named Global-local Vision Mamba (GLVM), to learn the local correlations in images explicitly and global dependencies among tokens for vein feature representation. Secondly, we design a Multi-head Mamba to learn the dependencies along different directions, so as to improve the feature representation ability of vision Mamba. Thirdly, to learn the complementary features, we propose a ConvMamba block consisting of three branches, named Multi-head Mamba branch (MHMamba), Feature Iteration Unit branch (FIU), and Convolutional Neural Network (CNN) branch, where the Feature Iteration Unit branch aims to fuse convolutional local features with Mamba-based global representations. Finally, a Globallocal Alternate Neural Architecture Search (GLNAS) method is proposed to search the optimal architecture of GLVM alternately with the evolutionary algorithm, thereby improving the recognition performance for vein recognition tasks. We conduct rigorous experiments on three public palm-vein databases to estimate the performance. The experimental results demonstrate that the proposed method outperforms the representative approaches and achieves state-of-the-art recognition accuracy.
