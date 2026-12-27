@echo off
title Make YT Download Shortcut
powershell -NoProfile -Command "$d='%~dp0'; $s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\YT Download.lnk'); $s.TargetPath=$d+'YT-Easy-Download.bat'; $s.WorkingDirectory=$d; if (Test-Path ($d+'icon.ico')) { $s.IconLocation=$d+'icon.ico' }; $s.Save()"
echo Shortcut created on Desktop: YT Download
pause
