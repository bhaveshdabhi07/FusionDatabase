SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Manufacturing_Search] (
@JobNo int,
@MachineID nvarchar(max),
@OperatorID int,
@ProcessTypeID nvarchar(max) ,
@FromDate datetime, 
@ToDate datetime,
@CommonParam varchar(max))
AS


/***************************************************************************

Created by        :     Hal Fynn

Created date      :     2017/07/03 13:47

Last modified by  :     Himanshu

Last modified     :     2019/06/13

Comment           :     

***************************************************************************/
select Distinct M.DocID, 
convert(varchar,M.DocID) as [JobNo],
convert(varchar,MS.StockManufSchedID) as StockManufSchedID,
convert(varchar,MS.StockManufTypeID) as StockManufTypeID,
convert(varchar,isnull(MM.Ranking,0)) + '-' + convert(varchar,isnull( MP.ProcessStep,0)) as [Step],
ExtJobNo as [ExtJobNo], 
LMP.Value as [Type],
MP.ManufType as TypeID,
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
(M.DocID = @JobNo OR @JobNo = 0)

--AND (MA.MachineAreaID = @MachineID OR @MachineID = 0)
AND (@MachineID IS NULL OR CharIndex(',' + convert(varchar,MA.MachineAreaID ) +',' ,  ',' + @MachineID + ',') > 0) 
AND (SO.StaffID = @OperatorID OR @OperatorID = 0)

--AND (LMP.LookupID = @ProcessTypeID OR @ProcessTypeID = 0)

AND (@ProcessTypeID IS NULL  OR CharIndex(',' + convert(varchar,LMP.LookupID) +',' ,  ',' + @ProcessTypeID + ',') > 0) 
AND ((Cast(SchedStartTime as Date) BETWEEN Cast(@FromDate as Date) AND Cast(@ToDate as Date)) OR (Cast(SchedENDTime as Date) BETWEEN Cast(@FromDate as Date) AND Cast(@ToDate as Date))  OR (Cast(SchedStartTime as Date) <= Cast(@FromDate as Date) AND Cast(SchedENDTime as Date) >= Cast(@ToDate as Date)) OR (@FromDate is null and @ToDate is null))
AND ((M.DocID like '%'+@CommonParam+'%') OR (M.ExtJobNo like '%'+@CommonParam+'%') OR (convert(varchar,isnull(MM.Ranking,0)) + '-' + convert(varchar,isnull( MP.ProcessStep,0)) like '%'+@CommonParam+'%') OR ((Case When M.Entityid is null then 'Stock' ELSE E.Company End) like '%'+@CommonParam+'%') OR @CommonParam is null)
ORDER BY [Start]
GO