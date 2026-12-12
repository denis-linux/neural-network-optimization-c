#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"
ROOT="$HOME/vkr-searcher"
mkdir -p "$ROOT"
chmod 700 "$ROOT"
install -m 700 "$(dirname "$0")/research.py" "$ROOT/research.py"
install -m 700 "$(dirname "$0")/publish_reports.py" "$ROOT/publish_reports.py"
install -m 700 "$(dirname "$0")/reviewer.py" "$ROOT/reviewer.py"
python3 -m py_compile "$ROOT/research.py" "$ROOT/publish_reports.py" "$ROOT/reviewer.py"
command -v gigacode >/dev/null
if [ ! -s "$ROOT/vkr.txt" ]; then
cat > "$ROOT/vkr.txt" <<'EOF'
Тема: Оптимизация выполнения моделей машинного обучения для устройств с ограниченными ресурсами.
Цель: разработка и экспериментальное обоснование комплексной методики оптимизации.
LNNR: планирование времени жизни тензоров, First Fit, единый буфер, эквивалентное исполнение графа.
Исключение избыточных вычислений: ранняя классификация, накладные расходы проверок.
Числовое представление: INT8, INT32, FP32, зависимость эффективности от компиляции.
CPU: SIMD, Machine Word, пропускная способность памяти, синхронизация потоков.
Распределенное обучение: параллельные процессы, компромисс скорости и качества.
Компактные архитектуры: N-граммы, ELM, разреженный индекс, упаковка, вытеснение, выбор глубины.
Локальная адаптация: целочисленное обучение; компенсация ограниченной емкости не доказана.
Открытые вопросы: сквозная эффективность единой системы, перенос на ограниченные устройства, сохранение качества, устранение накладных расходов.
EOF
fi
echo "Installed: $ROOT"
echo "Edit $ROOT/vkr.txt to supply additional thesis context."
