/* =====================================================================
   EA3 - Proceso ETL | Grupo 16 | Base de Datos II
   Script 07: Copias de seguridad (.bak) de las tres bases de datos
   ANTES de ejecutar: la carpeta C:\BK debe existir.
   ===================================================================== */
USE master;
GO
BACKUP DATABASE jardineria TO DISK = 'C:\BK\EA3_Jardineria.bak'
WITH INIT, FORMAT, CHECKSUM, STATS = 25, NAME = 'EA3 - jardineria (origen)';
GO
BACKUP DATABASE Staging_Jardineria TO DISK = 'C:\BK\EA3_Staging_Jardineria.bak'
WITH INIT, FORMAT, CHECKSUM, STATS = 25, NAME = 'EA3 - Staging_Jardineria';
GO
BACKUP DATABASE DM_Jardineria TO DISK = 'C:\BK\EA3_DM_Jardineria.bak'
WITH INIT, FORMAT, CHECKSUM, STATS = 25, NAME = 'EA3 - DM_Jardineria (data mart)';
GO
-- Verificar que los archivos se pueden restaurar (debe decir "The backup set on file 1 is valid")
RESTORE VERIFYONLY FROM DISK = 'C:\BK\EA3_Jardineria.bak' WITH CHECKSUM;
RESTORE VERIFYONLY FROM DISK = 'C:\BK\EA3_Staging_Jardineria.bak' WITH CHECKSUM;
RESTORE VERIFYONLY FROM DISK = 'C:\BK\EA3_DM_Jardineria.bak' WITH CHECKSUM;
GO
