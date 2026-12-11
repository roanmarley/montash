@echo off
chcp 65001 >nul
title Установка KillCut
set "APPDIR=%LOCALAPPDATA%\KillCut"
set "DESK=%USERPROFILE%\Desktop\KillCut.lnk"
set "MENU=%APPDATA%\Microsoft\Windows\Start Menu\Programs\KillCut.lnk"

if exist "%APPDIR%" goto ALREADY

echo === Установка KillCut ===
echo Папка установки: %APPDIR%
choice /c YN /m "Установить"
if errorlevel 2 goto END
mkdir "%APPDIR%"
mkdir "%APPDIR%\Montages"
copy /y "%~dp0killcut.html" "%APPDIR%\killcut.html" >nul
if errorlevel 1 (echo Ошибка: killcut.html не найден рядом с установщиком.& goto END)
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$h='%APPDIR%\killcut.html';$u='file:///'+($h -replace '\\','/');" ^
 "$b=@('C:\Program Files\Google\Chrome\Application\chrome.exe','C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe','C:\Program Files\Microsoft\Edge\Application\msedge.exe')|?{Test-Path $_}|select -first 1;" ^
 "$w=New-Object -ComObject WScript.Shell;" ^
 "foreach($p in @('%DESK%','%MENU%')){$s=$w.CreateShortcut($p);if($b){$s.TargetPath=$b;$s.Arguments='--app=\"'+$u+'\"'}else{$s.TargetPath=$h};$s.WorkingDirectory='%APPDIR%';$s.Save()}"
echo.
echo Готово! Ярлык KillCut создан на рабочем столе и в меню Пуск.
goto END

:ALREADY
echo KillCut уже установлен в %APPDIR%
choice /c YN /m "Удалить приложение и все его папки (включая сохранённые монтажи)"
if errorlevel 2 goto END
taskkill /f /fi "WINDOWTITLE eq KillCut*" >nul 2>&1
rmdir /s /q "%APPDIR%"
del /f /q "%DESK%" "%MENU%" >nul 2>&1
echo KillCut полностью удалён. Запусти установщик ещё раз, чтобы установить заново.

:END
echo.
pause
