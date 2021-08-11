SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GetChartData]
@RegionID int,
@Store varchar(50),
@StartDate datetime,
@EndDate datetime
AS
Begin

select S.[name],isnull(S.y,0) AS y,S.AmountType 
from (
select 
'National Sales Shortfall' as [name],
SUM(ps.ActualSales) as y,
'{point.percentage:.1f}%' as AmountType
from Perx_Sales ps 
where 
(ps.RegionID = @RegionID OR @RegionID is null) 
and (ps.Store = @Store Or @Store is null) 
and (@StartDate is null OR CAST(ps.CreationDate as Date) >= Cast(@StartDate as Date)) 
and (@EndDate is null OR CAST(ps.CreationDate as Date) <= Cast(@EndDate as Date))

UNION ALL

select 
'Target Achieved' as [name],
SUM(pst.TargetSales) as y,
'{point.percentage:.1f}%' as AmountType
from Perx_Sales_Target pst 
where (pst.RegionID = @RegionID OR @RegionID is null) and (pst.Store = @Store Or @Store is null) and 
(@StartDate is null OR (CASE ISDATE(pst.Period + '01') WHEN 1 THEN CAST((pst.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
(@EndDate is null OR (CASE ISDATE(pst.Period + '01') WHEN 1 THEN CAST((pst.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
) S

select S.[name],isnull(S.y,0) AS y,S.AmountType 
from (
select 
'National Sales Shortfall' as [name],
SUM(ps.ActualSales) as y,
'{point.percentage:.1f}%' as AmountType
from Perx_Sales ps 
where ps.CustomerType = 'Business' and
(ps.RegionID = @RegionID OR @RegionID is null) 
and (ps.Store = @Store Or @Store is null) 
and (@StartDate is null OR CAST(ps.CreationDate as Date) >= Cast(@StartDate as Date)) 
and (@EndDate is null OR CAST(ps.CreationDate as Date) <= Cast(@EndDate as Date))

UNION ALL

select 
'Target Achieved' as [name],
SUM(pst.TargetSales) as y,
'{point.percentage:.1f}%' as AmountType
from Perx_Sales_Target pst 
where  pst.CustomerType = 'Business' and (pst.RegionID = @RegionID OR @RegionID is null) and (pst.Store = @Store Or @Store is null) and 
(@StartDate is null OR (CASE ISDATE(pst.Period + '01') WHEN 1 THEN CAST((pst.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
(@EndDate is null OR (CASE ISDATE(pst.Period + '01') WHEN 1 THEN CAST((pst.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
) S

select S.[name],isnull(S.y,0) AS y,S.AmountType 
from (
select 
'National Sales Shortfall' as [name],
SUM(ps.ActualSales) as y,
'{point.percentage:.1f}%' as AmountType
from Perx_Sales ps 
where ps.CustomerType = 'Consumer' and
(ps.RegionID = @RegionID OR @RegionID is null) 
and (ps.Store = @Store Or @Store is null) 
and (@StartDate is null OR CAST(ps.CreationDate as Date) >= Cast(@StartDate as Date)) 
and (@EndDate is null OR CAST(ps.CreationDate as Date) <= Cast(@EndDate as Date))

UNION ALL

select 
'Target Achieved' as [name],
SUM(pst.TargetSales) as y,
'{point.percentage:.1f}%' as AmountType
from Perx_Sales_Target pst 
where  pst.CustomerType = 'Consumer' and (pst.RegionID = @RegionID OR @RegionID is null) and (pst.Store = @Store Or @Store is null) and 
(@StartDate is null OR (CASE ISDATE(pst.Period + '01') WHEN 1 THEN CAST((pst.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
(@EndDate is null OR (CASE ISDATE(pst.Period + '01') WHEN 1 THEN CAST((pst.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
) S


select
pn.AgentFirstName +' '+pn.AgentSurName as [name],
SUM(pn.Scores) as Scores,
pn.NPSDescription
from Perx_NPS pn
where (pn.RegionID = @RegionID OR @RegionID is null) and (pn.Store = @Store Or @Store is null) and 
(@StartDate is null OR CAST(pn.CreatedDate as Date) >= Cast(@StartDate as Date)) and 
(@EndDate is null OR CAST(pn.CreatedDate as Date) <= Cast(@EndDate as Date))
group by pn.AgentSalaryReferenceNumber,pn.AgentFirstName,pn.AgentSurName,pn.NPSDescription
order by Scores desc,[name]

declare @NS as float
declare @SD as float
declare @CL as float
declare @SUM as float

set @NS = (select COUNT(*) from Perx_Agent_Questions where Answer1 = 1)
set @SD = (select COUNT(*) from Perx_Agent_Questions where Answer2 = 1)
set @CL = (select COUNT(*) from Perx_Agent_Questions where Answer3 = 1)
set @SUM = @NS + @SD + @CL

select (CASE WHEN @NS = 0 THEN 0 ELSE ((@NS / @SUM) * 100) END)
select (CASE WHEN @SD = 0 THEN 0 ELSE ((@SD / @SUM) * 100) END)
select (CASE WHEN @CL = 0 THEN 0 ELSE ((@CL / @SUM) * 100) END)

declare @TotalTickets as float
declare @WaitingTime as float
declare @ServeTime as float
declare @WT as int
declare @ST as int
declare @AverageWaitingtime varchar(20)
declare @AverageServetime varchar(20)

set @TotalTickets = (select COUNT(*) from Perx_Tickets)
set @WaitingTime = (select SUM(((LEFT(WaitingTime, CHARINDEX(':',WaitingTime)-1)) * 60 * 60) + ((LEFT(SUBSTRING(WaitingTime, CHARINDEX(':',WaitingTime)+1,LEN(WaitingTime)), CHARINDEX(':',SUBSTRING(WaitingTime, CHARINDEX(':',WaitingTime)+1,LEN(WaitingTime)))-1)) * 60) + (CONVERT(FLOAT, (REVERSE(LEFT(REVERSE(WaitingTime), CHARINDEX(':',REVERSE(WaitingTime))-1)))))) from Perx_Tickets)
set @ServeTime = (select SUM(((LEFT(ServeTime, CHARINDEX(':',ServeTime)-1)) * 60 * 60) + ((LEFT(SUBSTRING(ServeTime, CHARINDEX(':',ServeTime)+1,LEN(ServeTime)), CHARINDEX(':',SUBSTRING(ServeTime, CHARINDEX(':',ServeTime)+1,LEN(ServeTime)))-1)) * 60) + (CONVERT(FLOAT, (REVERSE(LEFT(REVERSE(ServeTime), CHARINDEX(':',REVERSE(ServeTime))-1)))))) from Perx_Tickets)

set @WT = @WaitingTime / @TotalTickets
set @ST = @ServeTime / @TotalTickets

set @AverageWaitingtime =  (SELECT RIGHT('0' + CAST(@WT / 3600 AS VARCHAR),2) + ':' + RIGHT('0' + CAST((@WT / 60) % 60 AS VARCHAR),2) + ':' + RIGHT('0' + CAST(@WT % 60 AS VARCHAR),2))
set @AverageServetime =  (SELECT RIGHT('0' + CAST(@ST / 3600 AS VARCHAR),2) + ':' + RIGHT('0' + CAST((@ST / 60) % 60 AS VARCHAR),2) + ':' + RIGHT('0' + CAST(@ST % 60 AS VARCHAR),2))

select @AverageWaitingtime
select @AverageServetime

End
GO