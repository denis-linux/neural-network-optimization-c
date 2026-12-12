# VKR Searcher
2026-12-12T12:47:03

Abstract-based analysis; hypotheses are unverified.
[('analyzed', 20), ('pending', 72)]

## [19/100] KTransformers-FineTune: Beyond Offload with Layout-Aware and Schedule-Optimized Heterogeneous MoE Fine-Tuning
https://arxiv.org/abs/2612.13730

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: проверить, как использование CPU в качестве активного участника при fine‑tuning MoE моделей может снизить требования к памяти GPU на целевых устройствах (Xeon E5‑2697 v4 + RTX 3050). Базовый метод – реализация простого offloading‑to‑co‑compute подхода, где часть вычислений перенесена на CPU, а данные перемещаются через PCIe. Метрики – throughput (токены/сек), потребление GPU‑VRAM, время обучения до заданного уровня точности. Эксперимент: сравнить традиционный offloading с предложенным co‑compute на небольшом MoE‑модели (≈10 B параметров) при контекстах 2 K токенов, используя INT8‑компрессию на CPU и FP16 на GPU.

**Исходная аннотация (EN):**

Fine-tuning trillion-parameter Mixture-of-Experts (MoE) models locally is essential for privacy-sensitive adaptation, but existing GPU-CPU offloading systems are bottlenecked by PCIe bandwidth and memory bloat in sparse MoE fine-tuning. We present KTransformers-FineTune (KT-FT), a heterogeneous fine-tuning system that replaces offloading with co-compute, turning the host CPU into an active participant in MoE execution. KT-FT combines a layout-aware memory engine with skew-tolerant scheduling to eliminate repacking overheads, sustain efficient CPU execution, and avoid out-of-memory failures at long context lengths. To further improve utility under tight GPU memory budgets, KT-FT introduces LoRA Experts, which use residual VRAM to accelerate convergence and improve final model quality. Across frontier MoE models, KT-FT delivers 4.0 to 16.1 times the fine-tuning throughput of prior offloading systems and scales to 128K-token contexts without OOMs. It also enables the fine-tuning of the 671B-parameter DeepSeek model with a 2K-token context in BF16 precision using merely 10 GB of GPU VRAM alongside the host CPU. As a drop-in backend for existing fine-tuning stacks, KT-FT has already seen adoption in open-source communities, small- and medium-sized enterprises, and foundation-model teams, making privacy-preserving adaptation of trillion-parameter MoE models practical and cost-effective.


## [19/100] Agentic Video Motion Editing with Point Tracks
https://arxiv.org/abs/2612.17336

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: проверить, улучшает ли использование кодирующего агента, который преобразует траектории точек из исходного видео в целевые траектории, точность и сохранение сцены при редактировании видео, по сравнению с традиционными инструкционными редакторами. Базовый метод – применение существующего агентского подхода к генерации точек и последующее редактирование видео с помощью модели video‑to‑video, условной на траекториях. Метрики – точность соответствия целевых траекторий (MSE), сохранение сцены (SSIM), пользовательское удовлетворение (опрос).

**Исходная аннотация (EN):**

Many video edits change what happens rather than how things look: a pass should reach another player, or a ball should knock down all ten pins. Such motion edits must change the actions and the events they cause while keeping the rest of the video intact. Yet existing instruction-based editors and video generation models struggle with these tasks. We present an agentic framework for text-driven video motion editing. First, a coding agent measures the motion of the source video as point tracks with vision tools and writes code that turns these source tracks into target tracks for the prompt. We then use a track-conditioned video-to-video model to generate the edited video. The target tracks specify where each tracked point moves, so the model follows the edit instead of inferring it from text. The unchanged tracks preserve the rest of the scene. Finally, a fresh session of the agent reviews the result and, if the user approves, revises the tracks. Experiments on edits to actions, interactions, and physical events show that our method improves edit accuracy and preservation compared with open video editors and commercial video generation models. Project page: https://agentic-video-motion-editing.github.io/


## [19/100] Steer-S1: Scaling World-Action Models via Steerability Pretraining
https://arxiv.org/abs/2612.15277

**Какую проблему решают авторы:** В статье рассматривается проблема эффективного управления роботами, где требуется сочетание высокого уровня понимания задач и точного выполнения действий, при этом ограничивая затраты на использование больших моделей языка и вычислительные ресурсы.

**Главная концепция простыми словами:** Главная идея – создать гибкую модель действий, которая может принимать указания от внешней модели языка и преобразовывать их в точные команды для робота, сохраняя при этом эффективность обучения и выполнения.

