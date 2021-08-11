SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

-- ================================================
-- Template generated from Template Explorer using:
-- Create Inline Function (New Menu).SQL
--
-- Use the Specify Values for Template Parameters 
-- command (Ctrl-Shift-M) to fill in the parameter 
CREATE FUNCTION [dbo].[fn_GL_Report]()
Returns @tblGL Table
(	[DateCompleted] Datetime,
    [DocID] Int,
    [DivisionID] Int, 
    [Doc] Varchar(500),
    [GL]  Varchar(500),
    [Type] Varchar(100),
    [Description] Varchar(1000),
    [DR] Money,
    [CR] Money,
    [StockID] Int,
    [Ref] Varchar(500),
    [JournalID] Int,
    [ReportCategoryID] Int,
    [Notes]  Varchar(1000),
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