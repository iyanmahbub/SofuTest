#!/usr/bin/env python3
"""Package a successful unsigned Xcode build without fetching remote certificates."""
import argparse
import json
import plistlib
import zipfile
from pathlib import Path
from release_common import identity, package_info

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--channel',required=True)
    p.add_argument('--products',type=Path,required=True);p.add_argument('--output',type=Path,default=Path('packages'))
    a=p.parse_args();config=identity('dev' if a.channel=='test-only' else a.channel)
    apps=list(a.products.glob('*.app'))
    if len(apps)!=1:raise SystemExit('Expected one built main application')
    app=apps[0]
    info=plistlib.loads((app/'Info.plist').read_bytes())
    if not (app/info['CFBundleExecutable']).is_file():raise SystemExit('Main executable is missing')
    for widget in app.glob('PlugIns/*.appex'):
        wi=plistlib.loads((widget/'Info.plist').read_bytes())
        if wi.get('CFBundleIdentifier')!=config['widget_id']:raise SystemExit('Extension channel mismatch')
    a.output.mkdir(parents=True,exist_ok=True);target=a.output/config['filename']
    with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED) as archive:
        for path in sorted(app.rglob('*')):
            if path.is_symlink():raise SystemExit('Unexpected symlink in iOS build: '+str(path.relative_to(app)))
            if path.is_file():archive.write(path,'Payload/'+str(path.relative_to(app.parent)))
    print(json.dumps(package_info(target,config['channel']),indent=2))


if __name__ == '__main__':
    try:
        main()
    except (Exception, SystemExit) as error:
        if str(error) not in ('0', ''):
            print('::error::Device packaging: ' + str(error).replace('%', '%25').replace('\n', '%0A').replace('\r', '%0D'), flush=True)
        raise
