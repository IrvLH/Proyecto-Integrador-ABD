-- SP UPDATE: Customer
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE OR ALTER PROCEDURE dbo.spu_customer
    @CustomerID   INT,
    @PersonID     INT           = NULL,
    @StoreID      INT           = NULL,
    @TerritoryID  INT           = NULL,
    @CreditLimit  MONEY         = NULL,
    @Estado       INT           = 200 OUTPUT,
    @Mensaje      NVARCHAR(250) = N'' OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT OFF;

    SET @Estado = 200;
    SET @Mensaje = N'';

    -- Validaciones previas de existencia, negocio y llaves foraneas (400)
    IF @CustomerID IS NULL OR NOT EXISTS (
        SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID
    )
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El CustomerID especificado no existe en Sales.Customer.';
        RETURN;
    END;

    IF @CreditLimit IS NOT NULL AND @CreditLimit < 0
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El limite de credito no puede ser negativo.';
        RETURN;
    END;

    IF @PersonID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM Person.Person WHERE BusinessEntityID = @PersonID
    )
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El PersonID especificado no existe en Person.Person.';
        RETURN;
    END;

    IF @StoreID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM Sales.Store WHERE BusinessEntityID = @StoreID
    )
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El StoreID especificado no existe en Sales.Store.';
        RETURN;
    END;

    IF @TerritoryID IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID = @TerritoryID
    )
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El TerritoryID especificado no existe en Sales.SalesTerritory.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Sales.Customer
        SET
            PersonID     = @PersonID,
            StoreID      = @StoreID,
            TerritoryID  = @TerritoryID,
            ModifiedDate = GETDATE()
        WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

        DECLARE @EstatusCredito VARCHAR(15) = dbo.fn_EvaluarCredito(@CreditLimit);
        SET @Estado = 200;
        SET @Mensaje = N'Cliente actualizado correctamente. Estatus de credito: ' + CAST(@EstatusCredito AS NVARCHAR(15)) + N'.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO