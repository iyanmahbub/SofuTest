"""Expose compiler diagnostics in the workflow checks without publishing full logs."""
import re
import sys
from pathlib import Path

for name in sys.argv[1:]:
    path = Path(name)
    if not path.is_file():
        continue
    errors = [line for line in path.read_text(errors='replace').splitlines() if 'error:' in line or 'error: ' in line.lower()]
    for line in errors[:40]:
        line = re.sub(r'\x1b\[[0-9;]*m', '', line)
        print('::error::' + line.replace('%','%25').replace('\r','%0D').replace('\n','%0A'))
    if not errors:
        print('::error::Xcode failed; inspect the attached build log.')
