@echo off
echo Running AutoFlex Flutter App...
cd app
call flutter clean
call flutter pub get
call flutter run -d windows
cd ..
pause
