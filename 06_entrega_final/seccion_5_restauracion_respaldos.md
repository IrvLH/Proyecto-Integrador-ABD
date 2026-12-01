# Sección 5. Respaldos, recuperación y simulacro de restauración

## 5.1. Objetivo

Establecer un procedimiento de respaldo y recuperación para la base de datos AdventureWorks2014 que permita proteger la información y recuperar el servicio ante fallos, errores operativos o pérdida de archivos.

## 5.2. Preparación de la base de datos

Se utiliza el respaldo proporcionado AdventureWorks2014.bak. Antes de restaurarlo se consulta su contenido mediante RESTORE FILELISTONLY para identificar los nombres lógicos de los archivos de datos y de registro. La restauración se realiza en SQL Server con rutas físicas válidas para el servicio del motor.

Después de la restauración se ejecuta DBCC CHECKDB para comprobar la consistencia lógica y física de la base de datos.

## 5.3. Estrategia de respaldos

La estrategia contempla tres tipos de respaldo:

| Tipo | Archivo | Propósito |
|---|---|---|
| Completo | .bak | Copia integral de la base de datos. Es la base de la cadena de recuperación. |
| Diferencial | .bak | Almacena los cambios realizados desde el último respaldo completo. |
| Registro de transacciones | .trn | Conserva las transacciones registradas desde el último respaldo del log y permite recuperación a un momento determinado. |

La rutina configura el modelo de recuperación FULL, genera los tres respaldos con compresión y checksum, y ejecuta RESTORE VERIFYONLY para verificar que los archivos puedan leerse.

Los respaldos deben almacenarse en una unidad con espacio suficiente y con permisos para la cuenta del servicio de SQL Server. La ruta de destino debe adaptarse al entorno donde se ejecuta el motor.

## 5.4. Limpieza controlada de objetos

La limpieza se limita a objetos temporales cuyo nombre comienza con tmp_. Se consideran procedimientos, vistas, funciones, desencadenadores, sinónimos, secuencias y tablas de usuario. No se eliminan tablas, procedimientos ni demás objetos propios de AdventureWorks2014. Esta convención evita afectar los objetos originales de la base de datos.

## 5.5. Simulacro de restauración

El notebook 05_notebooks/03_simulacro_restauracion.ipynb automatiza el ejercicio con una conexión ODBC a SQL Server:

1. Comprueba que AdventureWorks2014 exista.
2. Genera un respaldo completo, uno diferencial y uno del registro de transacciones.
3. Ejecuta RESTORE VERIFYONLY con CHECKSUM para cada archivo.
4. Consulta los nombres lógicos del respaldo completo.
5. Restaura los respaldos en una base independiente llamada AdventureWorks2014_Simulacro.
6. Aplica STOPAT al respaldo del registro para ensayar la recuperación a un instante específico.
7. Consulta el estado final de la base restaurada.

La prueba no sobrescribe la base original. El usuario de SQL Server necesita permisos suficientes para respaldar y restaurar bases de datos. También debe existir previamente la carpeta de respaldo y las carpetas de datos y log en el servidor.

## 5.6. Consideraciones y resultados esperados

La restauración se considera satisfactoria cuando RESTORE VERIFYONLY finaliza sin errores, la base AdventureWorks2014_Simulacro queda en estado ONLINE y las consultas de validación pueden ejecutarse.

Para una recuperación real se debe conservar la secuencia correcta de respaldos: completo, diferencial correspondiente y respaldos de log posteriores. El valor STOPAT debe corresponder a un momento cubierto por la cadena de registros disponible. La ejecución del simulacro debe documentarse con fecha, rutas utilizadas, mensajes de SQL Server y estado final.

## 5.7. Archivos de la implementación

- 01_restauracion/01_restore_adventureworks.sql
- 01_restauracion/02_limpieza_objetos.sql
- 04_respaldos_recuperacion/01_rutina_respaldos.sql
- 05_notebooks/03_simulacro_restauracion.ipynb

Los archivos binarios de origen y las evidencias de ejecución deben conservarse junto con la entrega final.