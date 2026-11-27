"""Build a Wi-Fi release using the installed SDK's matching cached engine."""
import argparse
import base64
import re
import subprocess
import urllib.request
from pathlib import Path
from shutil import copyfileobj
from zipfile import ZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument('--api-url', required=True)
args = parser.parse_args()
properties = ROOT / 'android/local.properties'
text = properties.read_text()
sdk = Path(re.search(r'^flutter.sdk=(.+)$', text, re.M)[1].strip().replace('\\\\', '\\')) / 'bin/cache'
revision = (sdk / 'engine.stamp').read_text().strip()
version = f'1.0.0-{revision}'
name, code = re.search(r'^version:\s*(\S+)\+(\d+)', (ROOT / 'pubspec.yaml').read_text(), re.M).groups()
for key, value in [('flutter.versionName', name), ('flutter.versionCode', code)]:
    text = re.sub(rf'^{re.escape(key)}=.*\n?', '', text, flags=re.M)
    text += f'\n{key}={value}\n'
properties.write_text(text)
repo = ROOT / 'build/wifi-engine-repository'
for module in ('arm64_v8a_release','flutter_embedding_release'):
    directory = repo / 'io/flutter' / module / version
    directory.mkdir(parents=True, exist_ok=True)
    artifact = directory / f'{module}-{version}.jar'
    if not artifact.exists():
        with ZipFile(sdk / 'artifacts/engine/android-arm64-release/flutter.jar') as source:
            entries = [i for i in source.infolist() if not i.is_dir() and i.filename.endswith('.so') == module.startswith('arm64')]
            with ZipFile(artifact,'w',compression=ZIP_DEFLATED,compresslevel=1) as target:
                for info in entries:
                    with source.open(info) as infile, target.open(info.filename,'w') as outfile:
                        copyfileobj(infile,outfile,1024*1024)
    pom = directory / f'{module}-{version}.pom'
    if module.startswith('flutter_embedding'):
        url = f'https://storage.googleapis.com/download.flutter.io/io/flutter/{module}/{version}/{module}-{version}.pom'
        with urllib.request.urlopen(url,timeout=30) as response:
            pom.write_bytes(response.read())
    else:
        pom.write_text(f'<project><modelVersion>4.0.0</modelVersion><groupId>io.flutter</groupId><artifactId>{module}</artifactId><version>{version}</version></project>')
script = ROOT / 'build/wifi-engine.init.gradle'
script.write_text(f'''allprojects {{
  if (rootProject.name != 'android') return
  repositories {{ exclusiveContent {{
    forRepository {{ maven {{ url = uri('{repo.as_uri()}') }} }}
    filter {{ includeModule('io.flutter','arm64_v8a_release'); includeModule('io.flutter','flutter_embedding_release') }}
  }} }}
}}
''')
define = base64.b64encode(f'API_BASE_URL={args.api_url}'.encode()).decode()
command = [str(ROOT / 'android/gradlew.bat'),'assembleRelease','--offline','--console=plain','--init-script',str(script),'-Ptarget-platform=android-arm64',f'-Pdart-defines={define}']
log = ROOT / 'build/wifi-release-build.log'
with log.open('w') as output:
    result = subprocess.run(command,cwd=ROOT/'android',stdout=output,stderr=subprocess.STDOUT)
print('\n'.join(log.read_text(errors='replace').splitlines()[-35:]))
raise SystemExit(result.returncode)
