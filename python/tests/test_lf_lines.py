import json
from pathlib import Path

from lipimala import inspect_lf_lines
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('lf-lines.json').read_text()):
        result = inspect_lf_lines(c['text'])
        assert result['original'] == c['text']
        assert result['status'] == 'observed'
        assert result['lineCount'] == c['lines']
        assert result['lfCount'] == c['lf']
        assert result['separator'] == 'U+000A'
    assert inspect_lf_lines('\ud800')['status'] == 'unavailable'
    assert inspect_lf_lines('\ud800')['lineCount'] is None
    with pytest.raises(TypeError):
        inspect_lf_lines(None)
