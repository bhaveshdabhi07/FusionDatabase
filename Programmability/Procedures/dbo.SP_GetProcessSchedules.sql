SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetProcessSchedules]        
 @DocID bigint        
AS        
BEGIN        
        
     select MP.StockManufTypeID,   MP.ProcessStep AS SubStep,MMFirst.StockDescription as [Material] ,  LMT.Value as Proccess,CAST(MP.DurationInMins as nvarchar(10)) as EstimateDuration,  
  CAST(MP.DurationInMinsPerUnit  as nvarchar(10)) as EstimateRemaining ,MP.ProcessRanking as Step,CS.Value as CurrentStatus,E.Company as ExternalContractor,MP.ManufDesc as Instruction, 
  '' as Machine,null as NextStart,null as NextEnd,'' as Operator
  --MA.Descr as Machine,MS.SchedStartTime AS  NextStart,MS.SchedEndTime as NextEnd,S.Operator as Operator  
  from AccMANUFACTURE_PROCESS MP  
  LEFT JOIN Lookup LMT   ON MP.ManufType = LMT.Lookupid    
  LEFT JOIN Lookup CS   ON MP.StatusID = CS.Lookupid   
   LEFT JOIN  (SELECT * FROM AccMANUFACTURE_MATERIALS) MMFirst   ON MP.MaterialLineID = MMFirst.LineID    
  LEFT JOIN Entity E   ON MP.SupplierID = E.EntityID  
  --LEFT JOIN AccMANUFACTURE_SCHEDULE MS ON MP.StockManufTypeID = MS.StockManufTypeID  
  --LEFT JOIN AccMANUFACTURE_MACHAREA MA  ON MS.MAchineAreaid = MA.MachineAreaid   
  --LEFT JOIN (SELECT StaffID,isnull(Firstname,'') + ' ' + isnull(surname,'') as [Operator] FROM Staff) S  ON MS.OperatorStaffID = S.StaffiD  
  where MP.DocID = @DocID  
     
END
GO