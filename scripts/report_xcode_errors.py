"""Expose compiler and build-tool failures through workflow annotations."""
import re
import sys
from pathlib import Path

for name in sys.argv[1:]:
    path = Path(name)
    if not path.is_file():
        continue
    lines = path.read_text(errors='replace').splitlines()
    errors = [line for line in lines if re.search(r'error:|fatal|failed|unable|not found|unsupported|exception|assertion', line, re.I)]
    diagnostics = errors[:40] if errors else lines[-20:]
    for line in diagnostics:
        line = re.sub(r'\x1b\[[0-9;]*m', '', line)
        print('::error::' + path.name + ': ' + line.replace('%','%25').replace('\r','%0D').replace('\n','%0A'))
