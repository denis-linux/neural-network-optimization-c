# Research archive

<!-- paper-id: https://openalex.org/W7242627480 -->
## Trustworthy Edge AI for IoT Security - Challenges of Deploying Intelligent Detection on Low-Power Devices.
https://doi.org/10.58944/iabx6833

### Проблема  
Нужна быстрая, приватная и автономная защита IoT‑устройств от кибератак, но микроконтроллеры и маломощные маршрутизаторы ограничены по памяти, вычислительной мощности и энергии. Традиционные модели глубокого обучения не помещаются и не работают в реальном времени, а их надёжность и прозрачность остаются сомнительными.

### Концепция  
В статье предлагается **энергия‑осведомлённый** подход: использовать потребление энергии как дополнительный сигнал для обнаружения аномалий и атак. Вместо того чтобы просто уменьшать модель, её параметры и архитектура подбираются так, чтобы изменения в энергопотреблении коррелировали с подозрительной активностью сети.

### Как работает  
1. **Параллельный мониторинг**: одновременно собирается сетевой трафик и метрика энергопотребления.  
2. **Лёгкая модель** (TinyML, квантование + обрезка) обучается на нормальных паттернах трафика и энергопотребления.  
3. **Аномалия** определяется, когда отклонение от обученной модели превышает порог, учитывая как сетевые признаки, так и энерго‑сигналы.  
4. При обнаружении аномалии система может переключиться на более энергозатратный, но надёжный режим (например, включить дополнительный мониторинг или отправить данные в облако).

### Результаты авторов  
Авторский обзор показывает, что существующие методы (TinyML, квантование, обрезка) способны уменьшить модель до нескольких килобайт, но не дают гарантии надёжности и прозрачности. В статье не приводятся эмпирические данные по энерго‑осведомлённому подходу; это лишь концептуальная рамка и план исследований.

### Ограничения  
- Нет измерений на реальных IoT‑устройствах.  
- Не доказана эффективность энергопотребления как сигнала для всех типов атак.  
- Требуется дополнительный датчик энергопотребления (или точный мониторинг), что может увеличить стоимость и сложность устройства.  
- Возможны ложные срабатывания из‑за нормальных изменений нагрузки.

### Практическое применение  
1. **Сегментация сетевого трафика на роутере**  
   - *Встроить*: слой TinyML‑детектора в firmware маршрутизатора.  
   - *Что изменить*: добавить измеритель энергопотребления (например, INA219).  
   - *Ожидаемый эффект*: снижение задержки до <10 мс, экономия энергии на 15 % за счёт отключения неиспользуемых интерфейсов при подозрительной активности.  
   - *Ограничения*: требуется точный калибровочный набор данных, возможны ложные тревоги при пиковых нагрузках.  

2. **Обнаружение атак на микроконтроллере датчика**  
   - *Встроить*: оператор квантованной модели в RTOS‑пакете.  
   - *Что изменить*: добавить мониторинг энергопотребления через встроенный ADC.  
   - *Ожидаемый эффект*: раннее выявление DoS‑атак, которые повышают энергопотребление, без необходимости отправки трафика в облако.  
   - *Ограничения*: ограниченная память (≤64 КБ), возможна потеря точности при низкой частоте обновления метрик.  

3. **Периодический аудит безопасности в промышленном IoT**  
   - *Встроить*: runtime‑плагин, который периодически запускает TinyML‑детектор.  
   - *Что изменить*: добавить логирование энергопотребления в облачную панель.  
   - *Ожидаемый эффект*: возможность корреляции аномалий с физическими событиями (например, перегрев).  
   - *Ограничения*: требует постоянного питания, не подходит для батарейных устройств.  

### Применимость по направлениям  
| Направление | Да / Нет / Возможно / Неясно | Почему |
|-------------|-----------------------------|--------|
| Computer Vision | Нет | Требует больших моделей, не подходит для MCU. |
| LLM/NLP | Нет | Слишком ресурсоёмко для IoT. |
| Embedded/MCU | Возможно | TinyML‑модели помещаются, но требуется датчик энергии. |
| Mobile | Возможно | Мобильные NPU могут поддерживать TinyML, но энергопотребление уже контролируется ОС. |
| Robotics | Возможно | Энергопотребление может служить сигналом, но требуется дополнительный датчик. |
| CPU inference | Да | Малые модели легко инференсировать на ARM Cortex‑M. |
| GPU/NPU inference | Нет | GPU/NPU обычно недоступны на низкопотребляющих устройствах. |
| Training | Нет | Обучение требует больших ресурсов, лучше в облаке. |
| Memory | Да | Модели <64 КБ, подходит для SRAM. |
| Energy efficiency | Да | Основная цель, напрямую измеряется. |
| Architectures | Да | TinyML, квантование, обрезка – все применимо. |
| Audio/Speech | Нет | Не рассматривается в статье. |
| Time series | Да | Сетевой трафик и энергопотребление – временные ряды. |
| Generative AI | Нет | Слишком тяжёлый для IoT. |
| Reinforcement learning | Нет | Требует итераций, не подходит для ограниченных устройств. |
| Scientific ML | Нет | Не относится к задаче безопасности. |

### Эксперимент  
**Новый тест**:  
- **Baseline**: обычный TinyML‑детектор без учета энергии (только сетевой трафик).  
- **Изменение**: добавить измеритель энергопотребления и обучить модель на объединённом датасете.  
- **Датасет**: симуляция IoT‑устройства (C‑трафик + энергопотребление) с 3 типами атак (DoS, MITM, фишинг) и 5 нормальными сценариями.  
- **Метрики**: точность, F1‑score, задержка инференса, потребляемая энергия (мВт·ч).  
- **Критерий успеха**: улучшение F1‑score на ≥10 % при сохранении задержки <15 мс и увеличении энергопотребления <5 %.  

Если эксперимент покажет, что энергопотребление действительно повышает чувствительность к атакам без существенного увеличения нагрузки, то подход будет доказан для практики.

**Исходная аннотация (EN):**

The rapid expansion of Internet of Things (IoT) ecosystems has created an immediate need for intelligent security mechanisms that operate directly on devices, rather than relying solely on cloud-based analysis. Deploying artificial intelligence for network-based cyber threat detection offers lower latency, enhanced privacy, and reduced dependency, yet it also faces significant practical limitations. This paper examines the challenges of implementing reliable AI-based security detection on low-power IoT devices, such as microcontrollers, embedded sensors, and consumer-grade routers. Four interdependent challenge areas are analyzed: resource constraints, which limit model complexity through memory, computational, and power budgets; reliability and robustness, including model drift, false positive management, and adversarial manipulation of lightweight models; transparency and trust, stemming from the difficulty of explaining and auditing compressed models deployed in the field; and data governance, regarding the privacy implications of collecting behavioral telemetry from devices. The paper examines current approaches including TinyML, model quantization and pruning, behavioral anomaly detection, and energy-aware security policies and evaluates their maturity against reliability requirements arising from international AI governance frameworks. It concludes by outlining a research agenda for security mechanisms that treat energy consumption not merely as a constraint but also as a detection signal, positioning behavioral and energy-aware approaches as a promising direction for resource-constrained environments.
