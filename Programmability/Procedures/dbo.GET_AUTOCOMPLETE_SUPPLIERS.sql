SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create PROCEDURE [dbo].[GET_AUTOCOMPLETE_SUPPLIERS]
@SearchTerm VARCHAR(500)
AS

/***************************************************************************
Created by        :      MUBIN SAIYED
Created date      :     2020/02/19
***************************************************************************/

Begin
	SELECT TOP 100
	e.EntityID as ID,
	e.Company as [Name],
	e.PriceListID
	FROM Entity e
	WHERE e.Company is not null
	AND isnull(e.InActive,0) = 0
	AND IsSupplier=1
	AND ((e.Company LIKE '%'+@SearchTerm+'%' 
	OR e.Email LIKE '%'+@SearchTerm+'%' 
	OR e.Switchboard LIKE '%'+@SearchTerm+'%'
	OR e.comptel LIKE '%'+@SearchTerm+'%')
	OR @SearchTerm is null)
	ORDER BY e.Company
END
GO