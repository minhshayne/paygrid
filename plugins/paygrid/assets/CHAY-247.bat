@echo off
rem Bam dup de CEO lam viec lien tuc. Dong cua so nay de dung.
chcp 65001 >nul
cd /d "%~dp0"
set GIAY=__GIAY__
set NGHI_LOI=1800
if %GIAY% GTR 1800 set NGHI_LOI=%GIAY%
set "PATH=%USERPROFILE%\.local\bin;%PATH%"

where claude >nul 2>nul
if errorlevel 1 (
  echo Chua tim thay Claude Code tren may nay. Xem cach cai: https://code.claude.com/docs/en/setup
  pause
  exit /b 1
)
start "" "BAO-CAO.html"

:lap
echo [%date% %time:~0,5%] CEO bat dau mot luot lam viec...
call claude -p "/paygrid:luot" <nul 2>mmo-data\loi.txt
set MA_LOI=%errorlevel%
type mmo-data\loi.txt
findstr /c:"has not been trusted" mmo-data\loi.txt >nul
if not errorlevel 1 (
  echo Thu muc nay chua duoc tin cay nen CEO khong duoc phep lam gi.
  echo Hay mo Claude Code trong thu muc nay mot lan, chon dong y tin cay, roi bam dup lai file nay.
  pause
  exit /b 1
)
if not "%MA_LOI%"=="0" (
  echo Luot nay khong chay duoc. Co the het han muc, mat mang hoac chua dang nhap.
  timeout /t %NGHI_LOI% /nobreak
) else (
  echo Xong mot luot. Dong cua so nay de dung han.
  timeout /t %GIAY% /nobreak
)
goto lap
