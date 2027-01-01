@echo off
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0restore_assets.ps1"
