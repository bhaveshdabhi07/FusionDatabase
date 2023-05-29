SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_GL_Report]()
Returns @tblGL Table
(	[DateCompleted] Datetime,
    [DocID] Int,
    [DivisionID] Int, 
    [Doc] Varchar(500)COLLATE Latin1_General_CI_AS ,
    [GL]  Varchar(500)COLLATE Latin1_General_CI_AS ,
    [Type] Varchar(100)COLLATE Latin1_General_CI_AS ,
    [Description] Varchar(1000)COLLATE Latin1_General_CI_AS ,
    [DR] Money,
    [CR] Money,
    [StockID] Int,
    [Ref] Varchar(500)COLLATE Latin1_General_CI_AS ,
    [JournalID] Int,
    [ReportCategoryID] Int,
    [Notes]  Varchar(1000)COLLATE Latin1_General_CI_AS ,
    [ProjectID] Int)
AS
BEGIN
	INSERT INTO @tblGL
	SELECT * FROM V_GL_RAW_Sales
	UNION ALL
	SELECT * FROM V_GL_RAW_Purchases
	UNION ALL
	SELECT * FROM V_GL_RAW_Cashbook 
	UNION ALL
	SELECT * FROM V_GL_RAW_StockTake
	UNION ALL
	SELECT * FROM V_GL_RAW_OpeningBalance
	UNION ALL
	SELECT * FROM V_GL_RAW_Assets
	UNION ALL
	SELECT * FROM V_GL_RAW_Adjustments
RETURN
END
GO