**Технический метод: вход, обработка, выход:** Вход: подсказки от внешней VLM (что делать, с каким объектом, как двигаться), данные о демонстрациях и траекториях. Обработка: предобучение модели Steer-S1 на корпусе SteerData с использованием Steerability Pretraining и Guidance Progress Modeling. Выход: последовательность точных действий, совместимых с роботом, и прогнозы будущих визуальных состояний.

**Результаты, заявленные авторами:** Авторы утверждают, что при масштабировании данных предобучения эффективность в downstream задачах повышается на 55 процентов, а в симуляции достигается 80.1 % успеха на RoboTwin 2.0 и превосходит конкурентов на RoboDojo, при этом используя более 96 % меньше токенов VLM и до 22 раз меньше времени на эпизод.

**Ограничения и неизвестное:** В аннотации не указано ограничений, однако упоминается, что модель всё ещё требует внешней VLM для указаний и что эффективность в реальном мире ограничена 85 % успеха на сложных задачах.

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В ВКР можно рассмотреть применение идеи снижения количества токенов внешней модели и ускорения выполнения, но без прямого переноса архитектуры Steer-S1.

**Практическое применение:** Сокращение использования внешних моделей языка и ускорение выполнения действий может быть полезно для устройств с ограниченными ресурсами, однако требуется адаптация к конкретным аппаратным ограничениям.

**Гипотеза и проверяемый эксперимент:** Гипотеза: интеграция подхода Steerability Pretraining с техникой планирования времени жизни тензоров и оптимизацией памяти может снизить потребление памяти и ускорить выполнение моделей на ограниченных устройствах. Базовый метод – предобучить модель на небольшом корпусе, затем применить First Fit и единый буфер для управления памятью. Метрики – время выполнения, потребление памяти, точность выполнения задач. Эксперимент: сравнить производительность модели с и без Steerability Pretraining на целевом оборудовании (Xeon E5‑2697 v4, RTX 3050).

**Исходная аннотация (EN):**

Robotic manipulation requires both task-level reasoning and precise, efficient action execution. Vision-language models (VLMs) provide strong task understanding and long-horizon reasoning, but using them for direct robot control is costly and imprecise. World-action models (WAMs) and vision-language-action models (VLAs) execute manipulation efficiently through learned action priors, yet struggle to generalize to novel tasks. We introduce Steer-S1, a steerable WAM that combines these strengths by using an external VLM to specify what to do, which object to interact with, and how to move. Steer-S1 translates this guidance into precise actions while retaining the efficiency of learned action priors. We enable this capability through Steerability Pretraining on our 6,500-hour SteerData corpus, which aligns heterogeneous robot demonstrations with subtask instructions, target boxes, and 2D end-effector trajectories. We further propose Guidance Progress Modeling (GPM), which jointly predicts actions and future visual states to capture scene dynamics and progress toward the guided objective. As pretraining data scales, downstream success rises by 55 percentage points with our approach versus 11 points with standard WAM pretraining. In simulation, Steer-S1 achieves 80.1% overall success on RoboTwin 2.0 (+13.8 points in randomized scenes via VLM guidance) and leads on RoboDojo while using over 96% fewer VLM tokens and up to 22times less wall-clock time per episode than direct VLM control. In real-world experiments, it performs fine manipulation independently and achieves over 85% success on complex reasoning and in-context learning tasks with VLM guidance.


## [19/100] Edit What Matters: Context-Aware Sparse Inference for Visual Editing
https://arxiv.org/abs/2612.16694

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: применить метод SLICE для ускорения локальных редактирований изображений на ограниченных устройствах, используя базовый метод – разреженную локальную инференцию без переобучения. Метрики: время выполнения, пропускная способность памяти, точность редактирования (сравнение с полным редактором).

**Исходная аннотация (EN):**

Pretrained image editors process every image token at every denoising step. As a result, a local edit costs as much as a full redraw. We present SLICE (Sparse Localized Inference for Context-Aware Editing), which runs the editor only on the tokens selected for an edit and their context, without retraining the editor or changing the number of steps. A single edit evaluation selects these tokens by comparing the predicted velocity with the velocity that would exactly reconstruct the source image, then discounting differences that would occur without an edit or are not spatially consistent. Since running the editor only on these tokens makes the predictions drift from those of the full editor, SLICE inserts occasional dense evaluations of all image tokens and treats each of them as a measurement of this drift. SLICE reuses the measured drift as a correction for the following sparse steps, and uses the same measurement with calibrated predictors to decide when to refresh the correction and how much source context to keep. On local edits, SLICE achieves 2.24times and 2.35times H100 speedups on Qwen-Image-Edit and FLUX.1 Kontext with competitive editing quality. The spatial savings of SLICE complement temporal caching, and combining the two reaches 4.37times on these edits. Since SLICE needs no retraining, sparse execution alone also applies to a four-step distilled editor and gives a further 1.66times on local edits.


