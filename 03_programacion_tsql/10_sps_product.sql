-- SP SELECT: Product
-- TODO: implementar consultas y manejo de parámetros.
CREATE OR ALTER PROCEDURE Production.sps_product
    @ProductID INT,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN

    SET NOCOUNT ON;

    BEGIN TRY

        SELECT 
        ProductID,
        Name,
        ProductNumber,
        MakeFlag,
        FinishedGoodsFlag,
        ISNULL(Color, N'Sin Color') AS Color,
        SafetyStockLevel,
        ReorderPoint,
        StandardCost,
        ListPrice,
        dbo.fn_CalcularPrecioConIVA(ListPrice) AS PrecioConIVA,
        ISNULL(CAST(Size AS NVARCHAR(20)), N'No especificado') AS Size,
        ISNULL(CAST(SizeUnitMeasureCode AS NVARCHAR(20)), N'No especificado') AS SizeUnitMeasureCode,
        ISNULL(CAST(WeightUnitMeasureCode AS NVARCHAR(20)), N'No especificado') AS WeightUnitMeasureCode,
        ISNULL(CAST(Weight AS NVARCHAR(20)), N'Sin peso registrado') AS Weight,
        DaysToManufacture,
        ISNULL(CAST(ProductLine AS NVARCHAR(20)), N'No Disponible') AS ProductLine,
        ISNULL(CAST(Class AS NVARCHAR(20)), N'Sin Clase') AS Class,
        ISNULL(CAST(Style AS NVARCHAR(20)), N'Sin Estilo') AS Style,
        ISNULL(CAST(ProductSubcategoryID AS NVARCHAR(20)), N'Sin subcategoría') AS ProductSubcategoryID,
        ISNULL(CAST(ProductModelID AS NVARCHAR(20)), N'Sin modelo') AS ProductModelID,
        SellStartDate,
        ISNULL(CONVERT(NVARCHAR(30), SellEndDate, 23), N'Vigente (Sin fecha de fin)') AS SellEndDate,
        ISNULL(CONVERT(NVARCHAR(30), DiscontinuedDate, 23), N'Activo') AS DiscontinuedDate,
        rowguid,
        ModifiedDate
        FROM Production.Product
        WHERE ProductID = ISNULL(@ProductID, ProductID);

        IF @@ROWCOUNT = 0
        BEGIN
            SET @status = 404;
            SET @message = CASE 
                WHEN @ProductID IS NOT NULL 
                    THEN CONCAT(N'Error: No se encontró ningún producto con el ID ', @ProductID, N'.')
                ELSE N'Error: No hay productos registrados en la tabla.'
            END;
            RETURN;
        END
        ELSE
        BEGIN
            SET @status = 200;
            SET @message = N'Reporte generado correctamente.';
        END

    END TRY
    BEGIN CATCH
        SET @status = 500;
        SET @message = N'Error: ' + ERROR_MESSAGE();
    END CATCH

END;
