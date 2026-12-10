-- SP DELETE: Employee
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE OR ALTER PROCEDURE HumanResources.spd_employee
    @BusinessEntityID INT,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Validar que el BusinessEntityID sea positivo
        IF @BusinessEntityID IS NULL OR @BusinessEntityID <= 0
        BEGIN
            SET @status = 400;
            SET @message = N'Error: BusinessEntityID debe ser un valor positivo.';
            RETURN;
        END

        -- Verificar si el empleado existe
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @status = 404;
            SET @message = N'Error: Empleado no encontrado.';
            RETURN;
        END

        -- Verificar si el empleado ya está inactivo
        IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID AND CurrentFlag = 0)
        BEGIN
            SET @status = 409;
            SET @message = N'Conflicto: El empleado ya se encuentra inactivo / eliminado previamente.';
            RETURN;
        END

        BEGIN TRANSACTION;
        
        UPDATE HumanResources.Employee
        SET 
            CurrentFlag = 0,
            ModifiedDate = GETDATE()
        WHERE BusinessEntityID = @BusinessEntityID;

        -- Si tiene departamento activo, cerrar su fecha fin
        UPDATE HumanResources.EmployeeDepartmentHistory
        SET 
            EndDate = CAST(GETDATE() AS DATE),
            ModifiedDate = GETDATE()
        WHERE BusinessEntityID = @BusinessEntityID 
        AND EndDate IS NULL;

        COMMIT TRANSACTION;

        SET @status = 200;
        SET @message = N'Empleado dado de baja correctamente.';

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @status = 500;
        SET @message = 'Error: ' + ERROR_MESSAGE();
    END CATCH
END;
