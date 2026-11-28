@echo off
title Safaynta Computer (GUI)
echo Safaynta Computer - waxaa la furayaa barnaamijka...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','%~dp0Safaynta.ps1'"