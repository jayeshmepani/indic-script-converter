import json
from pathlib import Path

from lipimala import inspect_grapheme_frequencies
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('grapheme-frequencies.json').read_text()):
        result = inspect_grapheme_frequencies(c['text'])
        assert result['original'] == c['text']
        assert result['status'] == 'observed'
        assert result['frequencies'] == c['frequencies']
        assert result['graphemeCount'] == sum(item['count'] for item in c['frequencies'])
    assert inspect_grapheme_frequencies('\ud800')['status'] == 'unavailable'
    assert inspect_grapheme_frequencies('\ud800')['frequencies'] is None
    with pytest.raises(TypeError):
        inspect_grapheme_frequencies(None)