## [19/100] TokenBrush: Feed-Forward Gaussian Avatar Stylization via Token Modulation
https://arxiv.org/abs/2612.13194

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: проверить, как токен‑модуляция, применяемая в TokenBrush, может быть использована для ускорения выполнения моделей машинного обучения на ограниченных устройствах. Базовый метод – внедрить токен‑модуль в существующую модель, измеряя время выполнения и потребление памяти. Метрики – время инференса, пропускная способность памяти, точность модели. Эксперимент не обещает конкретных результатов, но позволяет оценить влияние токен‑модуляции на эффективность.

**Исходная аннотация (EN):**

As photorealistic 3D Gaussian avatars become easy to obtain, there is a growing demand to present them in diverse artistic styles for games, film and telepresence. Most existing 3D style transfer methods match the low-level features of a single style image, often through time-consuming per-scene optimization, and therefore retexture the input rather than redraw it in the style. We present TokenBrush, a feed-forward model that redraws a 3D Gaussian avatar in a chosen artistic style in a single pass. To restyle an avatar without losing its identity, it uses token modulation: a pretrained 3D Gaussian tokenizer compresses the avatar into discrete content tokens that capture the person's geometry and appearance, and a learned style token modulates every decoder level to decode them into stylized Gaussians. With this design, a single model handles all its learned styles and supports strength control, style mixing and even per-region stylization, all without retraining. To supervise such redrawing, we build a generative data engine that uses image and video editing models to turn real avatars into over two thousand paired, largely view-consistent stylized samples. Compared with recent optimization-based and feed-forward methods, TokenBrush delivers substantially higher style fidelity and better identity preservation overall on unseen people in four artistic styles such as anime and oil painting, both in experiments and in a user study, and is far faster than the optimization-based ones, at under a second per style. Project page: https://visionary-laboratory.github.io/TokenBrush


## [19/100] Flow Model Post-Training as Representation Distribution Matching
https://arxiv.org/abs/2612.16508

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: применить FlowRDM к задачам оптимизации выполнения моделей на ограниченных устройствах, сравнив базовый метод (без post‑training) с FlowRDM, измеряя метрики пропускной способности и точности модели. Метрика: среднее время инференса и процент потери точности. Базовый метод: исходная модель без post‑training.

**Исходная аннотация (EN):**

Flow models are often post-trained with non-differentiable rewards. Most methods weight samples independently or move a group along one mean direction, ignoring the relations among samples. We propose FlowRDM, a unified framework that formulates flow-model post-training as representation distribution matching (RDM). It matches samples to their reward-weighted distribution in feature space, letting high-reward samples guide updates without reward gradients. In embodied control, it compares actions sampled at the same visited state. Across diverse tasks and base models in visual generation and embodied control, it matches or surpasses state-of-the-art methods. On SD3.5-Medium and FLUX.1-dev, it raises total reward by 59.7% and 14.1% over the respective base models, outperforming DiffusionART and DiffusionNFT on total reward and two reward models excluded from training. Post-trained on simulated videos alone, Cosmos3-Super and Cosmos3-Nano score 67.8 and 63.7 on Physics-IQ Verified. In closed-loop driving, it improves the base policy's distance per at-fault event by 45.5%. In humanoid motion tracking from scratch, it surpasses FPO++ and Gaussian PPO on all seven motions with 33% fewer environment steps.


## [19/100] How to Train a Frontier LLM-based ASR Model
https://arxiv.org/abs/2612.15931

**Какую проблему решают авторы:** В статье рассматривается проблема эффективного обучения моделей распознавания речи, основанных на больших языковых моделях, с целью достижения лучшего качества распознавания.

**Главная концепция простыми словами:** Главная идея – построить систему ASR, где акустический энкодер обучается с помощью CTC, затем дообучается адаптером и декодером, а финальный декодер улучшает качество через RL.

**Технический метод: вход, обработка, выход:** Вход: аудиосигнал; обработка: CTC‑препроцессинг, обучение адаптера и языковой модели, RL‑постобучение; выход: текстовый транскрипт с минимальной ошибкой слова.

