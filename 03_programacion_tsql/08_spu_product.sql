-- SP UPDATE: Product
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE OR ALTER PROCEDURE Production.spu_product
    @ProductID INT,
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @MakeFlag BIT,
    @FinishedGoodsFlag BIT,
    @Color NVARCHAR(15) = NULL,
    @SafetyStockLevel SMALLINT,
    @ReorderPoint SMALLINT,
    @StandardCost MONEY,
    @ListPrice MONEY,
    @Size NVARCHAR(5) = NULL,
    @SizeUnitMeasureCode NCHAR(3) = NULL,
    @WeightUnitMeasureCode NCHAR(3) = NULL,
    @Weight DECIMAL(8, 2) = NULL,
    @DaysToManufacture INT,
    @ProductLine NCHAR(2) = NULL,
    @Class NCHAR(2) = NULL,
    @Style NCHAR(2) = NULL,
    @ProductSubcategoryID INT = NULL,
    @ProductModelID INT = NULL,
    @SellStartDate DATETIME,
    @SellEndDate DATETIME = NULL,
    @DiscontinuedDate DATETIME = NULL,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @ProductID IS NULL OR NOT EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID)
        BEGIN
            SET @status = 404;
            SET @message = N'Error: El producto especificado no existe.';
            RETURN;
        END

        -- Validación cruzada de fechas
        DECLARE @CurrentSellStart DATETIME, @CurrentSellEnd DATETIME;
        SELECT @CurrentSellStart = SellStartDate, @CurrentSellEnd = SellEndDate
        FROM Production.Product WHERE ProductID = @ProductID;

        IF ISNULL(@SellEndDate, @CurrentSellEnd) IS NOT NULL 
            AND ISNULL(@SellEndDate, @CurrentSellEnd) < ISNULL(@SellStartDate, @CurrentSellStart)
        BEGIN
            SET @status = 400; SET @message = N'Error: SellEndDate no puede ser anterior a SellStartDate.'; RETURN;
        END

        -- Validacion de datos
        IF @Name IS NOT NULL
        BEGIN
            IF LTRIM(RTRIM(@Name)) = ''
            BEGIN
                SET @status = 400; SET @message = N'Error: Name no puede estar vacío.'; RETURN;
            END
            IF EXISTS (SELECT 1 FROM Production.Product WHERE Name = @Name AND ProductID <> @ProductID)
            BEGIN
                SET @status = 409; SET @message = N'Error: Ya existe otro producto con ese Name.'; RETURN;
            END
        END

        IF @ProductNumber IS NOT NULL
        BEGIN
            IF LTRIM(RTRIM(@ProductNumber)) = ''
            BEGIN
                SET @status = 400; SET @message = N'Error: ProductNumber no puede estar vacío.'; RETURN;
            END
            IF EXISTS (SELECT 1 FROM Production.Product WHERE ProductNumber = @ProductNumber AND ProductID <> @ProductID)
            BEGIN
                SET @status = 409; SET @message = N'Error: El ProductNumber ya pertenece a otro producto.'; RETURN;
            END
        END

        IF @ProductSubcategoryID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.ProductSubcategory WHERE ProductSubcategoryID = @ProductSubcategoryID)
        BEGIN
            SET @status = 404; SET @message = N'Error: ProductSubcategoryID no existe.'; RETURN;
        END

        IF @ProductModelID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.ProductModel WHERE ProductModelID = @ProductModelID)
        BEGIN
            SET @status = 404; SET @message = N'Error: ProductModelID no existe.'; RETURN;
        END

        IF @SizeUnitMeasureCode IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.UnitMeasure WHERE UnitMeasureCode = @SizeUnitMeasureCode)
        BEGIN
            SET @status = 404; SET @message = N'Error: SizeUnitMeasureCode no existe.'; RETURN;
        END

        IF @WeightUnitMeasureCode IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.UnitMeasure WHERE UnitMeasureCode = @WeightUnitMeasureCode)
        BEGIN
            SET @status = 404; SET @message = N'Error: WeightUnitMeasureCode no existe.'; RETURN;
        END

        IF (@SafetyStockLevel IS NOT NULL AND @SafetyStockLevel <= 0) OR (@ReorderPoint IS NOT NULL AND @ReorderPoint <= 0)
        BEGIN
            SET @status = 400; SET @message = N'Error: SafetyStockLevel y ReorderPoint deben ser mayores a 0.'; RETURN;
        END

        IF (@StandardCost IS NOT NULL AND @StandardCost < 0) OR (@ListPrice IS NOT NULL AND @ListPrice < 0)
        BEGIN
            SET @status = 400; SET @message = N'Error: StandardCost y ListPrice no pueden ser negativos.'; RETURN;
        END

        IF @Weight IS NOT NULL AND @Weight <= 0
        BEGIN
            SET @status = 400; SET @message = N'Error: Weight debe ser mayor a 0.'; RETURN;
        END

        IF @DaysToManufacture IS NOT NULL AND @DaysToManufacture < 0
        BEGIN
            SET @status = 400; SET @message = N'Error: DaysToManufacture debe ser mayor o igual a 0.'; RETURN;
        END

        IF @ProductLine IS NOT NULL AND UPPER(@ProductLine) NOT IN ('R', 'M', 'T', 'S')
        BEGIN
            SET @status = 400; SET @message = N'Error: ProductLine debe ser R, M, T o S.'; RETURN;
        END

        IF @Class IS NOT NULL AND UPPER(@Class) NOT IN ('H', 'M', 'L')
        BEGIN
            SET @status = 400; SET @message = N'Error: Class debe ser H, M o L.'; RETURN;
        END

        IF @Style IS NOT NULL AND UPPER(@Style) NOT IN ('W', 'M', 'U')
        BEGIN
            SET @status = 400; SET @message = N'Error: Style debe ser W, M o U.'; RETURN;
        END

        BEGIN TRANSACTION;

        UPDATE Production.Product
        SET 
            Name                  = ISNULL(@Name, Name),
            ProductNumber         = ISNULL(@ProductNumber, ProductNumber),
            MakeFlag              = ISNULL(@MakeFlag, MakeFlag),
            FinishedGoodsFlag     = ISNULL(@FinishedGoodsFlag, FinishedGoodsFlag),
            Color                 = ISNULL(@Color, Color),
            SafetyStockLevel      = ISNULL(@SafetyStockLevel, SafetyStockLevel),
            ReorderPoint          = ISNULL(@ReorderPoint, ReorderPoint),
            StandardCost          = ISNULL(@StandardCost, StandardCost),
            ListPrice             = ISNULL(@ListPrice, ListPrice),
            Size                  = ISNULL(@Size, Size),
            SizeUnitMeasureCode   = ISNULL(UPPER(@SizeUnitMeasureCode), SizeUnitMeasureCode),
            WeightUnitMeasureCode = ISNULL(UPPER(@WeightUnitMeasureCode), WeightUnitMeasureCode),
            Weight                = ISNULL(@Weight, Weight),
            DaysToManufacture     = ISNULL(@DaysToManufacture, DaysToManufacture),
            ProductLine           = ISNULL(UPPER(@ProductLine), ProductLine),
            Class                 = ISNULL(UPPER(@Class), Class),
            Style                 = ISNULL(UPPER(@Style), Style),
            ProductSubcategoryID  = ISNULL(@ProductSubcategoryID, ProductSubcategoryID),
            ProductModelID        = ISNULL(@ProductModelID, ProductModelID),
            SellStartDate         = ISNULL(@SellStartDate, SellStartDate),
            SellEndDate           = ISNULL(@SellEndDate, SellEndDate),
            DiscontinuedDate      = ISNULL(@DiscontinuedDate, DiscontinuedDate),
            ModifiedDate          = GETDATE()
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SET @status = 200;
        SET @message = N'Producto actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @status =500;
        SET @message = N'Error: ' + ERROR_MESSAGE();
    END CATCH

END;
