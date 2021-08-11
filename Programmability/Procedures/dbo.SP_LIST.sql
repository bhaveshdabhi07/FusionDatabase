SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_LIST]
as
Begin
	SELECT 
		Name 
	FROM dbo.sysobjects
	WHERE ([type] = 'P')
	Order By [Name]
End
GO