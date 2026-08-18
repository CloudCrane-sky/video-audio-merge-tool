@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

rem Batch merge same-name .mp4 + .m4a into one .mkv (lossless, originals untouched)
rem Usage: drag the folder onto this bat file
rem Output goes to a "merged" subfolder inside that folder

set "FFMPEG=%~dp0ffmpeg_bin\ffmpeg.exe"

if not exist "%FFMPEG%" (
  echo [ERROR] ffmpeg not found: %FFMPEG%
  echo Make sure the ffmpeg_bin folder is still on the Desktop.
  echo.
  pause
  exit /b 1
)

set "TARGET=%~1"
if "%TARGET%"=="" (
  echo ============================================
  echo  Drag the folder you want to process onto this bat file.
  echo ============================================
  echo.
  pause
  exit /b 1
)

pushd "%TARGET%"
echo Folder: %CD%
echo --------------------------------------------

if not exist "merged" mkdir "merged"
set /a ok=0
set /a skip=0
set /a fail=0
set /a done=0

for %%v in (*.mp4) do (
  set "base=%%~nv"
  if exist "merged\!base!.mkv" (
    echo [done] already merged, skip: !base!
    set /a done+=1
  ) else if exist "!base!.m4a" (
    echo [merge] !base!
    "%FFMPEG%" -i "%%v" -i "!base!.m4a" -c:v copy -c:a copy -shortest "merged\!base!.mkv" -y -loglevel error
    if errorlevel 1 (
      echo    copy failed, retry with audio re-encode...
      "%FFMPEG%" -i "%%v" -i "!base!.m4a" -c:v copy -c:a aac -shortest "merged\!base!.mkv" -y -loglevel error
      if errorlevel 1 (
        echo    still failed
        set /a fail+=1
      ) else (
        echo    re-encode ok
        set /a ok+=1
      )
    ) else (
      set /a ok+=1
    )
  ) else (
    echo [skip] no matching .m4a for: !base!
    set /a skip+=1
  )
)

echo ============================================
echo DONE - ok:!ok!  done:!done!  skip:!skip!  fail:!fail!
echo Output folder: %CD%\merged
echo ============================================
popd
echo.
echo Finished. Press any key to close.
pause >nul
