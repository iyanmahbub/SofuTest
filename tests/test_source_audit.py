import hashlib
import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('source_audit', ROOT / 'scripts/source_audit.py')
source_audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(source_audit)


class SourceAuditTests(unittest.TestCase):
    def test_inventory_reads_every_blob_and_maps_app_paths(self):
        contents = {
            'a': b'struct Example {}\n',
            'b': b'enum Other {}\n',
            'c': b'\x00\xff',
        }
        listing = (b'100644 a 0\tReference/Example.swift\0'
                   b'100644 b 0\tReference/Other.swift\0'
                   b'100644 c 0\ticon.bin\0'
                   b'160000 d 0\tNativeDependency\0')
        read = []

        def git(root, *args):
            if args[0] == 'ls-files':
                return listing
            if args[0] == 'cat-file':
                read.append(args[-1])
                return contents[args[-1]]
            return b'reference-revision\n' if root.name == 'reference' else b'local-revision\n'

        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory) / 'target'
            (target / 'RyukSign').mkdir(parents=True)
            (target / 'RyukSign/Example.swift').write_bytes(contents['a'])
            (target / 'RyukSign/Other.swift').write_text('enum Local {}')
            with patch.object(source_audit, 'git', side_effect=git):
                result = source_audit.inventory(Path('reference'), target, 'Reference')
        self.assertEqual(read, ['a', 'b', 'c'])
        self.assertEqual(result['counts'], {'identical': 1, 'different': 1, 'not-present-at-mapped-path': 1, 'submodule': 1})
        self.assertEqual(result['files'][0]['declarations'], ['Example'])
        self.assertEqual(result['files'][2]['encoding'], 'binary')
        self.assertEqual(result['files'][0]['sha256'], hashlib.sha256(contents['a']).hexdigest())
        self.assertEqual(result['files'][3]['git_object'], 'd')
        self.assertEqual(result['compared_revision'], 'local-revision')

    def test_manifest_scope_does_not_claim_runtime_certification(self):
        with patch.object(source_audit, 'git', side_effect=[b'', b'upstream', b'local']):
            result = source_audit.inventory(Path('reference'), Path('target'))
        self.assertEqual(result['files'], [])
        self.assertIn('not semantic or runtime certification', result['scope'])


if __name__ == '__main__':
    unittest.main()
