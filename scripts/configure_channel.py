#!/usr/bin/env python3
"""Configure a disposable build checkout; never mutates the checked-in stable identity by default."""
import argparse
import json
import plistlib
import re
from pathlib import Path
from release_common import BASE, identity

ROOT = Path(__file__).resolve().parents[1]


# Build-only update routing. Existing checked-in native implementation is preserved.
UPDATER_EDITS = [('\tlet isSemver: Bool\n'
  '\n'
  '\tvar isInstalled: Bool { SelfUpdateManager.compare(version, Bundle.main.version) == '
  '.orderedSame }\n'
  '}\n'
  '\n',
  '\tlet isSemver: Bool\n'
  '\n'
  '\tvar isInstalled: Bool { SelfUpdateManager.compare(version, '
  'SelfUpdateManager.installedReleaseVersion) == .orderedSame }\n'
  '}\n'
  '\n'),
 ('\t@Published var presentUpdatePrompt = false\n'
  '\n'
  '\tprivate let _repo = "faroukbmiled/RyukSign"\n'
  '\tprivate let _perPage = 30\n'
  '\n',
  '\t@Published var presentUpdatePrompt = false\n'
  '\n'
  '\tprivate let _repo = "iyanmahbub/SofuTest"\n'
  '\n'
  '    private static var releaseChannel: String {\n'
  '        let identifier = Bundle.main.bundleIdentifier ?? ""\n'
  '        if identifier.hasSuffix(".nightly") { return "nightly" }\n'
  '        if identifier.hasSuffix(".dev") { return "dev" }\n'
  '        if identifier.hasSuffix(".beta") { return "beta" }\n'
  '        return "stable"\n'
  '    }\n'
  '\n'
  '    static var installedReleaseVersion: String {\n'
  '        guard releaseChannel != "stable" else { return Bundle.main.version }\n'
  '        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? '
  '"0"\n'
  '        return Bundle.main.version + "." + build\n'
  '    }\n'
  '\tprivate let _perPage = 30\n'
  '\n'),
 ('\t\t\tlet releases = try await fetchReleases(page: 1)\n'
  '\t\t\tlatest = releases.first { !$0.isPrerelease } ?? releases.first\n'
  '\t\t\tlatestSemver = releases.first { $0.isSemver && !$0.isPrerelease }\n'
  '\t\t\tUserDefaults.standard.set(Date(), forKey: Keys.lastCheck)\n'
  '\t\t\trecomputeAvailable()\n',
  '\t\t\tlet releases = try await fetchReleases(page: 1)\n'
  '\t\t\tlatest = releases.first { !$0.isPrerelease } ?? releases.first\n'
  '\t\t\tlatestSemver = releases.first { $0.isSemver && (!$0.isPrerelease || Self.releaseChannel '
  '!= "stable") }\n'
  '\t\t\tUserDefaults.standard.set(Date(), forKey: Keys.lastCheck)\n'
  '\t\t\trecomputeAvailable()\n'),
 ('\tprivate func recomputeAvailable() {\n'
  '\t\tguard let candidate = latestSemver, Self.isSemver(Bundle.main.version) else { available = '
  'nil; return }\n'
  '\t\tlet isNewer = SelfUpdateManager.compare(candidate.version, Bundle.main.version) == '
  '.orderedDescending\n'
  '\t\tavailable = (isNewer && !ignoredVersions.contains(candidate.version)) ? candidate : nil\n'
  '\t}\n',
  '\tprivate func recomputeAvailable() {\n'
  '\t\tguard let candidate = latestSemver, Self.isSemver(Bundle.main.version) else { available = '
  'nil; return }\n'
  '\t\tlet isNewer = SelfUpdateManager.compare(candidate.version, '
  'SelfUpdateManager.installedReleaseVersion) == .orderedDescending\n'
  '\t\tavailable = (isNewer && !ignoredVersions.contains(candidate.version)) ? candidate : nil\n'
  '\t}\n'),
 ('\t\telse { return nil }\n'
  '\n'
  '\t\tlet version = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag\n'
  '\t\tguard version.first?.isNumber == true else { return nil }\n'
  '\n'
  '\t\tlet assets = json["assets"] as? [[String: Any]] ?? []\n'
  '\t\tlet ipa = assets.first { ($0["name"] as? String)?.lowercased().hasSuffix(".ipa") == true }\n'
  '\t\tlet downloadURL = (ipa?["browser_download_url"] as? String).flatMap(URL.init)\n'
  '\n',
  '\t\telse { return nil }\n'
  '\n'
  '        let version: String\n'
  '        if releaseChannel == "stable" {\n'
  '            guard (json["prerelease"] as? Bool) != true else { return nil }\n'
  '            version = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag\n'
  '            guard Self.isSemver(version) else { return nil }\n'
  '        } else {\n'
  '            let prefix = releaseChannel + "-"\n'
  '            guard tag.hasPrefix(prefix) else { return nil }\n'
  '            let components = String(tag.dropFirst(prefix.count)).split(separator: "-")\n'
  '            guard components.count == 2, Self.isSemver(String(components[0])),\n'
  '                  components[1].allSatisfy({ $0.isNumber }) else { return nil }\n'
  '            version = String(components[0]) + "." + String(components[1])\n'
  '        }\n'
  '        guard (json["draft"] as? Bool) != true else { return nil }\n'
  '        let filename = releaseChannel == "stable" ? "SofuTest.ipa" :\n'
  '            (releaseChannel == "nightly" ? "SofuTest-Nightly.ipa" : releaseChannel == "beta" ? "SofuTest-Beta.ipa" : "SofuTest-Dev.ipa")\n'
  '        let assets = json["assets"] as? [[String: Any]] ?? []\n'
  '        // Keep legacy stable downloads available without mixing channels or OTA packages.\n'
  '        let ipa = assets.first { ($0["name"] as? String) == filename } ??\n'
  '            (releaseChannel == "stable" ? assets.first { ($0["name"] as? String) == '
  '"RyukSign.ipa" } : nil)\n'
  '\t\tlet downloadURL = (ipa?["browser_download_url"] as? String).flatMap(URL.init)\n'
  '\n')]

