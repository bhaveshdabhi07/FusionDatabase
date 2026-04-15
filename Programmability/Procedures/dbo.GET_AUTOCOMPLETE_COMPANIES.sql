USE [Fusion_BritelinkMCT_UAT]
GO
/****** Object:  StoredProcedure [dbo].[GET_AUTOCOMPLETE_COMPANIES]    Script Date: 4/15/2026 8:07:12 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create or ALTER  PROCEDURE [dbo].[GET_AUTOCOMPLETE_COMPANIES1]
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
Last modified by  :     Jarod Hardouin
Last modified     :     2026/04/15
Comments		  :     Improved performance
***************************************************************************/

Begin

--
--declare @IsAdmin BIT = 1
--declare @DisplayInactive BIT = 0
--declare @NotDisplaySuppliers BIT = 0
--declare @IsSupplier BIT = 0
--declare @UserID INT = 117
--declare @SearchTerm VARCHAR(500) = ' '
--declare @FilterClientsForSR BIT = 0
--declare @ApplyHoldingCompanyFilter BIT = 0
--declare @Length INT=100
--DECLARE @DivisionIDs TABLE (ID INT);



DECLARE @countdiv int = (select count(ID) from @DivisionIDs);

DECLARE @StaffID int
DECLARE @FilterClientSettingVal varchar(50)
set @StaffID = (select StaffID from Users where UserID = @UserID)

Declare @EntityIDs Table
(
  EntityID int
)

Declare @DivisionFilteredEntityIdsTable Table
(
	EntityId int
)

if(@IsAdmin <> 1)
BEGIN
	Insert into @DivisionFilteredEntityIdsTable
	Select 
		ed.EntityID
	from 
		UserDivisions  ud
		left join EntityDivision ed
			on ud.DivisionID = ed.DivisionID
	where 
		UserID = @UserID
		and ed.EntityDivisionID is not null
	group by
		ed.EntityID
END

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

SELECT top (@Length)
	e.EntityID as ID, 
	e.Company AS [Name], 
	e.PriceListID, 
	e.accountnum, 
	e.TaxTypeID, 
	act.TaxTypeName

    FROM Entity e
    LEFT JOIN AccTaxType act ON e.TaxTypeID = act.TaxTypeID
	LEFT JOIN @DivisionFilteredEntityIdsTable entDivTable on e.EntityID = entDivTable.EntityId
    LEFT JOIN @tblEntityIDs UCM ON e.EntityID = UCM.EntityID
    WHERE e.Company IS NOT NULL
      AND (
            @IsAdmin = 1 
            OR (entDivTable.EntityId is not null)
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
	ORDER BY 
		e.Company
END