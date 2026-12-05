"""Recreate the additional G² fixture values using Decimal, not the implementation."""

import json
import random
from decimal import Decimal, localcontext
from pathlib import Path


def generate():
    rng = random.Random(948271)
    cases = []
    for i in range(48):
        if i < 24:
            a, b = rng.randrange(500000, 15000000), rng.randrange(500000, 15000000)
            c, d = a + rng.randrange(-9, 10), b + rng.randrange(-9, 10)
        else:
            a, b = rng.randrange(1, 1000), rng.randrange(1, 10000000)
            c, d = rng.randrange(1, 10000), rng.randrange(1, 30000000)
        counts = [a, b, c, d]
        total = sum(counts)
        rows, cols = [a + b, c + d], [a + c, b + d]
        with localcontext() as ctx:
            ctx.prec = 90
            n = Decimal(total)
            value = float(
                2
                * sum(
                    Decimal(o)
                    * (
                        Decimal(o) / (Decimal(rows[j // 2]) * Decimal(cols[j % 2]) / n)
                    ).ln()
                    for j, o in enumerate(counts)
                    if o
                )
            )
        cases.append(
            {
                "name": ("near-reference-" if i < 24 else "uneven-reference-") + str(i),
                "counts": counts,
                "value": value,
                "degenerate": False,
            }
        )
    return cases


def generate_large():
    rng = random.Random(4957)
    cases = []
    for i in range(48):
        a = rng.randrange(10**13, 10**15)
        b = rng.randrange(10**13, 10**15)
        c = a + rng.randrange(-20, 21)
        d = b + rng.randrange(-20, 21)
        counts = [a, b, c, d]
        rows, cols = [a + b, c + d], [a + c, b + d]
        with localcontext() as ctx:
            ctx.prec = 100
            total = Decimal(sum(counts))
            value = float(
                2
                * sum(
                    Decimal(o)
                    * (
                        Decimal(o)
                        / (Decimal(rows[j // 2]) * Decimal(cols[j % 2]) / total)
                    ).ln()
                    for j, o in enumerate(counts)
                    if o
                )
            )
        cases.append(
            {
                "name": "large-near-reference-" + str(i),
                "counts": counts,
                "value": value,
                "degenerate": False,
            }
        )
    return cases


if __name__ == "__main__":
    fixture = (
        Path(__file__).resolve().parents[1] / "shared/tests/fixtures/metrics/g2.json"
    )
    cases = json.loads(fixture.read_text())
    if cases[8:56] != generate():
        raise SystemExit("Generated G² reference values differ from the fixture")
    if cases[63:] != generate_large():
        raise SystemExit("Generated large-table references differ from the fixture")
    print("96 additional G² reference cases match")
