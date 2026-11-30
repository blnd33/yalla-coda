@echo off
setlocal EnableExtensions
title Yalla Coda - test launcher

rem ===================================================================
rem  Yalla Coda - one-click test launcher (Windows)
rem  Needs only XAMPP. Double-click this file.
rem  If XAMPP is not in C:\xampp or D:\xampp, put its folder here:
set "XAMPP="
rem ===================================================================

set "ROOT=%~dp0"
set "PORT=8090"
set "BASE=http://127.0.0.1:%PORT%"

echo.
echo  ==============================================
echo   Yalla Coda - getting everything ready...
echo  ==============================================
echo.

rem ---- 1. Find XAMPP ------------------------------------------------
if not defined XAMPP if exist "C:\xampp\php\php.exe" set "XAMPP=C:\xampp"
if not defined XAMPP if exist "D:\xampp\php\php.exe" set "XAMPP=D:\xampp"
if not defined XAMPP if exist "E:\xampp\php\php.exe" set "XAMPP=E:\xampp"
if not defined XAMPP goto :no_xampp
if not exist "%XAMPP%\php\php.exe" goto :no_xampp
if not exist "%XAMPP%\mysql\bin\mysql.exe" goto :no_xampp
set "PHP=%XAMPP%\php\php.exe"
set "MYSQL=%XAMPP%\mysql\bin\mysql.exe"
set "MYSQLADMIN=%XAMPP%\mysql\bin\mysqladmin.exe"
echo  [1/5] XAMPP found in %XAMPP%

rem ---- 2. Make sure MySQL is running ----------------------------------
"%MYSQLADMIN%" -u root --connect-timeout=2 ping >nul 2>&1
if not errorlevel 1 goto :mysql_ok
echo  [2/5] Starting MySQL...
if exist "%XAMPP%\mysql_start.bat" (
    start "MySQL (Yalla Coda) - keep open" /min cmd /c "cd /d "%XAMPP%" && mysql_start.bat"
) else (
    start "MySQL (Yalla Coda) - keep open" /min "%XAMPP%\mysql\bin\mysqld.exe" --defaults-file="%XAMPP%\mysql\bin\my.ini" --standalone
)
set /a TRIES=0
:wait_mysql
set /a TRIES+=1
timeout /t 2 /nobreak >nul
"%MYSQLADMIN%" -u root --connect-timeout=2 ping >nul 2>&1
if not errorlevel 1 goto :mysql_ok
if %TRIES% lss 20 goto :wait_mysql
echo.
echo  [X] MySQL did not start.
echo      Open the XAMPP Control Panel, click Start next to MySQL,
echo      then double-click START-TEST.bat again.
goto :fail
:mysql_ok
echo  [2/5] MySQL is running

rem ---- 3. Create / update the database (safe to run again) -----------
"%MYSQL%" -u root < "%ROOT%backend\schema.sql"
if errorlevel 1 (
    echo.
    echo  [X] Could not create the database.
    echo      If your MySQL "root" user has a password, set it in
    echo      backend\config\db.php ^(DB_PASS^) and import
    echo      backend\schema.sql from phpMyAdmin instead.
    goto :fail
)
echo  [3/5] Database "yalla_coda" is ready

rem ---- 4. Start the game + backend server -------------------------------
netstat -ano | findstr /r /c:"127.0.0.1:%PORT% .*LISTENING" /c:"0.0.0.0:%PORT% .*LISTENING" >nul
if not errorlevel 1 (
    echo  [4/5] Something is already running on port %PORT% - reusing it
    echo        ^(if the game does not load, close other "Yalla Coda server"
    echo        windows and run this file again^)
    goto :open
)
start "Yalla Coda server - KEEP THIS WINDOW OPEN (close it to stop)" "%PHP%" -S 127.0.0.1:%PORT% -t "%ROOT%."
set /a TRIES=0
:wait_php
set /a TRIES+=1
timeout /t 1 /nobreak >nul
netstat -ano | findstr /r /c:"127.0.0.1:%PORT% .*LISTENING" >nul
if not errorlevel 1 goto :php_ok
if %TRIES% lss 15 goto :wait_php
echo.
echo  [X] The server did not start. Look at the "Yalla Coda server" window
echo      for an error message.
goto :fail
:php_ok
echo  [4/5] Server is running on %BASE%

:open
rem ---- 5. Open the game and the admin panel -----------------------------
start "" "%BASE%/play/"
timeout /t 1 /nobreak >nul
start "" "%BASE%/backend/admin/"
echo  [5/5] Opened the game and the admin panel in your browser
echo.
echo  ==============================================
echo   READY
echo  ==============================================
echo.
echo   Game:         %BASE%/play/
echo   Admin panel:  %BASE%/backend/admin/
echo                 user: admin    password: admin123
echo.
echo   What to test: see TEST-REPORT.md  (Arabic: TEST-REPORT.ar.md)
echo.
echo   To stop: close the "Yalla Coda server" window.
echo.
pause
exit /b 0

:no_xampp
echo.
echo  [X] XAMPP was not found.
echo      1. Install XAMPP from https://www.apachefriends.org/
echo      2. Double-click START-TEST.bat again.
echo      If XAMPP is installed in another folder, open this file in
echo      Notepad and put the folder on the line:  set "XAMPP="
goto :fail

:fail
echo.
pause
exit /b 1
