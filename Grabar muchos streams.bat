@echo off
setlocal EnableDelayedExpansion

echo ================================
echo   PROGRAMAR GRABACION M3U8
echo ================================

:: === CONFIGURACION ===
set MAX_STREAMS=5
set FFMPEG=C:\ffmpeg\bin\ffmpeg.exe

:: === DATOS GENERALES ===
set /p START_TIME=Introduce la hora de inicio (HH:MM, 24h): 
set /p DURATION_MIN=Duracion de la grabacion (en minutos): 
set /a DURATION_SEC=%DURATION_MIN%*60

set BASE_DIR=%cd%
set OUTPUT_DIR=%BASE_DIR%\grabaciones
set LOG_DIR=%BASE_DIR%\logs

if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

echo.
echo Puedes ingresar hasta %MAX_STREAMS% streams
echo Presiona ENTER sin URL para terminar
echo.

set COUNT=0

:STREAM_LOOP
if %COUNT% GEQ %MAX_STREAMS% goto END_INPUT

set /a COUNT+=1

echo -------------------------------
echo Stream %COUNT% de %MAX_STREAMS%
echo -------------------------------

set /p M3U8_URL=Introduce la URL del stream m3u8: 
if "%M3U8_URL%"=="" (
    set /a COUNT-=1
    goto END_INPUT
)

set /p OUTPUT_NAME=Nombre del archivo (sin espacios): 

set OUTPUT_FILE=%OUTPUT_DIR%\%OUTPUT_NAME%.ts
set RECORD_SCRIPT=%BASE_DIR%\_record_%OUTPUT_NAME%.bat
set LOG_FILE=%LOG_DIR%\%OUTPUT_NAME%.log
set TASK_NAME=Grabacion_M3U8_%OUTPUT_NAME%

:: === SCRIPT DE GRABACION ===
echo @echo off > "%RECORD_SCRIPT%"
echo "%FFMPEG%" -y -loglevel info -stats ^> "%LOG_FILE%" 2^>^&1 ^&^& echo FINALIZADO >> "%LOG_FILE%" >> "%RECORD_SCRIPT%"
echo "%FFMPEG%" -reconnect 1 -reconnect_streamed 1 -reconnect_delay_max 5 -i "%M3U8_URL%" -map 0:v -map 0:a? -t %DURATION_SEC% -c:v copy -c:a aac -b:a 128k -movflags +faststart "%OUTPUT_FILE%" >> "%RECORD_SCRIPT%"

:: === TAREA PROGRAMADA ===
schtasks /create ^
 /sc once ^
 /st %START_TIME% ^
 /tn "%TASK_NAME%" ^
 /tr "cmd /c \"%RECORD_SCRIPT%\"" ^
 /f

echo Tarea creada correctamente: %TASK_NAME%
echo Archivo: %OUTPUT_FILE%
echo.

goto STREAM_LOOP

:END_INPUT
echo ================================
echo PROGRAMACION FINALIZADA
echo Streams programados: %COUNT%
echo Hora inicio: %START_TIME%
echo Duracion: %DURATION_MIN% minutos
echo ================================
echo.

pause


