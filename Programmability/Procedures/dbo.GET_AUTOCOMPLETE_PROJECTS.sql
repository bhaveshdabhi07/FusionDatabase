SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create PROCEDURE [dbo].[GET_AUTOCOMPLETE_PROJECTS]
@SearchTerm VARCHAR(500)
AS

/***************************************************************************
Created by        :      MUBIN SAIYED
Created date      :     2020/02/19
***************************************************************************/

Begin
	
	Select top 100 ProjectID ID,ProjectName Name from Projects
	WHERE (isJob is null or isJob=0)
	and ProjectName is not null
	AND ((ProjectName LIKE '%'+@SearchTerm+'%')
	OR @SearchTerm is null)
	ORDER BY ProjectName
END
GO