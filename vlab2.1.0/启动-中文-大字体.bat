@echo off
chcp 936 >nul
rem ============================================================
rem  VLab 2.1.0 Chinese launcher with LARGER UI fonts (11pt -> 15pt)
rem  Uses the patched copy vlab-bigfont.jar; vlab.jar stays untouched.
rem ============================================================
cd /d "%~dp0"
echo 正在启动 VLab（中文 + 大字体）...
start "" "D:\Android Studio\jre\bin\java.exe" -jar vlab-bigfont.jar -l zh
