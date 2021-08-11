SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

-- =============================================
-- Author:		Ansari Saud
-- Create date: 20-06-2019
-- Description:	store proc for stock take module in mistock app
-- EXEC SP_API_StockTake 1 ,0,'my'
-- =============================================
CREATE PROCEDURE [dbo].[SP_API_StockTake]
	@CurrentUserStaffID int,
	@DocID int,
	@SearchText varchar(max)

AS
BEGIN 

	SELECT 
	@SearchText,
	CONVERT(BIGINT,[DocID]) AS [DocID], 
	convert(varchar,StockTakeName) as [Description],
	convert(varchar,DocStatus) as [Satus],
	convert(varchar,Memo) as [Notes],	 
	CONVERT(VARCHAR, DateCreated, 111)  as [DateCreated]
	--, CounterStaffID,ConfirmerStaffID
	FROM AccStockTakeMaster  
	WHERE 
	DocStatus in ('Counting', 'Confirming','Open') 
	AND (CounterStaffID = @CurrentUserStaffID OR ConfirmerStaffID =  @CurrentUserStaffID)
	AND (ISNULL(@DocID,0) = 0 OR  DocID = @DocID)
	AND (ISNULL(@SearchText,'') = '' OR StockTakeName like '%' + @SearchText + '%' OR DocStatus like '%' + @SearchText + '%' )
	

END
GO