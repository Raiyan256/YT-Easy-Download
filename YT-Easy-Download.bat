@echo off
setlocal EnableDelayedExpansion
title YT Easy Download - by Rai
set "BASE=%~dp0"
set "TOOLS=%BASE%code stuff dont edit"
if not exist "%BASE%" mkdir "%BASE%"
if not exist "%BASE%Video" mkdir "%BASE%Video"
if not exist "%BASE%Audio" mkdir "%BASE%Audio"
if not exist "%TOOLS%" mkdir "%TOOLS%"
cd /d "%BASE%"

echo ========================================
echo          YT Easy Download
echo             made by Rai
echo ========================================

rem ===== Check tools =====
set /a FOUND=0
if exist "%TOOLS%\yt-dlp.exe" set /a FOUND+=1
if exist "%TOOLS%\ffmpeg.exe" set /a FOUND+=1
if exist "%TOOLS%\deno.exe" set /a FOUND+=1
echo Checking tools... %FOUND%/3 found

rem ===== Remove broken tools if they cannot run =====
if exist "%TOOLS%\yt-dlp.exe" "%TOOLS%\yt-dlp.exe" --version >nul 2>&1
if errorlevel 1 if exist "%TOOLS%\yt-dlp.exe" ( attrib -R "%TOOLS%\yt-dlp.exe" >nul 2>&1 & del /f /q "%TOOLS%\yt-dlp.exe" )
if exist "%TOOLS%\ffmpeg.exe" "%TOOLS%\ffmpeg.exe" -version >nul 2>&1
if errorlevel 1 if exist "%TOOLS%\ffmpeg.exe" ( attrib -R "%TOOLS%\ffmpeg.exe" >nul 2>&1 & del /f /q "%TOOLS%\ffmpeg.exe" )
if exist "%TOOLS%\deno.exe" "%TOOLS%\deno.exe" --version >nul 2>&1
if errorlevel 1 if exist "%TOOLS%\deno.exe" ( attrib -R "%TOOLS%\deno.exe" >nul 2>&1 & del /f /q "%TOOLS%\deno.exe" )
rem ===== Download missing tools from official sources =====
if not exist "%TOOLS%\yt-dlp.exe" (
  echo Downloading yt-dlp from official GitHub...
  powershell -NoProfile -Command "Invoke-WebRequest 'https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe' -OutFile '%TOOLS%\yt-dlp.exe'; Invoke-WebRequest 'https://github.com/yt-dlp/yt-dlp/releases/latest/download/SHA2-256SUMS' -OutFile '%TOOLS%\SHA2-256SUMS'; $expected=((Get-Content '%TOOLS%\SHA2-256SUMS' | Select-String ' yt-dlp.exe$') -split '\s+')[0]; $actual=(Get-FileHash '%TOOLS%\yt-dlp.exe' -Algorithm SHA256).Hash.ToLower(); if ($actual -ne $expected.ToLower()) { Remove-Item '%TOOLS%\yt-dlp.exe'; Write-Host 'WARNING: yt-dlp file does not match official version. Deleted.' } else { Write-Host 'yt-dlp verified against official hash.' }; Remove-Item '%TOOLS%\SHA2-256SUMS'"
)
if not exist "%TOOLS%\ffmpeg.exe" (
  echo Downloading ffmpeg from official yt-dlp FFmpeg builds...
  powershell -NoProfile -Command "Invoke-WebRequest 'https://github.com/yt-dlp/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip' -OutFile '%TOOLS%\ffmpeg.zip'; Expand-Archive -Force '%TOOLS%\ffmpeg.zip' '%TOOLS%\ffmpeg-temp'; Copy-Item (Get-ChildItem -Recurse '%TOOLS%\ffmpeg-temp' -Filter ffmpeg.exe | Select-Object -First 1).FullName '%TOOLS%\ffmpeg.exe'; Remove-Item -Recurse -Force '%TOOLS%\ffmpeg-temp','%TOOLS%\ffmpeg.zip'"
)
if not exist "%TOOLS%\deno.exe" (
  echo Downloading Deno from official GitHub...
  powershell -NoProfile -Command "Invoke-WebRequest 'https://github.com/denoland/deno/releases/latest/download/deno-x86_64-pc-windows-msvc.zip' -OutFile '%TOOLS%\deno.zip'; Expand-Archive -Force '%TOOLS%\deno.zip' '%TOOLS%'; Remove-Item '%TOOLS%\deno.zip'"
)
if not exist "%TOOLS%\yt-dlp.exe" (
  echo Could not download verified yt-dlp. Check internet and try again.
  pause
  exit /b
)
rem ===== Weekly yt-dlp update =====
powershell -NoProfile -Command "if (-not (Test-Path '%TOOLS%\last-update.txt') -or ((Get-Date) - (Get-Item '%TOOLS%\last-update.txt').LastWriteTime).Days -ge 7) { attrib -R '%TOOLS%\yt-dlp.exe'; & '%TOOLS%\yt-dlp.exe' -U 2>$null; if ($LASTEXITCODE -eq 0) { Set-Content '%TOOLS%\last-update.txt' (Get-Date) } }"
attrib +R "%TOOLS%\yt-dlp.exe" >nul 2>&1
if exist "%TOOLS%\ffmpeg.exe" attrib +R "%TOOLS%\ffmpeg.exe" >nul 2>&1
if exist "%TOOLS%\deno.exe" attrib +R "%TOOLS%\deno.exe" >nul 2>&1
set /a FOUND=0
if exist "%TOOLS%\yt-dlp.exe" set /a FOUND+=1
if exist "%TOOLS%\ffmpeg.exe" set /a FOUND+=1
if exist "%TOOLS%\deno.exe" set /a FOUND+=1
echo Tools ready %FOUND%/3. Python is not needed.
echo.
rem ===== Ask user =====
set /p URL=Paste video link and press Enter: 
if --no-playlist --trim-filenames 150 "!URL!"=="" ( echo No link given. & pause & exit /b )
echo.
echo 1. Video normal
echo 2. Audio MP3
echo 3. Best quality video
echo.
set /p CHOICE=Choose 1, 2 or 3: 
echo.
rem ===== Download =====
if "%CHOICE%"=="2" goto audio
if "%CHOICE%"=="3" goto best
if "%CHOICE%"=="1" goto normal
echo Invalid choice. Run again and choose 1, 2 or 3.
pause
exit /b
:audio
"%TOOLS%\yt-dlp.exe" --ffmpeg-location "%TOOLS%" --js-runtimes "deno:%TOOLS%\deno.exe" --progress-template "download:Downloading %%(progress._percent_str)s complete - %%(progress._speed_str)s - ETA %%(progress._eta_str)s" -x --audio-format mp3 -o "Audio\%%(title)s.%%(ext)s" --no-playlist --trim-filenames 150 "!URL!"
goto done
:best
"%TOOLS%\yt-dlp.exe" --ffmpeg-location "%TOOLS%" --js-runtimes "deno:%TOOLS%\deno.exe" --progress-template "download:Downloading %%(progress._percent_str)s complete - %%(progress._speed_str)s - ETA %%(progress._eta_str)s" -f "bestvideo[vcodec^=avc1]+bestaudio/bestvideo+bestaudio" --merge-output-format mp4 -o "Video\%%(title)s.%%(ext)s" --no-playlist --trim-filenames 150 "!URL!"
goto done
:normal
"%TOOLS%\yt-dlp.exe" --ffmpeg-location "%TOOLS%" --js-runtimes "deno:%TOOLS%\deno.exe" --progress-template "download:Downloading %%(progress._percent_str)s complete - %%(progress._speed_str)s - ETA %%(progress._eta_str)s" -f "best[vcodec^=avc1]/best" -o "Video\%%(title)s.%%(ext)s" --no-playlist --trim-filenames 150 "!URL!"
:done
set "DLERR=%ERRORLEVEL%"
echo.
if not "%DLERR%"=="0" ( echo Download failed. Check link and internet. ) else ( echo Done. Check Video or Audio folder )
pause
