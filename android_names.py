import pathlib, re
main = pathlib.Path('android/app/src/main')
names = {'values': 'Quit Smoking with Mahmoud',
         'values-ar': 'أقلع عن التدخين مع محمود',
         'values-fr': 'Arrêter de fumer avec Mahmoud'}
for folder, name in names.items():
    d = main / 'res' / folder
    d.mkdir(parents=True, exist_ok=True)
    (d / 'app_name.xml').write_text(
        f'<resources><string name="app_name">{name}</string></resources>\n', encoding='utf-8')
m = main / 'AndroidManifest.xml'
m.write_text(re.sub(r'android:label="[^"]*"', 'android:label="@string/app_name"', m.read_text()))

# Bundle the Tajawal font into the APK so it works offline.
import urllib.request
fonts = pathlib.Path('assets/fonts')
fonts.mkdir(parents=True, exist_ok=True)
for f in ('Tajawal-Regular.ttf', 'Tajawal-Bold.ttf'):
    urllib.request.urlretrieve(
        'https://raw.githubusercontent.com/google/fonts/main/ofl/tajawal/' + f, fonts / f)
