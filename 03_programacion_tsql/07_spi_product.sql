-- SP INSERT: Product
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE PROCEDURE Production.spi_product
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @MakeFlag BIT,
    @FinishedGoodsFlag BIT,
    @Color NVARCHAR(15),
    @SafetyStockLevel SMALLINT,
    @ReorderPoint SMALLINT,
    @StandardCost MONEY,
    @ListPrice MONEY,
    @Size NVARCHAR(5),
    @SizeUnitMeasureCode NCHAR(3),
    @WeightUnitMeasureCode NCHAR(3),
    @Weight DECIMAL(8, 2),
    @DaysToManufacture INT,
    @ProductLine NCHAR(2),
    @Class NCHAR(2),
    @Style NCHAR(2),
    @ProductSubcategoryID INT,
    @ProductModelID INT,
    @SellStartDate DATETIME,
    @SellEndDate DATETIME = NULL,
    @DiscontinuedDate DATETIME = NULL,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validar campos
    IF @Name IS NULL OR LTRIM(RTRIM(@Name)) = ''
        OR @ProductNumber IS NULL OR LTRIM(RTRIM(@ProductNumber)) = ''
        OR @SafetyStockLevel IS NULL OR @ReorderPoint IS NULL
        OR @StandardCost IS NULL OR @ListPrice IS NULL
        OR @DaysToManufacture IS NULL OR @SellStartDate IS NULL
    BEGIN
        SET @status = 400;
        SET @message = N'Error: Faltan campos obligatorios (Name, ProductNumber, Stock, Costos, DaysToManufacture o SellStartDate).';
        RETURN;
    END

    -- Validar duplicados
    IF EXISTS (SELECT 1 FROM Production.Product WHERE Name = @Name)
    BEGIN
        SET @status = 409;
        SET @message = N'Error: Ya existe un producto con ese Nombre.';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Production.Product WHERE ProductNumber = @ProductNumber)
    BEGIN
        SET @status = 409;
        SET @message = N'Error: El ProductNumber ya pertenece a otro producto.';
        RETURN;
    END

    -- Validar llaves foráneas
    IF @ProductSubcategoryID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.ProductSubcategory WHERE ProductSubcategoryID = @ProductSubcategoryID)
    BEGIN
        SET @status = 404;
        SET @message = N'Error: El ProductSubcategoryID especificado no existe.';
        RETURN;
    END

    IF @ProductModelID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.ProductModel WHERE ProductModelID = @ProductModelID)
    BEGIN
        SET @status = 404;
        SET @message = N'Error: El ProductModelID especificado no existe.';
        RETURN;
    END

    IF @SizeUnitMeasureCode IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.UnitMeasure WHERE UnitMeasureCode = @SizeUnitMeasureCode)
    BEGIN
        SET @status = 404;
        SET @message = N'Error: SizeUnitMeasureCode no existe en UnitMeasure.';
        RETURN;
    END

    IF @WeightUnitMeasureCode IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.UnitMeasure WHERE UnitMeasureCode = @WeightUnitMeasureCode)
    BEGIN
        SET @status = 404;
        SET @message = N'Error: WeightUnitMeasureCode no existe en UnitMeasure.';
        RETURN;
    END

    -- Reglas de negocio
    IF @SafetyStockLevel <= 0 OR @ReorderPoint <= 0
    BEGIN
        SET @status = 400;
        SET @message = N'Error: SafetyStockLevel y ReorderPoint deben ser mayores a 0.';
        RETURN;
    END

    IF @StandardCost < 0 OR @ListPrice < 0
    BEGIN
        SET @status = 400;
        SET @message = N'Error: StandardCost y ListPrice no pueden ser negativos.';
        RETURN;
    END

    IF @Weight IS NOT NULL AND @Weight <= 0
    BEGIN
        SET @status = 400;
        SET @message = N'Error: Weight debe ser mayor a 0.';
        RETURN;
    END

    IF @DaysToManufacture < 0
    BEGIN
        SET @status = 400;
        SET @message = N'Error: DaysToManufacture debe ser mayor o igual a 0.';
        RETURN;
    END

    IF @ProductLine IS NOT NULL AND UPPER(@ProductLine) NOT IN ('R', 'M', 'T', 'S')
    BEGIN
        SET @status = 400;
        SET @message = N'Error: ProductLine debe ser R (Road), M (Mountain), T (Touring) o S (Standard).';
        RETURN;
    END

    IF @Class IS NOT NULL AND UPPER(@Class) NOT IN ('H', 'M', 'L')
    BEGIN
        SET @status = 400;
        SET @message = N'Error: Class debe ser H (High), M (Medium) o L (Low).';
        RETURN;
    END

    IF @Style IS NOT NULL AND UPPER(@Style) NOT IN ('W', 'M', 'U')
    BEGIN
        SET @status = 400;
        SET @message = N'Error: Style debe ser W (Womens), M (Mens) o U (Universal).';
        RETURN;
    END

    IF @SellEndDate IS NOT NULL AND @SellEndDate < @SellStartDate
    BEGIN
        SET @status = 400;
        SET @message = N'Error: SellEndDate no puede ser anterior a SellStartDate.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO Production.Product (
            Name,
            ProductNumber,
            MakeFlag,
            FinishedGoodsFlag,
            Color,
            SafetyStockLevel,
            ReorderPoint,
            StandardCost,
            ListPrice,
            Size,
            SizeUnitMeasureCode,
            WeightUnitMeasureCode,
            Weight,
            DaysToManufacture,
            ProductLine,
            Class,
            Style,
            ProductSubcategoryID,
            ProductModelID,
            SellStartDate,
            SellEndDate,
            DiscontinuedDate,
            rowguid, 
            ModifiedDate
        )
        VALUES (
            @Name,
            @ProductNumber,
            @MakeFlag,
            @FinishedGoodsFlag,
            @Color,
            @SafetyStockLevel,
            @ReorderPoint,
            @StandardCost,
            @ListPrice,
            @Size,
            UPPER(@SizeUnitMeasureCode),
            UPPER(@WeightUnitMeasureCode),
            @Weight,
            @DaysToManufacture,
            UPPER(@ProductLine),
            UPPER(@Class),
            UPPER(@Style),
            @ProductSubcategoryID,
            @ProductModelID,
            @SellStartDate,
            @SellEndDate,
            @DiscontinuedDate,
            NEWID(),
            GETDATE()
        );

        COMMIT TRANSACTION;

        SET @status = 200;
        SET @message = N'Producto guardado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @status = 500;
        SET @message = ERROR_MESSAGE();
    END CATCH
END;
