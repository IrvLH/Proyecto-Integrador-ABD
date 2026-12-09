-- SP DELETE: Product
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE PROCEDURE Production.spd_product
    @ProductID INT,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

    -- Verificar que el ProductID es válido
        IF @ProductID IS NULL
        BEGIN
            SET @status = 400;
            SET @message = N'Error: Debe proporcionar un ProductID válido.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID)
        BEGIN
            SET @status = 404;
            SET @message = N'Error: Producto no encontrado.';
            RETURN;
        END

        -- Verificar si el producto esta descontinuado
        IF EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID AND DiscontinuedDate IS NOT NULL)
        BEGIN
            SET @status = 409;
            SET @message = N'Conflicto: El producto ya se encuentra descontinuado previamente.';
            RETURN;
        END

        -- Validacion de historial
        IF EXISTS (SELECT 1 FROM Sales.SalesOrderDetail WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Purchasing.PurchaseOrderDetail WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.ProductInventory WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.BillOfMaterials WHERE ProductAssemblyID = @ProductID OR ComponentID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.WorkOrder WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.TransactionHistory WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.ProductCostHistory WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.ProductListPriceHistory WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Production.ProductReview WHERE ProductID = @ProductID)
            OR EXISTS (SELECT 1 FROM Purchasing.ProductVendor WHERE ProductID = @ProductID)
        BEGIN
            BEGIN TRANSACTION;

            UPDATE Production.Product
            SET 
                DiscontinuedDate = GETDATE(),
                SellEndDate      = ISNULL(SellEndDate, GETDATE()),
                ModifiedDate     = GETDATE()
            WHERE ProductID = @ProductID;

            SET @status = 200;
            SET @message = N'Producto con historial dado de baja.';

            COMMIT TRANSACTION;
        END
        ELSE
        BEGIN
            BEGIN TRANSACTION;

            DELETE FROM Production.Product
            WHERE ProductID = @ProductID;

            SET @status = 200;
            SET @message = N'Producto sin historial eliminado exitosamente.';

            COMMIT TRANSACTION;
        END

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @status = 500;
        SET @message = N'Error: ' + ERROR_MESSAGE();
    END CATCH
END;
