# Research archive

<!-- paper-id: arxiv:2612.15995 -->
## On the Robustness of Small Language Models for Smishing Detection Against Adversarial Text Perturbations
http://arxiv.org/abs/2612.15995v1

### Проблема  
SMS‑phishing (smishing) становится всё более распространённым, а защита на устройстве требует небольших моделей. Однако малые языковые модели (SLM) плохо изучены в контексте устойчивости к реальным текстовым искажениям, которые могут использовать злоумышленники для обхода детекторов.

### Концепция  
Оценка устойчивости 6 открытых SLM (3–10 B параметров) к четырём типам текстовых искажений (символьные, словесные, предложенческие, многоуровневые) с сохранением семантической близости. Используются четыре конфигурации подсказок, меняющие роль модели и формат вывода.

### Как работает  
1. **Подготовка корпуса** – 2 107 SMS‑сообщений, сбалансированное по классам.  
2. **Пайплайн искажений** – генерация вариантов, отбрасываемых по порогу схожести.  
3. **Тестирование** – каждое искажение подаётся модели в каждой из четырёх подсказок.  
4. **Анализ** – измеряется процент успешных обходов, изменение меток и качество объяснений.

### Результаты авторов  
- **Успех обхода**: наибольший процент – при предложенческих перефразах.  
- **Негативные искажения**: символьные изменения чаще приводят к ложным срабатываниям (правильные сообщения помечаются как smishing).  
- **Стабильность**: метки обычно не меняются при смене подсказки, но добавление объяснений или экспертного фрейминга может изменить результат.  
- **Объяснения**: при корректных предсказаниях объяснения более похожи между чистыми и искажёнными версиями, чем между несвязными сообщениями.

### Ограничения  
- Нет измерений на реальных мобильных устройствах (ARM, NPU).  
- Оценка ограничена только семантической схожестью, без анализа конкретных атак.  
- Не исследованы влияния размера модели на энергоэффективность и задержку.

### Практическое применение  
| Сценарий | Где внедрить | Что изменить | Ожидаемый эффект | Ограничения |
|----------|--------------|--------------|------------------|-------------|
| **Фильтрация входящих SMS** | Слой предобработки на мобильном NPU | Добавить SLM‑детектор в pipeline перед обычным фильтром | Уменьшение количества smishing‑сообщений, сохранение точности | Требует 3–10 B параметров → возможно только на более мощных NPU |
| **Проверка безопасности в мессенджерах** | Runtime‑плагин для Android | Интегрировать модель как сервис, вызываемый при открытии сообщения | Быстрая реакция на подозрительные тексты, снижение фальсификаций | Задержка и потребление памяти могут быть критичны для слабых устройств |
| **Обучение персонализированных моделей** | Backend‑обучение | Использовать pipeline искажений для data‑augmentation | Улучшение устойчивости к локальным языковым особенностям | Требует дополнительного времени обучения и ресурсов |

### Применимость по направлениям  
- Computer Vision – Нет (модель не предназначена для изображений).  
- LLM/NLP – Да (основная область).  
- Embedded/MCU – Нет (модель слишком тяжёлая).  
- Mobile – Возможно (только на NPU/ARM с достаточной памятью).  
- Robotics – Нет (не связано с текстом).  
- CPU inference – Да (можно запускать на CPU, но медленно).  
- GPU/NPU inference – Да (оптимально).  
- Training – Да (pipeline можно использовать для augmentation).  
- Memory – Нет (потребность в 3–10 B параметров).  
- Energy efficiency – Нет (не доказана).  
- Architectures – Да (подход применим к любой архитектуре).  
- Audio/Speech – Нет (текстовый контекст).  
- Time series – Нет.  
- Generative AI – Возможно (модель может генерировать объяснения).  
- Reinforcement learning – Нет.  
- Scientific ML – Нет.

### Эксперимент  
**Новый тест**:  
- **Baseline** – точность модели на чистых SMS.  
- **Изменение** – добавить в pipeline «словарный шум» (замена слов синонимами из ограниченного словаря).  
- **Датасет** – 500 SMS из тестовой выборки, дополнительно сгенерированных 500 искажённых.  
- **Метрика** – F1‑score и процент ложных срабатываний.  
- **Критерий успеха** – снижение F1 ниже 0.85 или рост ложных срабатываний более чем на 10 % по сравнению с baseline.  

Такой эксперимент позволит оценить, насколько модель устойчива к типичным ошибкам ввода, которые встречаются в реальных мобильных приложениях.

**Исходная аннотация (EN):**

Small language models (SLMs) are promising for on-device smishing (SMS phishing) detection, yet their robustness to realistic text perturbations remains understudied. We evaluate six open-weight, instruction-tuned SLMs (3-10B parameters) on a near-balanced corpus of 2,107 SMS messages, examining prediction robustness, prompt-configuration sensitivity, and explanation reliability. Our black-box framework applies character-, word-, sentence-, and multi-level perturbations, retaining only variants that satisfy a semantic-similarity threshold. We evaluate each model under four prompt configurations varying role framing and output mode. Our results reveal attack-specific failure modes. Among retained variants, sentence-level paraphrasing yields the highest observed evasion rate, whereas character-level perturbations primarily cause legitimate messages to be misclassified as smishing, which is a failure mode not captured by attack success rate alone. Predictions are generally stable across prompt configurations, but requesting explanations or adding expert framing can alter labels, with model-dependent and sometimes opposing effects. For one model, rationale generation itself depends on prompt framing. When both clean and perturbed predictions are correct, rationales for true clean-perturbed pairs are more similar than rationales for unrelated clean messages with the same predicted label, indicating that explanations retain message-specific information. Overall, the robustness of SLM-based smishing detection depends on both perturbation type and prompt configuration, with substantial variation across models. We release our perturbation pipeline, prompt templates, and evaluation code to support reproducibility.
