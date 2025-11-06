SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GET_AUTOCOMPLETE_COMPANIES]
@IsAdmin BIT,
@DisplayInactive BIT,
@NotDisplaySuppliers BIT,
@IsSupplier BIT,
@UserID INT,
@SearchTerm VARCHAR(500),
@DivisionIDs IntArray readonly,
@FilterClientsForSR BIT,
@ApplyHoldingCompanyFilter BIT,
@Length INT=100
AS

/***************************************************************************
Created by        :     
Created date      :     
Last modified by  :     Mubin Saiyed
Last modified     :     2021/02/22
Comments		  :     Added taxtype name
***************************************************************************/

Begin
DECLARE @countdiv int = (select count(ID) from @DivisionIDs);

DECLARE @StaffID int
DECLARE @FilterClientSettingVal varchar(50)
set @StaffID = (select StaffID from Users where UserID = @UserID)

Declare @EntityIDs Table
(
  EntityID int
)

IF(@ApplyHoldingCompanyFilter = 1)
BEGIN
	insert into @EntityIDs 
	select e.EntityID from Entity e join Entity hc on e.AlternateCompanyID = hc.EntityID
	where hc.Company LIKE '%'+@SearchTerm+'%' 
	OR hc.Email LIKE '%'+@SearchTerm+'%' 
	OR hc.Switchboard LIKE '%'+@SearchTerm+'%'
	OR hc.comptel LIKE '%'+@SearchTerm+'%'
	OR hc.accountnum LIKE '%'+@SearchTerm+'%'
END

DECLARE @IsClientUser BIT = (SELECT TOP 1 ISNULL(IsClientUser, 0) FROM Users WHERE UserID=@UserID);
DECLARE @DefaultClient INT = (SELECT TOP 1 Default_Customer FROM Users WHERE UserID=@UserID);

DECLARE @tblEntityIDs TABLE (EntityID INT);
IF @IsClientUser = 1
BEGIN
	IF @DefaultClient IS NOT NULL
	BEGIN
		INSERT INTO @tblEntityIDs VALUES(@DefaultClient);
	END
    INSERT INTO @tblEntityIDs
    SELECT ClientID FROM UserClientMapping WHERE UserID = @UserID;
END;

;WITH CompanyBase AS
(
    SELECT 
        DISTINCT
        e.EntityID AS ID,
        e.Company AS [Name],
        e.PriceListID,
        e.accountnum,
        e.TaxTypeID,
        act.TaxTypeName
    FROM Entity e
    LEFT JOIN AccTaxType act ON e.TaxTypeID = act.TaxTypeID
    LEFT JOIN EntityDivision ed ON e.EntityID = ed.EntityID
    LEFT JOIN UserDivisions ud ON ed.DivisionID = ud.DivisionID
    LEFT JOIN @tblEntityIDs UCM ON e.EntityID = UCM.EntityID
    WHERE e.Company IS NOT NULL
      AND (
            @IsAdmin = 1 
            OR (ud.UserID = @UserID)
          )
      AND e.InActive = (CASE WHEN @DisplayInactive = 1 THEN e.InActive ELSE 0 END)
      AND (@IsSupplier = 1 OR (ISNULL(e.IsSupplier,0) = (CASE WHEN @NotDisplaySuppliers = 1 THEN 0 ELSE ISNULL(e.IsSupplier,0) END)))
      AND (ISNULL(@IsSupplier,0) = 0 OR (@IsSupplier = 1 AND ISNULL(e.IsSupplier,0) = 1))
      AND (
            ((e.Company + ' - ' + e.accountnum) LIKE '%' + @SearchTerm + '%'
            OR e.Email LIKE '%' + @SearchTerm + '%'
            OR e.Switchboard LIKE '%' + @SearchTerm + '%'
            OR e.comptel LIKE '%' + @SearchTerm + '%'
            OR e.accountnum LIKE '%' + @SearchTerm + '%')
            OR (e.EntityID IN (SELECT EntityID FROM @EntityIDs))
            OR @SearchTerm IS NULL
          )
      AND (
            @countdiv = 0 
            OR e.EntityID IN (SELECT EntityID FROM EntityDivision WHERE DivisionID IN (SELECT ID FROM @DivisionIDs))
          )
      AND (
            (ISNULL(@FilterClientsForSR,0) = 1 AND e.SalesConsID = @StaffID) 
            OR ISNULL(@FilterClientsForSR,0) = 0
          )
      AND (
            @IsAdmin = 1 
            OR @IsClientUser != 1 
            OR (UCM.EntityID IS NOT NULL)
          )
),
CompanyList AS
(
    SELECT *,
           ROW_NUMBER() OVER (ORDER BY [Name]) AS RowNum
    FROM CompanyBase
)
SELECT 
       ID, [Name], PriceListID, accountnum, TaxTypeID, TaxTypeName
FROM CompanyList
WHERE (@Length = -1 OR RowNum <= @Length)
ORDER BY [Name];
END
GO