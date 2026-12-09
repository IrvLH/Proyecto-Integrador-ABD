-- SP UPDATE: Employee
-- TODO: implementar procedimiento almacenado y validaciones (200/400/500).
CREATE PROCEDURE HumanResources.spu_employee
    @BusinessEntityID INT,
    @NationalIDNumber NVARCHAR(15) = NULL,
    @LoginID NVARCHAR(256) = NULL,
    @OrganizationNode HIERARCHYID = NULL,
    @JobTitle NVARCHAR(50) = NULL,
    @BirthDate DATE = NULL,
    @MaritalStatus NCHAR(1) = NULL,
    @Gender NCHAR(1) = NULL,
    @HireDate DATE = NULL,
    @SalariedFlag BIT = NULL,
    @VacationHours SMALLINT = NULL,
    @SickLeaveHours SMALLINT = NULL,
    @CurrentFlag BIT = NULL,
    @status INT OUTPUT,
    @message NVARCHAR(MAX) OUTPUT
AS
BEGIN

    SET NOCOUNT ON;
    BEGIN TRY

        IF @BusinessEntityID IS NULL OR NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @status = 404;
            SET @message = N'Error: El empleado especificado no existe.';
            RETURN;
        END

        -- validación de fechas, vuelve a validar las nuevas fechas de nacimiento y contratación
        DECLARE @CurrentBirthDate DATE, @CurrentHireDate DATE;
            SELECT @CurrentBirthDate = BirthDate, @CurrentHireDate = HireDate
            FROM HumanResources.Employee
            WHERE BusinessEntityID = @BusinessEntityID;

        IF @BirthDate IS NOT NULL
        BEGIN
            IF @BirthDate < '1930-01-01' OR @BirthDate > DATEADD(YEAR, -18, GETDATE())
            BEGIN
                SET @status = 400;
                SET @message = N'Error: Fecha de nacimiento inválida (debe ser mayor de 18 años y posterior a 1930).';
                RETURN;
            END
            IF @BirthDate >= ISNULL(@HireDate, @CurrentHireDate)
            BEGIN
                SET @status = 400;
                SET @message = N'Error: La fecha de nacimiento no puede ser posterior o igual a la fecha de contratación.';
                RETURN;
            END
        END

        IF @HireDate IS NOT NULL
        BEGIN
            IF @HireDate < '1996-07-01' OR @HireDate > DATEADD(DAY, 1, GETDATE())
            BEGIN
                SET @status = 400;
                SET @message = N'Error: Fecha de contratación fuera de rango permitido.';
                RETURN;
            END
            IF @HireDate <= ISNULL(@BirthDate, @CurrentBirthDate)
            BEGIN
                SET @status = 400;
                SET @message = N'Error: La fecha de contratación debe ser posterior a la fecha de nacimiento.';
                RETURN;
            END
        END

        -- Validación de campos obliagatorios en caso de estar
        IF @NationalIDNumber IS NOT NULL
        BEGIN
            IF LTRIM(RTRIM(@NationalIDNumber)) = ''
            BEGIN
                SET @status = 400;
                SET @message = N'Error: NationalIDNumber no puede estar vacío.';
                RETURN;
            END
            IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE NationalIDNumber = @NationalIDNumber AND BusinessEntityID <> @BusinessEntityID)
            BEGIN
                SET @status = 409;
                SET @message = N'Error: El NationalIDNumber ya pertenece a otro empleado.';
                RETURN;
            END
        END

        IF @LoginID IS NOT NULL
        BEGIN
            IF LTRIM(RTRIM(@LoginID)) = ''
            BEGIN
                SET @status = 400;
                SET @message = N'Error: LoginID no puede estar vacío.';
                RETURN;
            END
            IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE LoginID = @LoginID AND BusinessEntityID <> @BusinessEntityID)
            BEGIN
                SET @status = 409;
                SET @message = N'Error: El LoginID ya está en uso por otro empleado.';
                RETURN;
            END
        END

        IF @JobTitle IS NOT NULL AND LTRIM(RTRIM(@JobTitle)) = ''
        BEGIN
            SET @status = 400;
            SET @message = N'Error: JobTitle no puede estar vacío.';
            RETURN;
        END

        IF @MaritalStatus IS NOT NULL AND UPPER(@MaritalStatus) NOT IN ('S', 'M')
        BEGIN
            SET @status = 400;
            SET @message = N'Error: MaritalStatus debe ser "S" (Soltero) o "M" (Casado).';
            RETURN;
        END

        IF @Gender IS NOT NULL AND UPPER(@Gender) NOT IN ('M', 'F')
        BEGIN
            SET @status = 400;
            SET @message = N'Error: Gender debe ser "M" o "F".';
            RETURN;
        END

        IF @VacationHours IS NOT NULL AND (@VacationHours < 24 OR @VacationHours > 240)
        BEGIN
            SET @status = 400;
            SET @message = N'Error: VacationHours debe estar entre 24 y 240.';
            RETURN;
        END

        IF @SickLeaveHours IS NOT NULL AND (@SickLeaveHours < 0 OR @SickLeaveHours > 120)
        BEGIN
            SET @status = 400;
            SET @message = N'Error: SickLeaveHours debe estar entre 0 y 120.';
            RETURN;
        END

        BEGIN TRANSACTION;

        UPDATE HumanResources.Employee
        SET 
            NationalIDNumber = ISNULL(@NationalIDNumber, NationalIDNumber),
            LoginID          = ISNULL(@LoginID, LoginID),
            OrganizationNode = ISNULL(@OrganizationNode, OrganizationNode),
            JobTitle         = ISNULL(@JobTitle, JobTitle),
            BirthDate        = ISNULL(@BirthDate, BirthDate),
            MaritalStatus    = ISNULL(UPPER(@MaritalStatus), MaritalStatus),
            Gender           = ISNULL(UPPER(@Gender), Gender),
            HireDate         = ISNULL(@HireDate, HireDate),
            SalariedFlag     = ISNULL(@SalariedFlag, SalariedFlag),
            VacationHours    = ISNULL(@VacationHours, VacationHours),
            SickLeaveHours   = ISNULL(@SickLeaveHours, SickLeaveHours),
            CurrentFlag      = ISNULL(@CurrentFlag, CurrentFlag),
            ModifiedDate     = GETDATE()
        WHERE BusinessEntityID = @BusinessEntityID;

        COMMIT TRANSACTION;

        SET @status = 200;
        SET @message = N'Empleado actualizado exitosamente.';

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @status = 500;
        SET @message = N'Error: ' + ERROR_MESSAGE();
    END CATCH

END;
