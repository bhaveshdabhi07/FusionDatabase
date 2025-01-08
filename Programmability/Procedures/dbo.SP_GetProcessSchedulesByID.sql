SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetProcessSchedulesByID]      
 @StockManufTypeID bigint      
AS      
BEGIN      
      
	   select MP.StockManufTypeID,   MP.ProcessStep AS SubStep,MMFirst.StockDescription as [Material] , MP.MaterialLineID,
		MP.ManufType,LMT.Value as Proccess,CAST(MP.DurationInMins as nvarchar(10)) as EstimateDuration,
		CAST(MP.DurationInMinsPerUnit  as nvarchar(10)) as EstimateRemaining ,MP.ProcessRanking as Step,MP.StatusID ,CS.Value as CurrentStatus,E.Company as ExternalContractor,MP.SupplierID,MP.ManufDesc as Instruction 
		from AccMANUFACTURE_PROCESS MP
		LEFT JOIN Lookup LMT   ON MP.ManufType = LMT.Lookupid  
		LEFT JOIN Lookup CS   ON MP.StatusID = CS.Lookupid 
		 LEFT JOIN  (SELECT * FROM AccMANUFACTURE_MATERIALS) MMFirst   ON MP.MaterialLineID = MMFirst.LineID  
		LEFT JOIN Entity E   ON MP.SupplierID = E.EntityID
		where MP.StockManufTypeID = @StockManufTypeID
   
END
GO