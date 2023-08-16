SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Manufacturing_Export] (  
@JobNo varchar(max))  
AS  
  
  
/***************************************************************************  
  
Created by        :     Hashir  
  
Created date      :     2023/08/16
  
Last modified by  :     Hashir  
  
Last modified     :     2023/08/16
  
Comment           :       
  
***************************************************************************/  
select Distinct M.DocID,   
convert(varchar,M.DocID) as [JobNo],  
convert(varchar,MS.StockManufSchedID) as StockManufSchedID,  
convert(varchar,MS.StockManufTypeID) as StockManufTypeID,  
convert(varchar,isnull(MM.Ranking,0)) + '-' + convert(varchar,isnull( MP.ProcessStep,0)) as [Step],  
ExtJobNo as [ExtJobNo],   
LMP.Value as [Type],  
isnull(SO.[Operator], 'Not Assigned') as [Operator],  
MA.Descr as [Machine],  
Case When M.Entityid is null then 'Stock' ELSE E.Company End as [ManufacturedFor],  
CONVERT( Varchar, SchedStartTime, 111) + ' ' + CONVERT( Varchar, SchedStartTime, 108) as [Start],  
CONVERT( Varchar, SchedEndTime, 111) + ' ' + CONVERT( Varchar, SchedEndTime, 108) as [End],  
CASE WHEN MP.isComplete =1 THEN 'Completed' ELSE   
  CASE WHEN getdate() between MS.SchedStartTime AND MS.SchedEndTime THEN 'In Progress' ELSE   
   CASE WHEN Getdate() > MS.SchedEndTime THEN 'Overdue' ELSE   
    'Scheduled'   
   END   
  END   
 END as [Status],  
(select TOP 1 LogStatus from AccMANUFACTURE_PROCESS_LOG where StockManufTypeID = MP.StockManufTypeID order by LogDate desc) as LogStatus  
FROM AccMANUFACTURE M  
LEFT JOIN (SELECT Entityid, Company FROM Entity) E  
 ON M.Entityid = E.Entityid and isnull(M.UseEc,0) = 0  
LEFT JOIN (SELECT EntityContactID, isnull(firstname,'') + ' ' + isnull(Surname,'') as [Contact] From EntityContact) EC  
 ON M.EntityId = EC.EntityContactid and isnull(M.UseEc,0) = 1  
LEFT JOIN (SELECT * FROM AccMANUFACTURE_PROCESS) MP  
 ON M.DocID = MP.DocID  
LEFT JOIN (SELECT DocID, [LineID], Ranking FROM  AccMANUFACTURE_MATERIALS ) MM  
 ON M.DocID = MM.DocID AND MP.MaterialLineID = MM.LineID  
LEFT JOIN (SELECT * FROM AccMANUFACTURE_SCHEDULE) MS  
 ON MP.StockMAnufTypeID = MS.StockManufTypeID   
LEFT JOIN Lookup LMP  
 ON MP.ManufType = LMP.LookupID  
LEFT JOIN (SELECT * FROM AccMANUFACTURE_MACHAREA) MA  
 ON MS.MachineAreaID = MA.MachineAreaID  
LEFT JOIN (SELECT StaffID, Firstname + ' ' + Surname as [Operator] from Staff )SO  
 ON MS.OperatorStaffID = SO.StaffID  
WHERE   
 (@JobNo IS NULL OR CharIndex(',' + convert(varchar,M.DocID) +',' ,  ',' + @JobNo + ',') > 0)   

ORDER BY [Start]
GO