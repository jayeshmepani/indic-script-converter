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


if __name__ == "__main__":
    fixture = (
        Path(__file__).resolve().parents[1] / "shared/tests/fixtures/metrics/g2.json"
    )
    cases = json.loads(fixture.read_text())
    if cases[8:] != generate():
        raise SystemExit("Generated G² reference values differ from the fixture")
    print("48 additional G² reference cases match")
