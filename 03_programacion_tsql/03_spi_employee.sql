-- SP INSERT: Employee
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE PROCEDURE HumanResources.spi_employee
@BusinessEntityID INT,
@NationalIDNumber NVARCHAR(15),
@LoginID NVARCHAR(256),
@OrganizationNode HIERARCHYID = NULL,
@JobTitle NVARCHAR(50),
@BirthDate DATE,
@MaritalStatus NCHAR(1),
@Gender NCHAR(1),
@HireDate DATE,
@SalariedFlag BIT = 1,
@VacationHours SMALLINT = 0,
@SickLeaveHours SMALLINT = 0,
@CurrentFlag BIT = 1,
@status INT OUTPUT,
@message NVARCHAR(MAX) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Validar existencia en Person
        IF NOT EXISTS (SELECT 1 FROM Person.Person WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @status = 404;
            SET @message = N'Error: El BusinessEntityID no esta registrado en Person.Person.';
            RETURN;
        END

        -- Validar de duplicados
        IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @status = 409;
            SET @message = N'Error: Esta persona ya esta registrada como empleado.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE NationalIDNumber = @NationalIDNumber)
        BEGIN
            SET @status = 409;
            SET @message = N'Error: El NationalIDNumber ya pertenece a otro empleado.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE LoginID = @LoginID)
        BEGIN
            SET @status = 409;
            SET @message = N'Error: El LoginID ya esta en uso.';
            RETURN;
        END

        -- Validar campos obligatorios
        IF @NationalIDNumber IS NULL OR LTRIM(RTRIM(@NationalIDNumber)) = ''
           OR @LoginID IS NULL OR LTRIM(RTRIM(@LoginID)) = ''
           OR @JobTitle IS NULL OR LTRIM(RTRIM(@JobTitle)) = ''
        BEGIN
            SET @status = 404;
            SET @message = N'Error: NationalIDNumber, LoginID y JobTitle son obligatorios.';
            RETURN;
        END

        IF UPPER(@MaritalStatus) NOT IN ('S', 'M')
        BEGIN
            SET @status = 400;
            SET @message = N'Error: MaritalStatus debe ser "S" (Soltero) o "M" (Casado).';
            RETURN;
        END

        IF UPPER(@Gender) NOT IN ('M', 'F')
        BEGIN
            SET @status = 400;
            SET @message = N'Error: Gender debe ser "M" (Masculino) o "F" (Femenino).';
            RETURN;
        END

        -- Validar mayor de edad
        IF @BirthDate < '1930-01-01' OR @BirthDate > DATEADD(YEAR, -18, GETDATE())
        BEGIN
            SET @status = 400;
            SET @message = N'Error: Fecha de nacimiento invalida (debe ser mayor de 18 años y posterior a 1930).';
            RETURN;
        END

        -- Fecha de contratacion valida
        IF @HireDate < '1996-07-01' OR @HireDate > DATEADD(DAY, 1, GETDATE()) OR @HireDate <= @BirthDate
        BEGIN
            SET @status = 400;
            SET @message = N'Error: Fecha de contratacion invalida.';
            RETURN;
        END

        -- Validar horas de vacaciones y enfermedad
        IF @VacationHours < 24 OR @VacationHours > 240
        BEGIN
            SET @status = 400;
            SET @message = N'Error: VacationHours debe estar entre 24 y 240.';
            RETURN;
        END

        IF @SickLeaveHours < 0 OR @SickLeaveHours > 120
        BEGIN
            SET @status = 400;
            SET @message = N'Error: SickLeaveHours debe estar entre 0 y 120.';
            RETURN;
        END

        -- Insertar nuevo empleado
        BEGIN TRANSACTION;

        INSERT INTO HumanResources.Employee (
            BusinessEntityID,
            NationalIDNumber,
            LoginID,
            OrganizationNode,
            JobTitle,
            BirthDate,
            MaritalStatus,
            Gender,
            HireDate,
            SalariedFlag,
            VacationHours,
            SickLeaveHours,
            CurrentFlag,
            rowguid,
            ModifiedDate
        ) VALUES (
            @BusinessEntityID,
            @NationalIDNumber,
            @LoginID,
            @OrganizationNode,
            @JobTitle,
            @BirthDate,
            UPPER(@MaritalStatus),
            UPPER(@Gender),
            @HireDate,
            @SalariedFlag,
            @VacationHours,
            @SickLeaveHours,
            @CurrentFlag,
            -- Funciones nativas de SQL
            NEWID(), 
            GETDATE()
        );

        COMMIT TRANSACTION;

        -- Respuesta exitosa
        SET @status = 200;
        SET @message = N'Empleado registrado exitosamente.';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @status = 500;
        SET @message = N'Error: ' + ERROR_MESSAGE();
        RETURN;
    END CATCH;

END;
