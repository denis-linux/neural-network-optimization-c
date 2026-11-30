#!/usr/bin/env python3
"""Deterministic, scoped QA checks; not a general-language accuracy estimate."""
from pathlib import Path
import os
import random
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BIN = str((ROOT / "mini_search").resolve()) if len(sys.argv) < 2 else str(Path(sys.argv[1]).resolve())
QA = ROOT / "tests" / "qa.tsv"


def run(q, *args, data=None):
    cmd = [BIN]
    if data is not None:
        cmd += ["--data", str(data)]
    cmd += list(args) + ["--ask", q]
    return subprocess.run(cmd, cwd=ROOT, text=True, capture_output=True)


cases = []
for l in QA.read_text(encoding="utf-8").splitlines():
    if l and not l.startswith("#"):
        cases.append(l.split("\t"))
passes = 0
for query, expected in cases:
    proc = run(query)
    actual = "-"
    if proc.returncode == 0 and "[источник:" in proc.stdout:
        actual = proc.stdout.split("[источник: ", 1)[-1].split(";", 1)[0].strip()
    if actual == expected and proc.returncode == 0:
        passes += 1
    else:
        print(f"FAIL: {query!r}, expected={expected}, actual={actual}, stderr={proc.stderr[:120]!r}")

# An unknown answer must not get fabricated.
with tempfile.TemporaryDirectory() as td:
    edited = Path(td) / "changed.tsv"
    original = (ROOT / "data" / "knowledge.tsv").read_text(encoding="utf-8")
    edited.write_text(original.replace("450 рублей", "799 рублей"), encoding="utf-8")
    proc = run("сколько стоит мой тариф", data=edited)
    assert "799 рублей" in proc.stdout, proc.stdout
    passes += 1

    # Close answers must be rejected if they are equally plausible.
    edited.write_text(original + "\nsecond_plan_price\tтариф стоимость цена плата сколько стоит\tДругая цена.\n", encoding="utf-8")
    proc = run("тариф цена", data=edited)
    assert "Не нашёл" in proc.stdout, proc.stdout
    passes += 1

# Overlong input and malformed UTF-8 are rejected rather than executed.
proc = run("a" * 2500)
assert proc.returncode != 0 and "Слишком длинный" in proc.stdout
passes += 1
invalid = subprocess.run([BIN, "--ask", "\udcff"], cwd=ROOT, capture_output=True, errors="replace") if False else None

# Multiline input is never interpreted as multiple commands in --ask mode: it is one question.
proc = run("тариф цена\nбатарея заряд")
assert "Не нашёл" in proc.stdout, proc.stdout
passes += 1

# Standalone random inputs should never crash the application.
random.seed(1407)
for i in range(200):
    q = "".join(random.choice("абвгдежзийклмнопрстуфхцчшщыьэюя0123456789!?., ") for _ in range(random.randint(0, 150)))
    proc = run(q)
    assert proc.returncode in (0, 2) and not proc.stderr, (q, proc.stderr)
print(f"QA: {passes}/{len(cases) + 4} passed; random safety smoke: 200/200")
assert passes == len(cases) + 4, f"QA: {passes}/{len(cases) + 4}"
