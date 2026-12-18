# Padanan perintah: Git Bash vs PowerShell

Dipakai bila terminal agen ternyata PowerShell (cek: `echo "$BASH_VERSION"` kosong atau error).
Bawaan skill adalah Git Bash; di PowerShell, path boleh memakai slash biasa.

| Tujuan | Git Bash | PowerShell |
|---|---|---|
| File ada? | `[ -f docs/PRD.md ]` | `Test-Path docs/PRD.md` |
| Folder ada? | `[ -d lib ]` | `Test-Path lib` |
| Daftar file Dart | `find lib -name '*.dart'` | `Get-ChildItem lib -Recurse -Filter *.dart` |
| Hitung file | `find lib -name '*.dart' \| wc -l` | `(Get-ChildItem lib -Recurse -Filter *.dart).Count` |
| Baca file | `cat pubspec.yaml` | `Get-Content pubspec.yaml` |
| Cari teks | `grep -nE "pola" file` | `Select-String -Path file -Pattern "pola"` |
| Lokasi program | `which flutter` | `where.exe flutter` |
| Variabel env | `echo "$ANDROID_HOME"` | `echo $env:ANDROID_HOME` |
| Folder SDK | `ls "$LOCALAPPDATA/Android/Sdk"` | `Test-Path "$env:LOCALAPPDATA\Android\Sdk"` |
| Buat folder | `mkdir -p dist` | `New-Item -ItemType Directory -Force dist` |
| Salin APK | `cp build/app/outputs/flutter-apk/app-release.apk dist/` | `Copy-Item build\app\outputs\flutter-apk\app-release.apk dist\ -Force` |
| Developer Mode | `cmd.exe //c start ms-settings:developers` | `start ms-settings:developers` |
| Lisensi Android | `winpty flutter doctor --android-licenses` | `flutter doctor --android-licenses` |

Perintah `flutter`, `dart`, `git`, `adb`, dan `java` sama di kedua shell.
