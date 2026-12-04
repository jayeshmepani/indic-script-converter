import json
from pathlib import Path

from lipimala import inspect_scalar_frequencies
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('scalar-frequencies.json').read_text()):
        result = inspect_scalar_frequencies(c['text'])
        assert result['original'] == c['text']
        assert result['status'] == 'observed'
        assert result['frequencies'] == c['frequencies']
        assert result['scalarCount'] == sum(item['count'] for item in c['frequencies'])
    assert inspect_scalar_frequencies('\ud800')['status'] == 'unavailable'
    assert inspect_scalar_frequencies('\ud800')['frequencies'] is None
    with pytest.raises(TypeError):
        inspect_scalar_frequencies(None)
