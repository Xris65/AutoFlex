@echo off
echo Building AutoFlex APK...
cd app
call flutter clean
call flutter pub get
call flutter build apk --release
copy /y build\app\outputs\flutter-apk\app-release.apk ..\AutoFlex.apk
cd ..
echo Build complete. The APK is in the root folder as AutoFlex.apk.
pause
