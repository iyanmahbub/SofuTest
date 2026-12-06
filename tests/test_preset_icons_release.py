"""Static integration checks; no workflow execution or Apple SDK required."""
import configparser
import pathlib
import plistlib
import re
import struct
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]

class PresetIconsReleaseTests(unittest.TestCase):
    def test_single_manager_and_extension_catalog(self):
        paths = list((ROOT / 'RyukSign').rglob('*.swift'))
        owners = [p for p in paths if re.search(r'\b(?:class|struct|enum)\s+SigningPresetManager\b', p.read_text())]
        self.assertEqual(owners, [ROOT / 'RyukSign/Backend/Observable/SigningPresetManager.swift'])
        secondary = (ROOT / 'RyukSign/Backend/Signing/QuickSigningPreset.swift').read_text()
        self.assertIn('extension SigningPresetManager', secondary)
        self.assertIn('QuickSigningPreset.allCases', secondary)
        self.assertIn('enum QuickSigningPreset:', secondary)
        signing = (ROOT / 'RyukSign/Views/Signing/SigningView.swift').read_text()
        self.assertIn('ForEach(SigningPresetManager.quickPresets)', signing)

    def test_batch_views_remain_distinct(self):
        folder = ROOT / 'RyukSign/Views/Library/Batch'
        for name in ['BatchSignView', 'BatchSigningView']:
            source = (folder / (name + '.swift')).read_text()
            self.assertEqual(len(re.findall(r'\bstruct\s+' + name + r'\b', source)), 1)
        self.assertIn('BatchSignView(apps: apps, mode: mode)', (folder / 'BatchSigningView.swift').read_text())

    def test_all_icon_keys_map_to_real_scaled_pngs_on_both_devices(self):
        resources = ROOT / 'RyukSign/Resources'
        plist = plistlib.loads((resources / 'Info.plist').read_bytes())
        ui = (ROOT / 'RyukSign/Views/Settings/App Icon/AppIconView.swift').read_text()
        keys = set(re.findall(r'key: "([^"]+)"', ui))
        self.assertEqual(keys, {'Donor', 'V0', 'V1', 'V1Mac', 'V2Mac', 'Wing'})
        for device in ['CFBundleIcons', 'CFBundleIcons~ipad']:
            registry = plist[device]['CFBundleAlternateIcons']
            self.assertTrue(keys <= registry.keys())
            for name, entry in registry.items():
                self.assertTrue(entry['CFBundleIconFiles'], name)
                for basename in entry['CFBundleIconFiles']:
                    for scale in [2, 3]:
                        matches = list((resources / 'Icons').rglob(f'{basename}@{scale}x.png'))
                        self.assertEqual(len(matches), 1, (name, scale))
                        data = matches[0].read_bytes()
                        self.assertEqual(data[:8], b'\x89PNG\r\n\x1a\n')
                        self.assertEqual(struct.unpack('>II', data[16:24]), (60 * scale, 60 * scale))
        theme = (ROOT / 'RyukSign/Backend/Modular/ThemeManager.swift').read_text()
        self.assertIn('CFBundleAlternateIcons', theme)

    def test_recursive_checkout_and_tracked_submodule_pins(self):
        workflow = (ROOT / '.github/workflows/release.yml').read_text()
        device = (ROOT / '.github/workflows/native-device.yml').read_text()
        self.assertIn('submodules: recursive', device)
        self.assertIn('fetch-depth: 1', device)
        self.assertRegex(workflow, r'on:\s*\n\s+workflow_dispatch:')
        modules = configparser.ConfigParser()
        modules.read(ROOT / '.gitmodules')
        for name, repo in [('Zsign', 'zsign'), ('IDeviceKitten', 'idevicekit')]:
            section = modules[f'submodule "{name}"']
            self.assertEqual(section['path'], name)
            self.assertEqual(section['url'], f'https://github.com/faroukbmiled/{repo}.git')
            record = subprocess.check_output(['git', 'ls-tree', 'HEAD', name], cwd=ROOT, text=True)
            self.assertRegex(record, r'^160000 commit [a-f0-9]{40}\t' + name)
