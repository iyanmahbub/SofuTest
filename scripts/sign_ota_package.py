#!/usr/bin/env python3
"""Sign an IPA with provisioned public secrets. This does not establish OCSP trust."""
import argparse
import base64
import json
import os
import plistlib
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from release_common import identity, package_info

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--ipa',type=Path,required=True)
    p.add_argument('--channel',required=True);p.add_argument('--zsign',type=Path,required=True)
    p.add_argument('--output',type=Path,default=Path('SofuTest-Signed.ipa'));p.add_argument('--tag',required=True);p.add_argument('--status-output',type=Path,default=Path('cert-status.json'))
    a=p.parse_args()
    required=['PUBLIC_CERT_P12_BASE64','PUBLIC_CERT_PROV_BASE64','PUBLIC_CERT_PASSWORD']
    if any(k not in os.environ for k in required):raise SystemExit('Public signing secrets are required; no signed asset was produced.')
    os.umask(0o077)
    with tempfile.TemporaryDirectory() as folder:
        cert=Path(folder)/'cert.p12';profile=Path(folder)/'profile.mobileprovision'
        cert.write_bytes(base64.b64decode(os.environ[required[0]],validate=True))
        profile.write_bytes(base64.b64decode(os.environ[required[1]],validate=True))
        decoded=subprocess.run(['openssl','cms','-verify','-noverify','-inform','DER','-in',str(profile)],capture_output=True,check=True).stdout
        provision=plistlib.loads(decoded)
        if provision['ExpirationDate'].replace(tzinfo=timezone.utc)<=datetime.now(timezone.utc):raise SystemExit('Provisioning profile expired')
        appid=provision.get('Entitlements',{}).get('application-identifier','')
        bundle=identity(a.channel)['bundle_id']
        pattern=appid.split('.',1)[-1]
        if pattern!=bundle and not (pattern.endswith('*') and bundle.startswith(pattern[:-1])):raise SystemExit('Provisioning identity does not cover channel')
        result=subprocess.run([str(a.zsign.resolve()),'-k',str(cert),'-p',os.environ[required[2]],'-m',str(profile),'-o',str(a.output),str(a.ipa)],capture_output=True)
        if result.returncode:raise SystemExit('Signing failed; sensitive tool output suppressed')
    info=package_info(a.output,a.channel)
    # Keep discovery/OCSP fail-closed. A successful zsign exit is not an OCSP check.
    path=a.status_output;status=json.loads(path.read_text()) if path.exists() else {'schemaVersion':2,'certificate':None}
    status['status']='unknown';status['updatedAt']=datetime.now(timezone.utc).isoformat()
    status['ocsp']={'status':'unknown','signatureVerified':False,'checkedAt':None,'nextUpdate':None}
    status['ota']={'metadataVerified':False,'releaseTag':a.tag,'bundleIdentifier':info['bundleIdentifier'],'bundleVersion':info['version']}
    status['note']='Package signed. Independent certificate/OCSP and embedded-extension verification pending.'
    path.write_text(json.dumps(status,indent=2)+'\n')
