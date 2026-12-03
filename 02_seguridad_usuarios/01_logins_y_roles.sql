USE master;
GO

-- 1. Logins a nivel de servidor (instancia)
IF SUSER_ID(N'login_abd_rrhh') IS NULL
    CREATE LOGIN [login_abd_rrhh] WITH PASSWORD = N'ContraseñaSegura26', CHECK_POLICY = ON;
GO

IF SUSER_ID(N'login_abd_produccion') IS NULL
    CREATE LOGIN [login_abd_produccion] WITH PASSWORD = N'ContraseñaSegura26', CHECK_POLICY = ON;
GO

IF SUSER_ID(N'login_abd_ventas') IS NULL
    CREATE LOGIN [login_abd_ventas] WITH PASSWORD = N'ContraseñaSegura26', CHECK_POLICY = ON;
GO

-- 2. Usuarios de base de datos en AdventureWorks2014
USE [AdventureWorks2014];
GO

IF USER_ID(N'usr_abd_rrhh') IS NULL
    CREATE USER [usr_abd_rrhh] FOR LOGIN [login_abd_rrhh];
GO

IF USER_ID(N'usr_abd_produccion') IS NULL
    CREATE USER [usr_abd_produccion] FOR LOGIN [login_abd_produccion];
GO

IF USER_ID(N'usr_abd_ventas') IS NULL
    CREATE USER [usr_abd_ventas] FOR LOGIN [login_abd_ventas];
GO

-- 3. Roles funcionales
IF DATABASE_PRINCIPAL_ID(N'rol_rrhh_operativo') IS NULL
    CREATE ROLE [rol_rrhh_operativo];
GO

IF DATABASE_PRINCIPAL_ID(N'rol_produccion_catalogo') IS NULL
    CREATE ROLE [rol_produccion_catalogo];
GO

IF DATABASE_PRINCIPAL_ID(N'rol_ventas_clientes') IS NULL
    CREATE ROLE [rol_ventas_clientes];
GO

-- 4. Asignar usuarios a sus roles funcionales
ALTER ROLE [rol_rrhh_operativo] ADD MEMBER [usr_abd_rrhh];
ALTER ROLE [rol_produccion_catalogo] ADD MEMBER [usr_abd_produccion];
ALTER ROLE [rol_ventas_clientes] ADD MEMBER [usr_abd_ventas];
GO

-- 5. Asignaciones GRANT y DENY (Principio de mínimo privilegio)

-- Rol 1: Recursos Humanos (gestión de empleados sin eliminación física ni acceso a historial salarial)
GRANT CONNECT TO [rol_rrhh_operativo];
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[HumanResources] TO [rol_rrhh_operativo];
DENY DELETE ON SCHEMA::[HumanResources] TO [rol_rrhh_operativo];
DENY SELECT ON OBJECT::[HumanResources].[EmployeePayHistory] TO [rol_rrhh_operativo];
DENY SELECT ON SCHEMA::[Sales] TO [rol_rrhh_operativo];
GO

-- Rol 2: Producción y Catálogo (consulta y actualización de productos sin borrar ni ver RRHH)
GRANT CONNECT TO [rol_produccion_catalogo];
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[Production] TO [rol_produccion_catalogo];
DENY DELETE ON SCHEMA::[Production] TO [rol_produccion_catalogo];
DENY SELECT ON SCHEMA::[HumanResources] TO [rol_produccion_catalogo];
GO

-- Rol 3: Ventas y Clientes (gestión de clientes sin borrar registros ni ver datos internos de RRHH)
GRANT CONNECT TO [rol_ventas_clientes];
GRANT SELECT, INSERT, UPDATE ON SCHEMA::[Sales] TO [rol_ventas_clientes];
DENY DELETE ON SCHEMA::[Sales] TO [rol_ventas_clientes];
DENY SELECT ON SCHEMA::[HumanResources] TO [rol_ventas_clientes];
GO