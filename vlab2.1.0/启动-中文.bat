@echo off
chcp 936 >nul
rem ============================================================
rem  VLab 2.1.0 Chinese launcher
rem  -l zh  means: Chinese UI + load assignments\Default_zh.xml
rem  Delete "-l zh" to run the English version.
rem ============================================================
cd /d "%~dp0"
echo 正在启动 VLab（中文界面）...
start "" "D:\Android Studio\jre\bin\java.exe" -jar vlab.jar -l zh
