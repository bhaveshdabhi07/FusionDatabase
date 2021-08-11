SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[GET_AUTOCOMPLETE_All_COMPANIES]
@IsAdmin BIT,
@UserID INT,
@SearchTerm VARCHAR(500),
@DivisionIDs IntArray readonly,
@NotDisplaySuppliers BIT
AS
/***************************************************************************
Created by        :     
Created date      :     
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/03/12
Comments		  :     Added condition for display or not display suppliers in list
***************************************************************************/
Begin
DECLARE @countdiv int = (select count(ID) from @DivisionIDs);

IF(@IsAdmin = 1)
BEGIN
	SELECT TOP 100
	e.EntityID as ID,
	e.Company as [Name]
	FROM Entity e
	WHERE e.Company is not null
	AND ISNULL(e.IsSupplier,0) = (CASE WHEN @NotDisplaySuppliers = 1 THEN 0 ELSE ISNULL(e.IsSupplier,0) END)
	AND ((e.Company LIKE '%'+@SearchTerm+'%' 
	OR e.Email LIKE '%'+@SearchTerm+'%' 
	OR e.Switchboard LIKE '%'+@SearchTerm+'%'
	OR e.comptel LIKE '%'+@SearchTerm+'%')
	OR @SearchTerm is null)
	AND (@countdiv = 0 Or (e.EntityID IN (select EntityID from EntityDivision Where DivisionID in (select ID from @DivisionIDs))))
	ORDER BY e.Company
END
ELSE
BEGIN
	SELECT distinct TOP 100
	e.EntityID as ID,
	e.Company as [Name]
	FROM Entity e
	JOIN EntityDivision ed on e.EntityID = ed.EntityID
	JOIN UserDivisions ud on ed.DivisionID = ud.DivisionID
	WHERE e.Company is not null
	AND ISNULL(e.IsSupplier,0) = (CASE WHEN @NotDisplaySuppliers = 1 THEN 0 ELSE ISNULL(e.IsSupplier,0) END)
	AND ud.UserID = @UserID
	AND ((e.Company LIKE '%'+@SearchTerm+'%' 
	OR e.Email LIKE '%'+@SearchTerm+'%' 
	OR e.Switchboard LIKE '%'+@SearchTerm+'%'
	OR e.comptel LIKE '%'+@SearchTerm+'%')
	OR @SearchTerm is null)
	AND  (@countdiv = 0 Or (e.EntityID  IN (select EntityID from EntityDivision Where DivisionID = (select ID from @DivisionIDs))))
	ORDER BY e.Company
END
END
GO