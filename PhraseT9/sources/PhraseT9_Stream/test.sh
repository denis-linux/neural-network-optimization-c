#!/bin/sh
set -eu
bin=$PWD/phrase_t9
tmp=$(mktemp -d "$PWD/.phrase-test.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
printf 'СТАРТ синий. Старт, красный. Старт СИНИЙ. Синий ёж. ЁЖ ушёл' > data.txt
check() {
    got=$("$bin" "$1" "$2" | head -1)
    [ "$got" = "$3" ] || { echo "Ожидалось: $3; получено: $got" >&2; exit 1; }
}
check СТАРТ 1 'старт → синий'
check Старт 6 'старт → синий → ёж → ушёл'
check ЁЖ 1 'ёж → ушёл'
check нету 1 'Такого слова нет в data.txt.'
printf 'А б. А в. Б а… Чай\nОстывает' > data.txt
check А 4 'а → б → а → б → а'
check Чай 2 'чай'
check а 1 'а → б'
"$bin" в 1 | grep -Fx 'В базе нет продолжения.' >/dev/null
printf 'а\n\n' | "$bin" | grep -F 'а → б → а' >/dev/null
if "$bin" 'два слова' >/dev/null; then exit 1; fi
if "$bin" а 0 >/dev/null 2>&1; then exit 1; fi
printf 'А б. В г.' > data.txt
expected=$(printf 'а → б.\nв → г.\nа → б.')
actual=$("$bin" --continuous а | head -n 3)
[ "$actual" = "$expected" ]
printf 'А а.' > data.txt
[ "$("$bin" а 1500 | wc -w)" -eq 3001 ]
: > data.txt
if "$bin" а >/dev/null 2>&1; then exit 1; fi
echo 'Тесты пройдены.'