**Результаты, заявленные авторами:** Авторы заявляют, что их модель достигает state‑of‑the‑art производительности на английском ASR в классе 1 млрд параметров, а также предоставляют подробные аblation‑данные, показывающие влияние архитектурных и обучающих решений.

**Ограничения и неизвестное:** В аннотации не указано, как модель масштабируется на ограниченные устройства, не рассматриваются вопросы памяти, вычислительной нагрузки и энергоэффективности.

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В ВКР можно исследовать, как методы обучения, описанные в статье (CTC‑препроцессинг, SFT, RL), влияют на размер модели и требования к памяти, и как их адаптировать под ограниченные ресурсы.

**Практическое применение:** Методы обучения могут быть использованы для создания более компактных моделей ASR, которые легче оптимизировать для устройств с ограниченными ресурсами, но требуется дополнительная работа по компрессии и ускорению.

**Гипотеза и проверяемый эксперимент:** Гипотеза: применение CTC‑препроцессинга и RL‑постобучения к компактным акустическим энкодерам уменьшит размер модели и сохранит качество. Базовый метод – обучение небольшого энкодера с CTC, затем SFT и RL. Метрики – WER, размер модели, время инференса и потребление памяти. Эксперимент: сравнить модели с и без RL‑постобучения на ограниченных устройствах.

**Исходная аннотация (EN):**

Public Automatic Speech Recognition (ASR) leaderboards are dominated by systems that attach an acoustic encoder to a pre-trained large language model (LLM). These models' training stages mirror those of LLMs: pre-training, supervised fine-tuning (SFT), and reinforcement learning (RL). Yet progress in state-of-the-art (SoTA) ASR models is almost exclusively documented through technical reports that omit many training and ablation details, leaving it unclear which decisions drive frontier performance. To address this gap in the literature, we build one such system end to end: CTC pre-training of the acoustic encoder, SFT of an adapter and language model decoder, and RL post-training of the decoder with GRPO. At each stage, we ablate and sweep the design space, reporting which architecture and training choices improve or degrade word error rate. The resulting model achieves SoTA performance on English ASR among competing systems in the 1-billion-parameter class.


## [19/100] Causal Self Forcing: Causal Teachers Beat Bidirectional Teachers in Interactive Video Model Distillation
https://arxiv.org/abs/2611.38678

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: применить метод Causal Self Forcing (CSF) в рамках оптимизации выполнения ML‑моделей на ограниченных устройствах, сравнив его с традиционными методами distillation. Базовый метод – обучение студента‑модели с помощью CSF, где учитель‑diffusion‑forcing оценивает roll‑outs студента под сильно шумным контекстом. Метрики – время выполнения, потребление памяти, точность предсказаний. Эксперимент: обучить студента на небольшом датасете, измерить показатели на целевом устройстве (Xeon E5‑2697 v4) и сравнить с результатами, полученными при обычном Distribution Matching Distillation.

**Исходная аннотация (EN):**

Current few-step autoregressive video world models are predominantly distilled with Distribution Matching Distillation (DMD) from bidirectional teachers, which are architecturally mismatched with their causal students. Causal teachers avoid this mismatch, yet they have so far yielded weaker students. This gap is commonly attributed to the teacher's own poor sampling: errors accumulate over multi-step autoregressive generation and are thought to propagate from the teacher to the student. We challenge this belief with a simple observation: in DMD, the causal teacher never generates videos itself; it only scores student rollouts. Whereas sampling on clean context accumulates errors, scoring does not have to: such error propagation can be substantially mitigated if the teacher avoids scoring student rollouts under a clean yet drifted context. Motivated by this insight, we propose Causal Self Forcing (CSF), which lets a Diffusion-Forcing (DF) teacher score on-policy student rollouts under a heavily noised history context, where rollout errors are largely masked rather than propagated. Built on Wan2.2-5B, our few-step CSF student outperforms strictly matched distillation baselines with either bidirectional or causal teachers, and surpasses its own multi-step teacher. In minute-long generation, its advantage widens further, and it even matches or exceeds substantially larger world models.


## [19/100] Video and World Models Should Understand the Arrow of Time, but Can Secretly Cheat with Compression Artifacts Instead
https://arxiv.org/abs/2612.17284

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: проверить, влияет ли удаление артефактов видеокодека на эффективность модели, используемой в ВКР. Базовый метод: применить существующую модель машинного обучения, обученную на видео, и сравнить её производительность на оригинальных и «codec‑free» видео. Метрики: точность классификации, время инференса, потребление памяти. Ожидается, что без артефактов модель будет более устойчивой к шуму, но точность может снизиться. Эксперимент: провести оценку на наборе видео, где артефакты искусственно удалены, и сравнить результаты с исходными данными.

