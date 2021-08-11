SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO







CREATE View [dbo].[V_SalesPipelineDetail]
as 

 Select spd .* , stk .*   From (SELECT *,'Accepted' as DetailStatus
  FROM  [dbo].[SalesPipelineDetailAccepted]
   union 
   SELECT  *,'Quoted' as DetailStatus
  FROM  [dbo].[SalesPipelineDetailQuoted])  spd 
  left join (SELECT   [StockID]
      ,[StockCode]
      ,[StockDescription]
      
  FROM  [dbo].[AccStock]) stk on spd .ProductID = stk .StockID 




GO