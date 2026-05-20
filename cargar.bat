@echo off

chcp 1252

set PGPASSWORD=P0stGres$$$
set PSQL="C:\Program Files\PostgreSQL\15\bin\psql.exe" -h 10.20.0.3 -U postgres -d postgres
set LOG=C:\proyectos\postgres\log.txt
::set ARCHIVO=C:\proyectos\postgres\archivo.csv
::set TABLA=clinica.tmp_personas

:: %1 es el archivo que se sube
set ARCHIVO=%1
IF "%ARCHIVO%"=="" (
    echo ERROR: Debe especificar el archivo a subir
    echo Uso: carga.bat "C:\ruta\archivo.csv"
    pause
    exit /b 1
)

:: %2 es la tabla donde se suben
set TABLA=%2
IF "%TABLA%"=="" (
    echo ERROR: Debe especificar la tabla 
    echo Uso: carga.bat "esquema.nombre_tabla"
    pause
    exit /b 1
)

echo %date% %time% - Iniciando > %LOG%

:: Generar el sql en un archivo temporal
set TMPSQL=%TEMP%\carga_tmp.sql

echo \set ON_ERROR_STOP on > %TMPSQL% 
echo TRUNCATE TABLE %TABLA%; >> %TMPSQL%
echo \copy %TABLA% FROM %ARCHIVO% DELIMITER ';' CSV HEADER ENCODING 'LATIN1' >> %TMPSQL%



echo SELECT COUNT(*) AS total_cargado FROM %TABLA%; >> %TMPSQL%
echo SELECT * FROM %TABLA% LIMIT 10; >> %TMPSQL%

:: Ejecutar una sola vez
%PSQL% -f %TMPSQL% >> %LOG% 2>&1

IF %ERRORLEVEL% NEQ 0 (
    echo %date% %time% - ERROR en el proceso >> %LOG%
    echo "ERROR"
    del %TMPSQL%
    pause
    exit /b 1
)

echo %date% %time% - Proceso terminado OK >> %LOG%

:: Borrar el temporal
:: del %TMPSQL%
:: pause