**Исходная аннотация (EN):**

Telling whether a video plays forward or backward, the Arrow of Time (AoT), is a natural test of temporal understanding in video and world models. We revisit evaluations of AoT and reveal that asymmetric video codec artifacts persist in videos and their embeddings, providing shortcuts to solving the AoT. To investigate reliance on these cues, we introduce two complementary approaches: COCOCHAOS measures sensitivity to video codec information, and AoT Codec-Free evaluates performance when video codec cues are unavailable. Using two common evaluation paradigms, probing and violation of expectation, we find that AoT assessment is sensitive to video codec artifacts, suggesting that some performance previously attributed to semantic AoT understanding may instead arise from video codec shortcuts. Code is available at https://github.com/gmum/aot-cheat.


## [19/100] Preserving Task Principles in Recursive Self-Play
https://arxiv.org/abs/2612.14114

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

Task-generating recursive self-play enables language models to improve through iterative task generation and learning. However, its learning objective primarily focuses on performance over evolving curricula, without explicitly accounting for continued adherence to the principles governing valid reasoning and behavior. Models can improve overall task performance while becoming less reliable at following task principles they previously followed, a phenomenon we call principle forgetting. We operationalize adherence to these principles as Constraint Fidelity, covering Protocol, Grounding, and Representation. We propose Retention-Guided Self-Play (RGSP), a framework in which a Questioner generates reference tasks, a verification step validates candidate task-response pairs, and only tasks solvable by the current Solver are admitted into a dynamically refreshed reference bank. RGSP combines reference negative log-likelihood (NLL) with gradient projection to constrain learning updates that conflict with retained references. We evaluate RGSP on API-Bank, ZebraLogic, MATH, and DeepMath using Qwen and Gemma models. Results show improvements over Skill Self-Play across the evaluated domains. RGSP gains 4.61 percentage points on Qwen API-Bank and improves call-stage protocol adherence on BFCL. These findings highlight the importance of accounting for principle adherence alongside capability acquisition in recursive self-improvement.


## [19/100] EffiMem: Efficient Multimodal Agent Memory through Joint Fidelity and Cache Optimization
https://arxiv.org/abs/2612.08451

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** Гипотеза: применить совместную оптимизацию памяти и кэш‑сознательного исполнения, как в EffiMem, к задачам оптимизации ML‑моделей на ограниченных устройствах. Базовый метод – фиксированный контроллер памяти, который выбирает уровень сжатия и границы перезаписи на основе предсказанного потерь решения и стоимости обслуживания. Метрики – время выполнения, потребление памяти, точность модели. Эксперимент: сравнить базовый контроллер с контроллером, использующим совместную оптимизацию, на наборе задач классификации и регрессии, измеряя экономию времени и памяти при сохранении точности.

**Исходная аннотация (EN):**

Multimodal agents rely on historical visual observations to support long-horizon decisions, yet retaining such evidence incurs growing context, key-value (KV) cache, and execution costs. Effective memory management must preserve decision-relevant information at appropriate fidelity while accounting for the cost of updating cached history. We introduce EffiMem, a framework that integrates compression-conditioned visual adaptation, loss-guided memory allocation, and cache-aware execution. EffiMem supports multiple historical representation levels, jointly optimizes memory fidelity and rewrite boundaries according to predicted decision loss and serving cost, and consolidates memory updates through shared suffix reconstruction. Across AndroTMem-Bench and MMLongBench-Doc, our fixed-batch memory controller matches or improves upon performance using the full history while reducing execution time by 61-87%, with additional savings in resident KV usage and uncached computation. Joint planning further reduces historical memory tokens by 50.2% and uncached computation by 57.1% relative to fixed-batch control, with comparable GUI completion. Our results establish that jointly optimizing memory fidelity and cache-aware execution is an effective approach to reducing the cost of long-horizon multimodal agents while preserving task performance.


## [19/100] OmniDiMM: Bridging 1D, 2D, and 3D with Any-to-Any Multimodal Modeling
https://arxiv.org/abs/2612.09231

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

