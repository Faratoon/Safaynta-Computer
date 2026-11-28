@echo off
title Safaynta Computer (Web)
echo Safaynta Computer web - browser-ka ayaa kuu furmi doona...
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Safaynta-Web.ps1"