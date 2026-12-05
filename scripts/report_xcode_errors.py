"""Expose compiler and build-tool failures through workflow annotations."""
import re
import sys
from pathlib import Path

for name in reversed(sys.argv[1:]):
    path = Path(name)
    if not path.is_file():
        continue
    lines = path.read_text(errors='replace').splitlines()
    errors = [line for line in lines if re.search(r'error:|fatal|unable|not found|unsupported|exception|assertion', line, re.I)]
    diagnostics = errors[:20] + ['--- build log tail ---'] + lines[-55:]
    text = path.name + ':\n' + '\n'.join(diagnostics)
    text = re.sub(r'\x1b\[[0-9;]*m', '', text)[-50000:]
    print('::error::' + text.replace('%','%25').replace('\r','%0D').replace('\n','%0A'))