def configure_updater(root):
    path = root/'RyukSign/Backend/Observable/SelfUpdateManager.swift'
    if not path.exists(): return
    source = path.read_text()
    for old, new in UPDATER_EDITS:
        new = new.replace('        guard releaseChannel != "stable" else { return Bundle.main.version }',
            '        if releaseChannel == "stable" {\n'
            '            let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""\n'
            '            guard let revision = Int(build), revision > 0 else { return Bundle.main.version }\n'
            '            return Bundle.main.version + "-r" + String(revision)\n'
            '        }')
        new = new.replace('latestSemver = releases.first { $0.isSemver && (!$0.isPrerelease || Self.releaseChannel != "stable") }',
            'latestSemver = releases.filter { $0.isSemver && (!$0.isPrerelease || Self.releaseChannel != "stable") }.max { Self.compare($0.version, $1.version) == .orderedAscending }')
        if old in source: source = source.replace(old, new, 1)
        elif new not in source: raise ValueError('Self-update source changed; review the channel adapter before building')
    path.write_text(source)


def configure(root, channel, version=None, build_number=None):
    configure_updater(root)
    effective = 'dev' if channel == 'test-only' else channel
    config = identity(effective)
    # Normalize a previous configuration first: reruns and channel switches are idempotent.
    for directory in ('RyukSign', 'RyukSignWidgetExtension', 'RyukSign.xcodeproj'):
        for path in (root/directory).rglob('*'):
            if not path.is_file() or path.suffix not in ('.swift', '.m', '.h', '.plist', '.entitlements', '.pbxproj'):
                continue
            source = path.read_text()
            result = re.sub(re.escape(BASE)+r'(?:\.(?:nightly|dev|beta))?', config['bundle_id'], source)
            result = re.sub(r'sofutest(?:-nightly|-dev|-beta)?(?=://|["<]|%3A)', config['scheme'], result)
            result = re.sub(r'(?<=scheme=)sofutest(?:-nightly|-dev|-beta)?', config['scheme'], result)
            if path.suffix == '.pbxproj':
                result = re.sub(r'INFOPLIST_KEY_CFBundleDisplayName = (?:"?SofuTest(?: Nightly| Dev| Beta)?"?|RyukSign);',
                                'INFOPLIST_KEY_CFBundleDisplayName = "'+config['display_name']+'";', result)
                result = re.sub(r'INFOPLIST_KEY_CFBundleDisplayName = (?:RyukSignWidgetExtension|"SofuTest(?: Nightly| Dev| Beta)? Widget");', 'INFOPLIST_KEY_CFBundleDisplayName = "'+config['display_name']+' Widget";', result)
                if version:
                    result = re.sub(r'MARKETING_VERSION = [^;]+;', 'MARKETING_VERSION = '+version+';', result)
                if build_number:
                    result = re.sub(r'CURRENT_PROJECT_VERSION = [^;]+;', 'CURRENT_PROJECT_VERSION = '+str(build_number)+';', result)
            if result != source:
                path.write_text(result)
    info_path = root/'RyukSign/Resources/Info.plist'
    info = plistlib.loads(info_path.read_bytes())
    info['CFBundleDisplayName'] = config['display_name']
    # Legacy URL aliases would make side-by-side channels compete for callbacks.
    for url_type in info.get('CFBundleURLTypes', []):
        url_type['CFBundleURLSchemes'] = ['feather', config['scheme']] if effective == 'stable' else [config['scheme']]
    info_path.write_bytes(plistlib.dumps(info, sort_keys=False))
    config['requested_channel'] = channel
    return config


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--channel', choices=['stable','nightly','dev','beta','test-only'], required=True)
    parser.add_argument('--root', type=Path, default=ROOT)
    parser.add_argument('--version')
    parser.add_argument('--build-number', type=int)
    parser.add_argument('--output', type=Path, default=Path('channel.json'))
    args = parser.parse_args()
    if args.version and not re.fullmatch(r'\d+(?:\.\d+){0,2}', args.version):
        parser.error('Version must be numeric, for example 4.3.2')
    if args.build_number is not None and args.build_number < 1:
        parser.error('Build number must be positive')
    args.output.write_text(json.dumps(configure(args.root.resolve(), args.channel, args.version, args.build_number), indent=2)+'\n')


if __name__ == '__main__':
    main()
