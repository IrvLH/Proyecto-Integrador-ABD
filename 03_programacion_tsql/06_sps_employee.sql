-- SP SELECT: Employee
-- TODO: implementar consultas y manejo de parámetros.
CREATE OR ALTER PROCEDURE HumanResources.sps_employee
    @BusinessEntityID INT = NULL,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
       
        IF @BusinessEntityID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @status = 404;
            SET @message = N'Error: El empleado especificado no existe.';
            RETURN;
        END

        SELECT 
        BusinessEntityID,
        NationalIDNumber,
        LoginID,
        ISNULL(CAST(OrganizationNode AS NVARCHAR(50)), N'No especificado') AS OrganizationNode,
        ISNULL(CAST(OrganizationLevel AS NVARCHAR(20)), N'No especificado') AS OrganizationLevel,
        JobTitle,
        BirthDate,
        dbo.fn_CalcularEdad(BirthDate) AS Edad,
        MaritalStatus,
        Gender,
        HireDate,
        SalariedFlag,
        VacationHours,
        SickLeaveHours,
        CurrentFlag,
        rowguid,
        ModifiedDate
        FROM HumanResources.Employee
        WHERE BusinessEntityID = ISNULL(@BusinessEntityID, BusinessEntityID);

        SET @status = 200;
        SET @message = N'Reporte generado correctamente.';
        
    END TRY
    BEGIN CATCH
        SET @status = 500;
        SET @message = N'Error: ' + ERROR_MESSAGE();
    END CATCH
END;
