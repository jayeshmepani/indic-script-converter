import json
from pathlib import Path

from lipimala import surprisal_perplexity
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('surprisal-perplexity.json').read_text()):
        r = surprisal_perplexity(c['p'])
        assert r['surprisalBits'] == pytest.approx(c['s'], abs=1e-12, nan_ok=False)
        if c['value'] is None:
            assert r['value'] is None
            assert r['reason'] == c['reason']
        else:
            assert r['value'] == pytest.approx(c['value'], rel=1e-12)
    for bad in ([-1], [1.1], [True], [float('nan')], [float('inf')]):
        with pytest.raises(ValueError):
            surprisal_perplexity(bad)
