-- FASE 3/4: Vistas consolidadas de Empleados, Personas y Clientes.
-- TODO: implementar vistas conforme al esquema restaurado.

-- 1. Información básica de empleados junto con su departamento y turno
CREATE OR ALTER VIEW dbo.vw_EmpleadosDepartamento
AS
SELECT
    e.BusinessEntityID,
    p.FirstName,
    p.MiddleName,
    p.LastName,
    e.JobTitle,
    e.HireDate,
    dbo.fn_CalcularEdad(e.BirthDate) AS Edad,
    d.DepartmentID,
    d.Name AS Departamento,
    d.GroupName AS GrupoDepartamento,
    s.ShiftID,
    s.Name AS Turno
FROM HumanResources.Employee AS e
INNER JOIN Person.Person AS p
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources.EmployeeDepartmentHistory AS edh
    ON e.BusinessEntityID = edh.BusinessEntityID
    AND edh.EndDate IS NULL
INNER JOIN HumanResources.Department AS d
    ON edh.DepartmentID = d.DepartmentID
INNER JOIN HumanResources.Shift AS s
    ON edh.ShiftID = s.ShiftID;
GO

-- 2. Personas con correo, teléfono, tipo de teléfono y tarjeta de crédito
CREATE OR ALTER VIEW dbo.vw_DirectorioPersonasFinanzas
AS
SELECT
    p.BusinessEntityID,
    p.PersonType,
    p.FirstName,
    p.MiddleName,
    p.LastName,
    ea.EmailAddress,
    pp.PhoneNumber,
    pnt.Name AS TipoTelefono,
    cc.CreditCardID,
    cc.CardType,
    cc.CardNumber,
    cc.ExpMonth,
    cc.ExpYear
FROM Person.Person AS p
LEFT JOIN Person.EmailAddress AS ea
    ON p.BusinessEntityID = ea.BusinessEntityID
LEFT JOIN Person.PersonPhone AS pp
    ON p.BusinessEntityID = pp.BusinessEntityID
LEFT JOIN Person.PhoneNumberType AS pnt
    ON pp.PhoneNumberTypeID = pnt.PhoneNumberTypeID
LEFT JOIN Sales.PersonCreditCard AS pcc
    ON p.BusinessEntityID = pcc.BusinessEntityID
LEFT JOIN Sales.CreditCard AS cc
    ON pcc.CreditCardID = cc.CreditCardID;
GO

-- 3. Clientes vinculados con sus territorios y regiones asignadas
CREATE OR ALTER VIEW dbo.vw_ClientesTerritorios
AS
SELECT
    c.CustomerID,
    c.AccountNumber,
    p.FirstName,
    p.LastName,
    st.Name AS NombreTienda,
    t.TerritoryID,
    t.Name AS Territorio,
    t.CountryRegionCode AS CodigoRegion,
    t.[Group] AS RegionGrupo
FROM Sales.Customer AS c
LEFT JOIN Person.Person AS p
    ON c.PersonID = p.BusinessEntityID
LEFT JOIN Sales.Store AS st
    ON c.StoreID = st.BusinessEntityID
LEFT JOIN Sales.SalesTerritory AS t
    ON c.TerritoryID = t.TerritoryID;
GO