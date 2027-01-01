@echo off
rem Dvoen klik: vazstanovyava 3D modelite i zvucite ot assets_b64\
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0restore_assets.ps1"
