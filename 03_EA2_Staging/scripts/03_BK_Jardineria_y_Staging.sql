/* =====================================================================
   03_BK_Jardineria_y_Staging.sql
   Copias de seguridad (BK) de las dos bases de datos.
   Ejecutar despues de 01_Jardineria_corregido.sql y 02_Staging_Jardineria.sql.

   IMPORTANTE: la carpeta C:\BK debe existir en el equipo donde corre SQL Server
   (si no existe, crearla o cambiar la ruta de los dos BACKUP).
   Los archivos .bak que se generan se copian a la carpeta BK\ del .zip.
   ===================================================================== */
USE master;
GO

-- BK de la base de datos origen
BACKUP DATABASE jardineria
TO DISK = N'C:\BK\Jardineria.bak'
WITH FORMAT, INIT, NAME = N'jardineria - copia completa', STATS = 10;
GO

-- BK de la base de datos Staging
BACKUP DATABASE Staging_Jardineria
TO DISK = N'C:\BK\Staging_Jardineria.bak'
WITH FORMAT, INIT, NAME = N'Staging_Jardineria - copia completa', STATS = 10;
GO

-- Comprobar que los archivos de respaldo quedaron bien (debe decir "valido")
RESTORE VERIFYONLY FROM DISK = N'C:\BK\Jardineria.bak';
RESTORE VERIFYONLY FROM DISK = N'C:\BK\Staging_Jardineria.bak';
GO
