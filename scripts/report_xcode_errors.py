"""Expose compact compiler and build-tool failures through workflow annotations."""
import re
import sys
from pathlib import Path

for name in reversed(sys.argv[1:]):
    path = Path(name)
    if not path.is_file():
        continue
    lines = [re.sub(r'\x1b\[[0-9;]*m', '', line) for line in path.read_text(errors='replace').splitlines()]
    errors = [line for line in lines if re.search(r'\berror:|\bfatal error:|must be enabled|XCTAssert|failed -|Timed out|Failed to', line, re.I)]
    if errors:
        unique = list(dict.fromkeys(errors))
        chunks = ['']
        for line in unique:
            line = line.replace(str(Path.cwd()) + '/', '')[:1500]
            if len(chunks[-1]) + len(line) > 3200:
                chunks.append('')
            chunks[-1] += line + '\n'
        for chunk in chunks[:8]:
            text = path.name + ': ' + chunk
            print('::error::' + text.replace('%','%25').replace('\r','%0D').replace('\n','%0A'))
        break
    tail = [line[:180] for line in lines[-18:] if line.strip()]
    text = path.name + ':\n' + '\n'.join(tail)
    print('::error::' + text[:3500].replace('%','%25').replace('\r','%0D').replace('\n','%0A'))
    break
