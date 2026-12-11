-- SP SELECT: Customer
-- TODO: implementar consultas y manejo de parámetros.
CREATE OR ALTER PROCEDURE dbo.sps_customer
    @CustomerID  INT           = NULL,
    @CreditLimit MONEY         = NULL,
    @Estado      INT           = 200 OUTPUT,
    @Mensaje     NVARCHAR(250) = N'' OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT OFF;

    SET @Estado = 200;
    SET @Mensaje = N'';

    -- Validacion de limite de credito negativo (400)
    IF @CreditLimit IS NOT NULL AND @CreditLimit < 0
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El limite de credito no puede ser negativo.';
        RETURN;
    END;

    -- Si se especifica un CustomerID, validar que exista (400)
    IF @CustomerID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID
    )
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El CustomerID especificado no existe en Sales.Customer.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            c.CustomerID,
            c.PersonID,
            p.FirstName,
            p.MiddleName,
            c.StoreID,
            c.TerritoryID,
            c.AccountNumber,
            @CreditLimit AS CreditLimit,
            dbo.fn_EvaluarCredito(@CreditLimit) AS EstatusCredito,
            c.ModifiedDate
        FROM Sales.Customer AS c
        LEFT JOIN Person.Person AS p
            ON c.PersonID = p.BusinessEntityID
        WHERE (@CustomerID IS NULL OR c.CustomerID = @CustomerID)
        ORDER BY c.CustomerID DESC;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = N'Consulta ejecutada correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO