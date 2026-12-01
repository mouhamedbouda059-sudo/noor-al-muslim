"""يضبط Info.plist الذي يولده flutter create لنسخة iOS."""
import os
import plistlib

path = 'ios/Runner/Info.plist'
with open(path, 'rb') as f:
    plist = plistlib.load(f)
plist['CFBundleDisplayName'] = 'نور المسلم'
plist['CFBundleName'] = 'نور المسلم'
plist['CFBundleDevelopmentRegion'] = 'ar'
plist['CFBundleLocalizations'] = ['ar']
plist['ITSAppUsesNonExemptEncryption'] = False
plist['NSLocationWhenInUseUsageDescription'] = (
    'يستخدم التطبيق موقعك لحساب مواقيت الصلاة فقط.')
# مكتبة الإعلانات تتوقف عند التشغيل دون هذا المعرف، والافتراضي تجريبي من Google.
plist['GADApplicationIdentifier'] = (
    os.environ.get('ADMOB_IOS_APP_ID') or 'ca-app-pub-3940256099942544~1458002511')
with open(path, 'wb') as f:
    plistlib.dump(plist, f)
print('Info.plist ready')
