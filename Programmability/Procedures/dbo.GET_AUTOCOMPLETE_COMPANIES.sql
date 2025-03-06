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
@ApplyHoldingCompanyFilter BIT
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

IF(@IsAdmin = 1)
BEGIN
	SELECT TOP 100
	e.EntityID as ID,
	e.Company as [Name],
	e.PriceListID,
	e.accountnum,
	e.TaxTypeID,
	act.TaxTypeName
	FROM Entity e
	left join AccTaxType act on e.TaxTypeID=act.TaxTypeID
	WHERE e.Company is not null
	AND e.InActive = (CASE WHEN @DisplayInactive = 1 THEN e.InActive ELSE 0 END)
	AND (@IsSupplier = 1 OR (ISNULL(e.IsSupplier,0) = (CASE WHEN @NotDisplaySuppliers = 1 THEN 0 ELSE ISNULL(e.IsSupplier,0) END)))
	AND (ISNULL(@IsSupplier,0) = 0 OR (@IsSupplier = 1 AND ISNULL(e.IsSupplier,0) = 1))
	AND (((e.Company+' - ' +e.accountnum) LIKE '%'+@SearchTerm+'%' 
	OR e.Email LIKE '%'+@SearchTerm+'%' 
	OR e.Switchboard LIKE '%'+@SearchTerm+'%'
	OR e.comptel LIKE '%'+@SearchTerm+'%'
	OR e.accountnum LIKE '%'+@SearchTerm+'%')
	OR (e.EntityID IN (select EntityID from @EntityIDs))
	OR @SearchTerm is null)
	AND (@countdiv = 0 Or (e.EntityID IN (select EntityID from EntityDivision Where DivisionID in (select ID from @DivisionIDs))))
	AND ((ISNULL(@FilterClientsForSR,0) = 1 AND e.SalesConsID = @StaffID) OR (ISNULL(@FilterClientsForSR,0) = 0))
	ORDER BY e.Company
END
ELSE
BEGIN
	Declare @IsClientUser bit=(select top 1 isnull(IsClientUser,'false') from Users where UserID=@UserID)
	Declare @DefaultClient int=(select top 1 Default_Customer from Users where UserID=@UserID)
	DECLARE @tblEntityIDs TABLE  
	(  
	 EntityID int  
	)
	IF @IsClientUser='true'
	BEGIN
		Insert into @tblEntityIDs Values(@DefaultClient)
		Insert into @tblEntityIDs
		select ClientID from UserClientMapping where UserID=@UserID
	END

	SELECT distinct TOP 100
	e.EntityID as ID,
	e.Company as [Name],
	e.PriceListID,
	e.accountnum,
	e.TaxTypeID,
	act.TaxTypeName
	FROM Entity e
	JOIN EntityDivision ed on e.EntityID = ed.EntityID
	JOIN UserDivisions ud on ed.DivisionID = ud.DivisionID
	left join @tblEntityIDs UCM on e.EntityID=UCM.EntityID
	left join AccTaxType act on e.TaxTypeID=act.TaxTypeID
	WHERE e.Company is not null
	AND e.InActive = (CASE WHEN @DisplayInactive = 1 THEN e.InActive ELSE 0 END)
	AND (@IsSupplier = 1 OR (ISNULL(e.IsSupplier,0) = (CASE WHEN @NotDisplaySuppliers = 1 THEN 0 ELSE ISNULL(e.IsSupplier,0) END)))
	AND (ISNULL(@IsSupplier,0) = 0 OR (@IsSupplier = 1 AND ISNULL(e.IsSupplier,0) = 1))
	AND ud.UserID = @UserID
	AND (((e.Company+' - ' +e.accountnum) LIKE '%'+@SearchTerm+'%' 
	OR e.Email LIKE '%'+@SearchTerm+'%' 
	OR e.Switchboard LIKE '%'+@SearchTerm+'%'
	OR e.comptel LIKE '%'+@SearchTerm+'%'
	OR e.accountnum LIKE '%'+@SearchTerm+'%')
	OR (e.EntityID IN (select EntityID from @EntityIDs))
	OR @SearchTerm is null)
	AND  (@countdiv = 0 Or (e.EntityID  IN (select EntityID from EntityDivision Where DivisionID = (select ID from @DivisionIDs))))
	AND ((ISNULL(@FilterClientsForSR,0) = 1 AND e.SalesConsID = @StaffID) OR (ISNULL(@FilterClientsForSR,0) = 0))
	AND (@IsClientUser!=1 OR (UCM.EntityID is not null))
	ORDER BY e.Company
END
END
GO