The physical world is spatially three-dimensional, yet existing large-scale multimodal models are often built mostly around 1D, 2D and 2.5D modalities. To move toward a more complete and actionable understanding of physical reality, methods that natively model and generate across 1D, 2D, and 3D modalities are desirable. We present OmniDiMM, an any-to-any foundation model trained on diverse 3D including meshes, Gaussian splats, voxels, and NeRFs; 2D such as images; and 1D modalities like text. We develop tokenizers for diverse 3D modalities, such as triplanes of NeRF weights, UDFs, and 3DGS, that convert them into discrete tokens, which enables multimodal masked modeling for joint training. Out of the box, OmniDiMM can directly perform standard tasks such as novel-view image synthesis and 3D generation from images, where it matches or outperforms existing specialized methods. As an any-to-any model, it can also convert between different 3D representations, such as NeRF weights and UDFs, and generate various 3D modalities from 2D inputs, including DINOv2 features and surface normals. Joint training across 3D modalities also leads to improved transfer performance on downstream tasks such as grasping, classification, and object pose prediction. We scale to 1T tokens across 1M objects and a 1B-parameter model. Pretrained models, training code, and the multimodal dataset are available on the project page at https://omnidimm.epfl.ch/


## [0/100] Rethinking Search Agents Beyond Weights: Harness Evolution via Recursive Self-Improvement
https://arxiv.org/abs/2612.15230

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

A search agent's open-web capabilities depend not only on model weights but also on its harness, motivating test-time Harness Recursive Self-Improvement (Harness RSI). However, applying existing methods to open-web search presents challenges in verification, attribution, and editing: silent retrieval failures and noisy judge scores undermine verification, coupled layers without a causal ordering complicate failure attribution, and long, noisy execution trajectories make edit effects difficult to predict. We introduce SearchEvo, comprising two components: (1) a seven-layer decomposition that separates three Locked Evaluation Layers (sandbox, zero-cache gateway, and judge) from four causally ordered Evolvable Execution Layers (retrieval tools, evidence memory, loop control, and research planning); and (2) an evolution loop restricted to practice tasks that performs bottom-up diagnosis from judge-independent execution signals, applies ledger-guided single-layer edits, and filters candidates via a three-state acceptance gate. We evaluate SearchEvo on DRACO, ResearchRubrics, BrowseComp, and WideSearch using frozen DeepSeek-V4.1-Flash-1017, Qwen3.8-27B, and Qwen3.5-9B backbones. SearchEvo outperforms six external harnesses across model scales, improving DRACO scores by up to 10.1 points over the strongest external baseline, reducing tool calls by a factor of up to 6.9, and lowering end-to-end cost by up to 57%. Under uncapped evolution, DeepSeek-V4.1-Flash-1017 reaches 82.4 on ResearchRubrics and 88.3% accuracy on the full BrowseComp benchmark. These gains also generalize to unseen tasks. Harnesses evolved solely on the DRACO practice set transfer unchanged to ResearchRubrics, yielding zero-shot gains of up to 15.9 points.


## [0/100] Planopolis: From a Single Layout to a Realistic 3D Urban World
https://arxiv.org/abs/2612.16851

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

Generating realistic 3D urban scenes from top-down layouts remains challenging, as existing approaches struggle to produce detailed geometry while faithfully preserving the input layout. Moreover, realistic appearance generation benefits from semantic guidance that is not readily available for newly generated geometry. We introduce Planopolis, a framework that generates detailed semantic urban meshes directly from semantic and height maps. Building upon a pretrained 3D generative model, we propose Cascaded Semantic Conditioning, which progressively integrates semantic conditioning and decoding across generation stages. Height-aware semantic distribution lifting guides sparse structure generation, while predicted voxel semantics guide shape generation and subsequent face semantic decoding. The resulting semantic meshes provide spatially aligned depth and semantic conditions for video diffusion, enabling realistic appearance generation along camera trajectories with flexible text-driven control. Extensive experiments across diverse urban layouts demonstrate that Planopolis achieves state-of-the-art layout adherence and structural coherence while producing realistic and semantically faithful urban appearances.


## [0/100] JARVIS-Bench: Benchmarking Personal Intelligence Agents on Long-Horizon Real-User Daily Traces
https://arxiv.org/abs/2611.40844

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

