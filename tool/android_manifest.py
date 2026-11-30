"""يضبط ملف AndroidManifest الذي يولده flutter create."""
import pathlib
import re

path = pathlib.Path('android/app/src/main/AndroidManifest.xml')
text = path.read_text(encoding='utf-8')
text = re.sub(r'android:label="[^"]*"', 'android:label="نور المسلم"', text)
permissions = ''.join(
    f'    <uses-permission android:name="android.permission.{name}"/>\n'
    for name in ('INTERNET', 'ACCESS_COARSE_LOCATION')
)
text = text.replace('    <application', permissions + '    <application', 1)
assert 'نور المسلم' in text and 'ACCESS_COARSE_LOCATION' in text
path.write_text(text, encoding='utf-8')
