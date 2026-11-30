"""يضبط ملف AndroidManifest الذي يولده flutter create."""
import os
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
app_id = os.environ.get('ADMOB_APP_ID') or 'ca-app-pub-3940256099942544~3347511713'
assert re.fullmatch(r'ca-app-pub-\d{16}~\d{10}', app_id), 'ADMOB_APP_ID غير صحيح'
meta = ('        <meta-data\n'
        '            android:name="com.google.android.gms.ads.APPLICATION_ID"\n'
        f'            android:value="{app_id}"/>\n')
assert '    </application>' in text
text = text.replace('    </application>', meta + '    </application>', 1)
assert 'نور المسلم' in text and 'ACCESS_COARSE_LOCATION' in text
path.write_text(text, encoding='utf-8')