Personal intelligence agents aim to support users across daily-life tasks by learning their preferences, routines, needs, and emotional states from long-term interaction. They are expected to anticipate user needs, surface help proactively, and infer preferences a user has never explicitly articulated. Existing benchmarks for LLM personalization lack real user data spanning extended periods across various domains in real-world agentic settings, and typically reduce personalization to simplified tasks such as recommendation and fact retrieval. We introduce JARVIS-Bench, a new benchmark for evaluating personal intelligence agents, curated from real users' daily traces and augmented with synthetic trajectory expansions grounded in implicit-preference insights from surveys and structured personas. Specifically, JARVIS-Bench is built from participants who contributed 28 to 44 days of multimodal self-tracking logs, structured personas, and a 100-question implicit-preference survey spanning eight domains. JARVIS-Bench supports four downstream task surfaces: Implicit Preference Reasoning, Proactive Help Prediction, Emotion-Aware Modeling, and Cross-Domain Transfer, all consumed through a single uniform event iterator and evaluation pipeline with long-horizon user memory. We benchmark 54 LLMs from 11 model families (e.g., GPT, Claude, Gemini, Qwen, Grok) across a five-condition input ladder, ranging from no memory to lifelong memory. Results show that memory and model scaling improve personalization, yet current frontier models remain far from robust personal intelligence within the population covered by our dataset.


## [0/100] Towards Trustworthy Change Captioning: A Semantic-Guided Framework for Hallucination Suppression in Remote Sensing Images
https://arxiv.org/abs/2612.16118

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

Remote sensing image change captioning (RSICC) aims to describe bi-temporal changes with natural language, but its reliability is often compromised by object hallucination and insufficient direction-aware modeling. Existing methods may generate visually plausible but non-existent entities due to ambiguous overhead imagery, while symmetric change operators provide limited cues for distinguishing appeared from disappeared objects. To address these issues, we propose TrustCC, a reliability-oriented framework that enhances semantic grounding and asymmetric change perception for trustworthy change captioning. Specifically, TrustCC mines scene-level semantic priors from bi-temporal images via a vision-language foundation model (VLM) and grounds them into visual features to alleviate semantic ambiguity. It further introduces a semantic-guided asymmetric change perception operator that decomposes temporal differences into "addition" and "removal" streams for more explicit transition modeling. A visual-semantic fusion decoder then adaptively integrates cross-modal contexts for caption generation. Crucially, we adapt Caption Hallucination Assessment with Image Relevance (CHAIR) to the RSICC evaluation protocol for reference-based object hallucination assessment, complementing conventional captioning metrics. Extensive experiments on LEVIR-CC and WHU-CDC demonstrate that TrustCC achieves competitive scores of 79.79 and 88.91 on the unified captioning metric S_m^*, while reducing instance-level CHAIR_i to 8.72% and 10.87%, respectively. Code and weights will be available at https://github.com/zxXie-Air/TrustCC after a possible publication.


## [0/100] Real-Time VLAs with World Model Foresight
https://arxiv.org/abs/2612.17132

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

The high inference latency of vision-language-action (VLA) policies remains a major obstacle to real-time robot control. Asynchronous action chunking overlaps VLA inference with robot execution, but each new chunk is still planned from a stale visual observation, causing observation-execution misalignment. We propose WM4VLA, a real-time VLA inference framework that mitigates this misalignment by forecasting the execution-time observation. WM4VLA follows an execution-aligned schedule that coordinates ongoing robot execution with sequential world-model forecasting and VLA inference. As the robot executes committed actions, the world model first forecasts the execution-time observation, and the VLA then plans the next chunk from that forecast. Because forecasting precedes VLA inference, every millisecond of world-model latency extends the required forecast horizon, tightly coupling forecasting accuracy and speed. WM4VLA addresses this coupling through two key designs, namely a horizon-conditioned world model that learns action-conditioned dynamics and directly forecasts the observation at the scheduled horizon without generating intermediate frames, and an end-to-end acceleration scheme that reduces latency from 4.18 s to 31.3 ms on a single consumer-grade NVIDIA RTX 4090 GPU. To evaluate WM4VLA, we conduct challenging experiments in simulation on Kinetix and Meta-World, and on a real-world dynamic conveyor-picking task. Our method outperforms real-time asynchronous VLA baselines both without and with policy retraining, demonstrating the feasibility of world-model foresight for high-fidelity real-time control.


## [0/100] Machine-Checked Computational Group Theory in Lean 4: Operational Schreier-Sims Stabilizer Chains, BSGS Sifting, and Backtrack Ordered Partitions
https://arxiv.org/abs/2609.38492

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

