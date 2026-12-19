import sys, plistlib, zipfile
from pathlib import PurePosixPath

def check(value, msg):
    if not value:
        raise ValueError(msg)

with zipfile.ZipFile(sys.argv[1]) as z:
    names = z.namelist()
    prefix = 'Payload/Orbit.app/'
    check(len(names) == len(set(names)), 'duplicate paths')
    check(all((n == 'Payload/' or n.startswith(prefix)) and '..' not in PurePosixPath(n).parts for n in names), 'layout')
    info = plistlib.loads(z.read(prefix + 'Info.plist'))
    for k in ['CFBundleIdentifier','MinimumOSVersion','CFBundleSupportedPlatforms','UIDeviceFamily','NSLocalNetworkUsageDescription','UISupportedInterfaceOrientations']:
        print(k, info[k])
        check(info[k], k)
    check(info['CFBundleIdentifier'] == 'org.xdd44894.orbitprobe', 'id')
    check(info['CFBundlePackageType'] == 'APPL', 'type')
    check(1 in info['UIDeviceFamily'] and 'iPhoneOS' in info['CFBundleSupportedPlatforms'], 'iPhone')
    check(any('Landscape' in s for s in info['UISupportedInterfaceOrientations']), 'orientation')
    check(z.getinfo(prefix + info['CFBundleExecutable']).file_size > 0, 'executable')
    check(any(n.endswith('.pck') and z.getinfo(n).file_size > 0 for n in names), 'Godot pack')
    check(not any(n.endswith('embedded.mobileprovision') or '/_CodeSignature/' in n for n in names), 'signing residue')
    print('Archive layout OK')
