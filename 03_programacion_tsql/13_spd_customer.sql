-- SP DELETE: Customer
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE OR ALTER PROCEDURE dbo.spd_customer_cascada
    @CustomerID INT,
    @Estado     INT           = 200 OUTPUT,
    @Mensaje    NVARCHAR(250) = N'' OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT OFF;

    SET @Estado = 200;
    SET @Mensaje = N'';

    -- Validacion previa de existencia del cliente (400)
    IF @CustomerID IS NULL OR NOT EXISTS (
        SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID
    )
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'El CustomerID especificado no existe en Sales.Customer.';
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Borrar motivos de orden asociados a las ventas del cliente
        DELETE sr
        FROM Sales.SalesOrderHeaderSalesReason AS sr
        INNER JOIN Sales.SalesOrderHeader AS soh
            ON sr.SalesOrderID = soh.SalesOrderID
        WHERE soh.CustomerID = @CustomerID;

        -- 2. Borrar detalles de orden asociados a las ventas del cliente
        DELETE sod
        FROM Sales.SalesOrderDetail AS sod
        INNER JOIN Sales.SalesOrderHeader AS soh
            ON sod.SalesOrderID = soh.SalesOrderID
        WHERE soh.CustomerID = @CustomerID;

        -- 3. Borrar encabezados de orden del cliente
        DELETE FROM Sales.SalesOrderHeader
        WHERE CustomerID = @CustomerID;

        -- 4. Borrar finalmente al cliente
        DELETE FROM Sales.Customer
        WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = N'Cliente y registros dependientes eliminados correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO