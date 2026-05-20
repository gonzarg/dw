@echo off
chcp 1252


set PGPASSWORD=P0stGres$$$
set PSQL="C:\Program Files\PostgreSQL\15\bin\psql.exe" -h 10.20.0.3 -U postgres -d postgres
set LOG=C:\proyectos\postgres\log.txt
set SQL=C:\proyectos\postgres\carga_cirugia.sql

::set ARCHIVO=C:\proyectos\postgres\archivo.csv
:: %1 es el archivo que se sube
set ARCHIVO=%1
IF "%ARCHIVO%"=="" (
    echo ERROR: Debe especificar el archivo a subir
    echo Uso: carga.bat "C:\ruta\archivo.csv"
    pause
    exit /b 1
)

echo %date% %time% - Iniciando carga de %ARCHIVO% > %LOG%

:: Generar el sql dinamicamente con la ruta del archivo
set TMPSQL=%TEMP%\carga_tmp.sql

echo \set ON_ERROR_STOP on > %TMPSQL%
echo BEGIN; >> %TMPSQL%
echo TRUNCATE TABLE internacion.cirugia_temp; >> %TMPSQL%
echo \copy internacion.cirugia_temp FROM '%ARCHIVO%' DELIMITER ';' CSV HEADER ENCODING 'LATIN1' >> %TMPSQL%
echo INSERT INTO internacion.cirugia >> %TMPSQL%
echo SELECT >> %TMPSQL%
echo     nro_episodio, >> %TMPSQL%
echo     nombre_paciente, >> %TMPSQL%
echo     lib.fh(fecha_inic_cir) fecha_inic_cir, >> %TMPSQL%
echo     lib.fh(fecha_fin_cir) fecha_fin_cir, >> %TMPSQL%
echo     lib.texto_a_entero(nro_protocolo) nro_protocolo, >> %TMPSQL%
echo     CASE WHEN LENGTH(quirofano_nro)=0 THEN NULL ELSE quirofano_nro END quirofano_nro, >> %TMPSQL%
echo     CASE WHEN LENGTH(bacteriologia)=0 THEN NULL ELSE bacteriologia END bacteriologia, >> %TMPSQL%
echo     CASE WHEN LENGTH(rayos_x)=0 THEN NULL ELSE rayos_x END rayos_x, >> %TMPSQL%
echo     CASE WHEN LENGTH(implantes)=0 THEN NULL ELSE implantes END implantes, >> %TMPSQL%
echo     CASE WHEN LENGTH(infiltracion_con_xilocaina)=0 THEN NULL ELSE infiltracion_con_xilocaina END infiltracion_con_xilocaina, >> %TMPSQL%
echo     CAST(hora_entr_quir AS TIME), >> %TMPSQL%
echo     CAST(hora_salida_quir AS TIME), >> %TMPSQL%
echo     CAST(hora_nic_cir AS TIME), >> %TMPSQL%
echo     CAST(hora_fin_cir AS TIME), >> %TMPSQL%
echo     CASE WHEN LENGTH(profilaxis)=0 THEN NULL ELSE profilaxis END profilaxis, >> %TMPSQL%
echo     CASE WHEN LENGTH(tipo_de_anestesia)=0 THEN NULL ELSE tipo_de_anestesia END tipo_de_anestesia, >> %TMPSQL%
echo     CASE WHEN LENGTH(anatomia_patologica)=0 THEN NULL ELSE anatomia_patologica END anatomia_patologica, >> %TMPSQL%
echo     tipo_cirugia, >> %TMPSQL%
echo     CASE WHEN LENGTH(procedimiento_1)=0 THEN NULL ELSE procedimiento_1 END procedimiento_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(desc_procedimient_1)=0 THEN NULL ELSE desc_procedimient_1 END desc_procedimient_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(procedimiento_2)=0 THEN NULL ELSE procedimiento_2 END procedimiento_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(desc_procedimiento_2)=0 THEN NULL ELSE desc_procedimiento_2 END desc_procedimiento_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(diagnostico_1)=0 THEN NULL ELSE diagnostico_1 END diagnostico_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(desc_diagnostico_1)=0 THEN NULL ELSE desc_diagnostico_1 END desc_diagnostico_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(diagnostico_2)=0 THEN NULL ELSE diagnostico_2 END diagnostico_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(desc_diagnostico_2)=0 THEN NULL ELSE desc_diagnostico_2 END desc_diagnostico_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(cirujano)=0 THEN NULL ELSE cirujano END cirujano, >> %TMPSQL%
echo     CASE WHEN LENGTH(ayudante_1)=0 THEN NULL ELSE ayudante_1 END ayudante_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(ayudant_2)=0 THEN NULL ELSE ayudant_2 END ayudant_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(ayudant_3)=0 THEN NULL ELSE ayudant_3 END ayudant_3, >> %TMPSQL%
echo     CASE WHEN LENGTH(anestesista)=0 THEN NULL ELSE anestesista END anestesista, >> %TMPSQL%
echo     CASE WHEN LENGTH(instrumentadora_1)=0 THEN NULL ELSE instrumentadora_1 END instrumentadora_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(instrumentadora_2)=0 THEN NULL ELSE instrumentadora_2 END instrumentadora_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(circulante_1)=0 THEN NULL ELSE circulante_1 END circulante_1, >> %TMPSQL%
echo     CASE WHEN LENGTH(circulante_2)=0 THEN NULL ELSE circulante_2 END circulante_2, >> %TMPSQL%
echo     CASE WHEN LENGTH(monitorista)=0 THEN NULL ELSE monitorista END monitorista, >> %TMPSQL%
echo     uo_medica, >> %TMPSQL%
echo     lib.fh(fecha_entr_quir) fecha_entr_quir, >> %TMPSQL%
echo     lib.fh(fecha_salida_quir) fecha_salida_quir >> %TMPSQL%
echo FROM internacion.cirugia_temp ct >> %TMPSQL%
echo WHERE NOT EXISTS ( >> %TMPSQL%
echo     SELECT 1 FROM internacion.cirugia >> %TMPSQL%
echo     WHERE nro_protocolo::text = ct.nro_protocolo >> %TMPSQL%
echo ); >> %TMPSQL%
echo UPDATE internacion.cirugia SET tipo_procedimiento = 'Hemodinámico' WHERE (uo_medica = 'UQ-HEMD' OR uo_medica = 'UQ-TDOL') AND tipo_procedimiento IS NULL; >> %TMPSQL%
echo UPDATE internacion.cirugia SET tipo_procedimiento = 'Quirúrgico' WHERE uo_medica != 'UQ-HEMD' AND uo_medica != 'UQ-TDOL' AND tipo_procedimiento IS NULL; >> %TMPSQL%
echo SELECT COUNT(*) AS total_insertados FROM internacion.cirugia_temp; >> %TMPSQL%
echo COMMIT; >> %TMPSQL%

:: Ejecutar una sola vez
%PSQL% -f %TMPSQL% >> %LOG% 2>&1

IF %ERRORLEVEL% NEQ 0 (
    echo %date% %time% - ERROR en el proceso >> %LOG%
    echo ERROR - Revisar %LOG%
    del %TMPSQL%
::  pause
    exit /b 1
)

echo %date% %time% - Proceso terminado OK >> %LOG%
del %TMPSQL%
