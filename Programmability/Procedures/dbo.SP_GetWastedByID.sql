SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWastedByID]        
 @LineId bigint        
AS        
BEGIN        
        
	SELECT   MMW.LineID,  MMW.StockCode as [Code],  MMW.StockDescription as [Description],
	MMW.Comments,  cast(MMW.Qty as nvarchar(10)) as WastedQty,   LLC.value as FromContainer,cast(MMW.WastagePerc as nvarchar(10)) as WastagePerc,
	cast(MMW.LabourCost as nvarchar(10)) AS IntangiblesTotalCost,
	MMW.StockID,MMW.FromContainerID,MMW.ResolutionStatusID,LR.Value as ResolutionStatus, LTC.value as ToContainer ,MMW.ToContainerID
	FROM AccMANUFACTURE_MATERIALS MMW  
	LEFT JOIN (SELECT StockID, SoldBY FROM AccStock) STK  ON MMW.StockID = STK.StockID 
	LEFT JOIN LinkLookup LLC  ON MMW.FromContainerID = LLC.LinkLookupID  
	LEFT JOIN LinkLookup LTC  ON MMW.ToContainerID = LTC.LinkLookupID  
	Left join Lookup LR ON LR.LookupID = MMW.ResolutionStatusID
	WHERE   MMW.LineID = @LineId
     
END
GO