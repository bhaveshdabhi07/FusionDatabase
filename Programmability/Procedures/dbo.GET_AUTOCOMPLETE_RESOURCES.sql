SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create PROCEDURE [dbo].[GET_AUTOCOMPLETE_RESOURCES]
@SearchTerm VARCHAR(500)
AS

/***************************************************************************
Created by        :      MUBIN SAIYED
Created date      :     2020/02/19
***************************************************************************/

Begin
	
	Select top 100 StockID ID,isnull(StockCode,'')+' | '+ISNULL(StockDescription,'') Name from AccStock
	WHERE IsHidden != 1 
	and StockDescription is not null
	AND ((StockCode LIKE '%'+@SearchTerm+'%' 
	OR StockDescription LIKE '%'+@SearchTerm+'%')
	OR @SearchTerm is null)
	ORDER BY StockCode,StockDescription
END
GO