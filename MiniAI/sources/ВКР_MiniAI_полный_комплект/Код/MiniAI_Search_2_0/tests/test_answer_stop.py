#!/usr/bin/env python3
"""Compare complete answer semantics: reference full vs certified stop.
These cases are adversarial for the group certificate; not an accuracy estimate.
"""
from pathlib import Path
import random
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BIN = Path(sys.argv[1]).resolve() if len(sys.argv)>1 else ROOT / "mini_search"
ORIGINAL = (ROOT / "data/knowledge.tsv").read_text(encoding="utf-8")
QA = ROOT / "tests/qa.tsv"


def ask(q, engine, data=None):
    cmd = [str(BIN), "--engine", engine, "--ask", q, "--quiet"]
    if data:
        cmd.extend(["--data", str(data)])
    p = subprocess.run(cmd, cwd=ROOT, text=True, capture_output=True)
    assert p.returncode == 0, (q, engine, p.stderr)
    return p.stdout.strip()


queries = [line.split("\t")[0] for line in QA.read_text(encoding="utf-8").splitlines()
           if line and not line.startswith("#")]
random.seed(20261107)
for _ in range(180):
    words = random.sample("тариф цена связь интернет гб минуты план батарея сменить стоимость рублей".split(),
                          random.randint(1, 5))
    queries.append(" ".join(words))

checks = 0
for q in queries:
    a, b = ask(q, "full"), ask(q, "stop")
    assert a == b, ("base", q, a, b)
    checks += 1

with tempfile.TemporaryDirectory() as td:
    file = Path(td) / "knowledge.tsv"
    price = [x for x in ORIGINAL.splitlines() if x.startswith("plan_price\t")][0]
    id_, terms, answer = price.split("\t")

    # 350 identical answers should be collapsed only as a proof of uniqueness.
    extra = "\n".join(f"copy_{i}\t{terms}\t{answer}" for i in range(350))
    file.write_text(ORIGINAL.rstrip() + "\n" + extra + "\n", encoding="utf-8")
    assert ask("тариф цена", "full", file) == answer
    assert ask("тариф цена", "stop", file) == answer
    checks += 2
    p = subprocess.run([str(BIN), "--data", str(file), "--stats", "--engine", "stop",
                        "--ask", "тариф цена", "--quiet"],
                       cwd=ROOT, text=True, capture_output=True)
    assert "early=1" in p.stderr, p.stderr
    checks += 1

    # Same number, different unit/period is a DIFFERENT answer.
    file.write_text(ORIGINAL.rstrip() + "\n" + extra +
                    "\nconflict\t" + terms + "\tТариф «Комфорт» стоит 450 рублей в год.\n",
                    encoding="utf-8")
    a, b = ask("тариф цена", "full", file), ask("тариф цена", "stop", file)
    assert a == b and "Не нашёл" in a, (a, b)
    checks += 1

    # One anchor matches, but no fact has all required conditions.
    file.write_text("a\talpha one\tОдин.\n"
                    "b\talpha two\tОдин.\n", encoding="utf-8")
    for q in ("alpha one two", "alpha three", "alpha one", "alpha two"):
        a, b = ask(q, "full", file), ask(q, "stop", file)
        assert a == b, (q, a, b)
        if q in ("alpha one two", "alpha three"):
            assert "Не нашёл" in a, (q, a)
        checks += 1

    # Fuzzy stage must never silently change the answer.
    file.write_text(ORIGINAL, encoding="utf-8")
    for q in ("тариф стоимостть", "гигабайтт", "стоимостт тарифа", "что такое физика"):
        a, b = ask(q, "full", file), ask(q, "stop", file)
        assert a == b, (q, a, b)
        checks += 1

print(f"Answer-aware FULL vs STOP: {checks}/{checks} identical responses")
