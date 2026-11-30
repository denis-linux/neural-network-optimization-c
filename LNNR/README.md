# LNNR — история экспериментов ВКР

Архивы оригинальных исследований на C11. Версии сохранены отдельно, без изменения исходных данных. [Презентация ВКР (29 слайдов)](docs/LNNR_thesis_history.pptx).

| Эксперимент | Оригинал | Распакованная версия | Файлов |
|---|---|---|---:|
| cross_platform_thesis | [ZIP](archives/cross_platform_thesis.zip) | [Исходники и результаты](experiments/cross_platform_thesis/) | 34 |
| v2.0 | [ZIP](archives/v2.0.zip) | [Исходники и результаты](experiments/v2.0/) | 69 |
| v2.1 | [ZIP](archives/v2.1.zip) | [Исходники и результаты](experiments/v2.1/) | 331 |
| v2.3 | [ZIP](archives/v2.3.zip) | [Исходники и результаты](experiments/v2.3/) | 392 |
| v2.4 | [ZIP](archives/v2.4.zip) | [Исходники и результаты](experiments/v2.4/) | 398 |
| abc | [ZIP](archives/abc.zip) | [Исходники и результаты](experiments/abc/) | 9 |
| address_sweep | [ZIP](archives/address_sweep.zip) | [Исходники и результаты](experiments/address_sweep/) | 3 |
| aplusv | [ZIP](archives/aplusv.zip) | [Исходники и результаты](experiments/aplusv/) | 3 |
| bottleneck_v2 | [ZIP](archives/bottleneck_v2.zip) | [Исходники и результаты](experiments/bottleneck_v2/) | 23 |
| cmsis_chapter3 | [ZIP](archives/cmsis_chapter3.zip) | [Исходники и результаты](experiments/cmsis_chapter3/) | 14 |

Два входных ZIP CMSIS были побайтово одинаковыми: сохранён один. В cross_platform_thesis.zip находится также исходный документ ВКР. Все ZIP прошли CRC-проверку. Архивы и презентация сохранены побайтово, SHA256 в SHA256SUMS. Новые испытания производительности не проводились.

Вывод: экономия активаций на выбранных графах 14,29% и 25%; универсальное ускорение First Fit не подтверждено. Ранняя остановка сохраняла классы на проверенных входах, но накладные расходы не обеспечили ускорение всей сети.
