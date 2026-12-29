#!/usr/bin/env python3
"""Fills config/google.json and ios/Flutter/Google.xcconfig from Firebase.

Run it after Google sign-in is switched on:  python3 tool/google_config.py PROJECT_ID
Everything it writes is a public identifier, not a secret.
"""
import json
import plistlib
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def sdk(platform, project):
    r = subprocess.run(['firebase', 'apps:sdkconfig', platform, '--project', project, '--json', '--non-interactive'], capture_output=True, text=True, check=True)
    return json.loads(r.stdout)['result']['fileContents']


def main():
    project = sys.argv[1]
    a = json.loads(sdk('ANDROID', project))
    i = plistlib.loads(sdk('IOS', project).encode())
    client = a['client'][0]
    others = client.get('oauth_client', []) + client['services'].get('appinvite_service', {}).get('other_platform_oauth_client', [])
    web = next((c['client_id'] for c in others if c['client_type'] == 3), '')
    path = ROOT / 'config/google.json'
    old = json.loads(path.read_text()) if path.exists() else {}
    path.write_text(json.dumps({
        'GOOGLE_IOS_CLIENT_ID': i.get('CLIENT_ID', ''),
        'GOOGLE_SERVER_CLIENT_ID': web,
        'FIREBASE_API_KEY': client['api_key'][0]['current_key'],
        'FIREBASE_PROJECT_ID': a['project_info']['project_id'],
        'FIREBASE_SENDER_ID': a['project_info']['project_number'],
        'FIREBASE_ANDROID_APP_ID': client['client_info']['mobilesdk_app_id'],
        'FIREBASE_IOS_APP_ID': i['GOOGLE_APP_ID'],
        # "true" only when the sending script is in use.
        'FIREBASE_EMAIL': old.get('FIREBASE_EMAIL', 'false'),
    }, indent=2) + '\n')
    if not (web and i.get('CLIENT_ID')):
        sys.exit('Google sign-in is not switched on yet, so the two client IDs are empty. Turn it on in Firebase, then run this again.')
    x = ROOT / 'ios/Flutter/Google.xcconfig'
    keep = [l for l in x.read_text().splitlines() if not l.startswith('GOOGLE_')]
    x.write_text('\n'.join([*keep, f"GOOGLE_IOS_CLIENT_ID = {i['CLIENT_ID']}", f"GOOGLE_REVERSED_CLIENT_ID = {i['REVERSED_CLIENT_ID']}", '']))
    print('Google sign-in is configured.')


if __name__ == '__main__':
    main()