We present gap-lean4-port (Phase 1-2, codebase release v0.2.0), a machine-checked formalization of operational discrete algebra and permutation group algorithms in Lean 4 (v4.28.0) and Mathlib (v4.28.0). While modern proof assistants contain rich abstract algebraic hierarchies, executable algorithms used in computer algebra systems, including Charles Sims' Schreier-Sims stabilizer chains, inverse transversal lookup tables, and partition-backtrack cell refinement, remain largely unformalized in dependent type theory. We formalize the operational core of six GAP modules (lib/stbc.gi, lib/partitio.gi, lib/zmodnze.gi, lib/zmodnz.gi, src/permutat.cc, and the finite simple group Atlas), establishing 100 machine-checked theorems (41 across four GAP library modules, 21 in the permutation kernel, and 38 in the Atlas module) with zero sorry placeholders and zero custom axioms beyond Lean 4's standard foundations (propext, Classical.choice, Quot.sound). Specifically, we verify: (1) stabilizer level structures (StabLevel, StabChain) and incremental transversal extension invariance (extendSchreierPoint_invariant); (2) Schreier sifting (siftOneLevel, siftFull), pointwise base fixation (siftFull_fixes_all_basePoints), and sound-and-complete BSGS membership testing (membershipTestKnownBase_iff_mem); (3) ordered partition refinement (splitCellByPred) with disjointness, membership exactness, and length conservation; (4) cyclotomic residue extensions (ZmodnZepsObj) with exact cardinality n^m (card_eq); (5) constructive Extended Euclidean Bezout inverses (inverseOpExec) over Z/nZ; and (6) array-backed permutations (GapPerm) together with verified factorizations of all 26 sporadic simple groups.


## [0/100] GoodCodeBench: Evaluating Repository-Level Maintainability Agents from Real Code Reviews
https://arxiv.org/abs/2612.07307

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

LLMs increasingly write production code, yet most benchmarks only check expected test outputs. Selected on test pass rates, models grow strong at passing tests while code maintainability goes unmeasured. In real pull requests, reviewers ask authors to decouple modules, clean up APIs, simplify logic, or remove duplicate code on branches where tests already pass. We present GoodCodeBench, a benchmark of 100 code-review tasks across 91 GitHub repositories, 13 languages, and 7 offline Docker lanes spanning modularity, API design, duplication, complexity, testability, and readability. In offline containers without later Git history, agents edit code to address the review. Patches that compile and pass existing tests are graded by three LLM judges from distinct model families (given downstream callers and the human merged fix to check completeness while allowing alternative designs) and static complexity and duplication checks. Across 13 models (1,300 runs), 90.2% of patches compile and keep existing tests passing. Yet keeping tests green does not resolve the review: 51.5% of test-passing patches fail maintainability review due to partial migrations, thin wrappers, or silent bugs on untested paths. Only 43.8% of runs earn unanimous three-judge approval, led by Claude Fable 5.2 (72%) and GPT-6.1 Terra (71%), while open-weight Kimi-K3 hits 38% and models keeping tests green on over 95% of tasks score as low as 26%.


## [0/100] B-MEM: Belief-Grounded Procedural Knowledge Use for LLM Agents
https://arxiv.org/abs/2612.16400

**Какую проблему решают авторы:** В аннотации не указано

**Главная концепция простыми словами:** В аннотации не указано

**Технический метод: вход, обработка, выход:** В аннотации не указано

**Результаты, заявленные авторами:** В аннотации не указано

**Ограничения и неизвестное:** В аннотации не указано

**Дословная цитата из аннотации, подтверждающая связь с ВКР; пустая строка если связи нет:** Не установлено.

**Что улучшить в ВКР:** В аннотации не указано

**Практическое применение:** В аннотации не указано

**Гипотеза и проверяемый эксперимент:** В аннотации не указано

**Исходная аннотация (EN):**

LLM agents can act more reliably and efficiently by reusing procedural knowledge from past experience or expert demonstrations. This knowledge is distilled into skills and retrieved at inference time to guide task execution. However, directly adding retrieved skills to the context, as in conventional RAG, can lead agents to follow unnecessary or infeasible procedures. We introduce B-MEM, to our knowledge the first framework that grounds skill use in an explicit belief state. B-MEM maintains a natural-language belief about the environment and task progress, inferred from past actions and observations, and uses it to assess each retrieved skill's applicability and utility and to adapt its useful content into execution guidance. As an inference framework, B-MEM achieves the highest success rates among the compared methods on ALFWorld and WebShop while using the fewest environment steps on average. When used to train agents through reinforcement learning, B-MEM achieves state-of-the-art performance, reaching an average success rate of 98.8\% on ALFWorld and a score of 90.3 on WebShop. Integrated into a production-grade CLI agent, B-MEM also improves performance on SkillsBench with skills retrieved in the wild. These findings suggest that grounding skill adaptation in an explicit belief state enables agents to use skills more reliably.

