"""Package the supplied logo unchanged, plus deterministic launcher sizes."""
import json
import shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = Path('C:/Users/Admin/Downloads/navar-redesigned-preview.png')
brand = ROOT / 'assets/brand'
brand.mkdir(parents=True, exist_ok=True)
shutil.copyfile(SOURCE, brand / 'navar-logo.png')
image = Image.open(SOURCE).convert('RGBA')

def save(path, size, opaque=False, inset=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    if inset:
        canvas = Image.new('RGBA', (size,size), (0,0,0,0))
        small = image.resize((round(size*.65),round(size*.65)),Image.Resampling.LANCZOS)
        canvas.alpha_composite(small, ((size-small.width)//2,(size-small.height)//2))
    else:
        canvas = image.resize((size,size), Image.Resampling.LANCZOS)
    if opaque:
        background = Image.new('RGBA',(size,size),'#620C3B')
        background.alpha_composite(canvas)
        canvas = background.convert('RGB')
    canvas.save(path)

res = ROOT / 'android/app/src/main/res'
for density, size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    save(res / f'mipmap-{density}/ic_launcher.png',size)
    save(res / f'mipmap-{density}/ic_launcher_foreground.png',round(size*108/48),inset=True)
adaptive = res / 'mipmap-anydpi-v26'
adaptive.mkdir(parents=True,exist_ok=True)
(adaptive / 'ic_launcher.xml').write_text('''<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/navar_icon_background" />
  <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>''')
(res / 'values/navar_icon.xml').write_text('<resources><color name="navar_icon_background">#620C3B</color></resources>')

ios = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
manifest = json.loads((ios / 'Contents.json').read_text())
for entry in manifest['images']:
    if 'filename' in entry:
        size = round(float(entry['size'].split('x')[0])*float(entry['scale'].rstrip('x')))
        save(ios / entry['filename'],size,opaque=True)
for size in (192,512):
    save(ROOT / f'web/icons/Icon-{size}.png',size,opaque=True)
    save(ROOT / f'web/icons/Icon-maskable-{size}.png',size,opaque=True,inset=True)
save(ROOT / 'web/favicon.png',32,opaque=True)
web_manifest = ROOT / 'web/manifest.json'
data = json.loads(web_manifest.read_text())
data.update(name='NavAR — MSU-TCTO', short_name='NavAR', background_color='#620C3B', theme_color='#720044', description='MSU-TCTO campus wayfinding and AR navigation.')
web_manifest.write_text(json.dumps(data,indent=2))
print('Packaged supplied logo and Android, iOS, and web icons.')
