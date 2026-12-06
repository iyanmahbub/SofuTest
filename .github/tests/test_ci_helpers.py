import hashlib
import importlib.util
import os
from pathlib import Path
import plistlib
import tempfile
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET
import zipfile

import yaml

ROOT = Path(__file__).resolve().parents[2]


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / '.github/scripts' / (name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class WorkflowTests(unittest.TestCase):
    def test_workflows_parse_and_local_calls_exist(self):
        for path in (ROOT / '.github/workflows').glob('*.yml'):
            data = yaml.safe_load(path.read_text())
            self.assertIn('jobs', data, path.name)
            for job in data['jobs'].values():
                uses = job.get('uses', '')
                if uses.startswith('./'):
                    self.assertTrue((ROOT / uses[2:]).is_file(), uses)

    def test_parallel_ci_and_release_gates(self):
        workflow = yaml.safe_load((ROOT / '.github/workflows/ci-test-build.yml').read_text())
        self.assertEqual(set(workflow['jobs']), {'preflight', 'device-ipa', 'simulator-qa', 'summary'})
        self.assertTrue(workflow['concurrency']['cancel-in-progress'])
        for name in ['device-ipa', 'simulator-qa']:
            job = workflow['jobs'][name]
            self.assertEqual(job['needs'], ['preflight'])
            self.assertIn("github.event.pull_request.head.repo.full_name != github.repository", job['if'])
        self.assertEqual(workflow['jobs']['summary']['if'], 'always()')
        for name in ['release.yml', 'auto-heal-release.yml', 'update_repo.yml']:
            jobs = yaml.safe_load((ROOT / '.github/workflows' / name).read_text())['jobs']
            gated = [j for j in jobs.values() if {'simulator-qa', 'device-ipa'}.issubset(j.get('needs', []))]
            self.assertTrue(gated, name)

    def test_ui_target_is_part_of_compiled_test_scheme(self):
        scheme = ET.parse(ROOT / 'RyukSign.xcodeproj/xcshareddata/xcschemes/RyukSignTests.xcscheme')
        names = {r.attrib['BlueprintName'] for r in scheme.findall('./TestAction/Testables/TestableReference/BuildableReference')}
        self.assertEqual(names, {'RyukSignTests', 'RyukSignUITests'})
        project = (ROOT / 'RyukSign.xcodeproj/project.pbxproj').read_text()
        self.assertIn('com.apple.product-type.bundle.ui-testing', project)

    def test_release_checksum_fails_closed(self):
        verify = load('verify_checksum').verify
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            package, manifest = root / 'app.ipa', root / 'SHA256SUMS'
            package.write_bytes(b'package')
            digest = hashlib.sha256(b'package').hexdigest()
            manifest.write_text(digest + '  app.ipa\n')
            verify(package, manifest)
            manifest.write_text(digest + '  app.ipa\n' + digest + '  app.ipa\n')
            with self.assertRaises(ValueError): verify(package, manifest)
            manifest.write_text('0' * 64 + '  app.ipa\n')
            with self.assertRaises(ValueError): verify(package, manifest)

    def test_summary_uses_real_ipa_metadata(self):
        module = load('ci_summary')
        with tempfile.TemporaryDirectory() as directory:
            package = Path(directory) / 'test.ipa'
            with zipfile.ZipFile(package, 'w') as archive:
                archive.writestr('Payload/Test.app/Info.plist', plistlib.dumps({'CFBundleShortVersionString': '1.2', 'CFBundleVersion': '34'}))
            summary = module.ipa_summary(package)
            self.assertIn('| 1.2 | 34 |', summary)
            self.assertIn(hashlib.sha256(package.read_bytes()).hexdigest(), summary)

    def test_asset_validation_rejects_missing_and_escaping_paths(self):
        guard = load('health_guard')
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            page = root / 'index.html'
            page.write_text('<script src="missing.js"></script>')
            with self.assertRaises(ValueError): guard.validate_assets(root)
            page.write_text('<img src="../private.png">')
            with self.assertRaises(ValueError): guard.validate_assets(root)
            page.write_text('<script src="app.js"></script>')
            (root / 'app.js').write_text('true;')
            guard.validate_assets(root)

    def test_device_selection_requires_two_distinct_sizes(self):
        choose = load('simulator_qa').choose_devices
        devices = {'devices': {'com.apple.CoreSimulator.SimRuntime.iOS-26-0': [
            {'name': 'iPhone 16e', 'isAvailable': True},
            {'name': 'iPhone 17', 'isAvailable': True},
            {'name': 'iPhone 17 Pro Max', 'isAvailable': True}
        ]}}
        self.assertEqual([d['name'] for d in choose(devices)], ['iPhone 16e', 'iPhone 17'])
        with self.assertRaises(RuntimeError): choose({'devices': {}})

    def test_dependency_merge_does_not_execute_pr_code(self):
        text = (ROOT / '.github/workflows/auto-merge-deps.yml').read_text()
        self.assertNotIn('actions/checkout', text)
        self.assertNotIn('--auto', text)
        self.assertIn('--match-head-commit', text)
        self.assertIn('commit_id="$HEAD_SHA"', text)
        self.assertIn("c.name === 'Dependency policy' && c.head_sha === pr.head.sha", text)
        self.assertIn("pr.head.sha !== run.head_sha", text)
        self.assertIn("['device-ipa /', 'simulator-qa /']", text)


if __name__ == '__main__':
    unittest.main()
