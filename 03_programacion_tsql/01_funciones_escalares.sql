-- FASE 3/4: UDF escalares: Edad, IVA (16%) y Crédito aprobado.
-- TODO: implementar funciones y validar NULL, límites y tipos de datos.

-- 1. Calcula la edad exacta en años a partir de BirthDate
CREATE OR ALTER FUNCTION dbo.fn_CalcularEdad
(
    @BirthDate DATE
)
RETURNS INT
AS
BEGIN
    IF @BirthDate IS NULL
        RETURN NULL;

    DECLARE @Hoy DATE = CAST(GETDATE() AS DATE);
    DECLARE @Edad INT = DATEDIFF(YEAR, @BirthDate, @Hoy);

    IF DATEADD(YEAR, @Edad, @BirthDate) > @Hoy
        SET @Edad = @Edad - 1;

    RETURN @Edad;
END;
GO

-- 2. Aplica el 16% de IVA al precio de lista (ListPrice)
CREATE OR ALTER FUNCTION dbo.fn_CalcularPrecioConIVA
(
    @ListPrice MONEY
)
RETURNS MONEY
AS
BEGIN
    IF @ListPrice IS NULL
        RETURN NULL;

    RETURN CAST(@ListPrice * 1.16 AS MONEY);
END;
GO

-- 3. Retorna 'Aprobado' o 'No aprobado' si el límite de crédito >= $7,500
CREATE OR ALTER FUNCTION dbo.fn_EvaluarCredito
(
    @LimiteCredito MONEY
)
RETURNS VARCHAR(15)
AS
BEGIN
    IF ISNULL(@LimiteCredito, 0) >= 7500.00
        RETURN 'Aprobado';

    RETURN 'No aprobado';
END;
GO