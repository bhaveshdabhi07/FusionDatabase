SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_AGE_ANALYSIS_REPORT]
(@AtDate datetime)
AS

WITH ScheduleList(RowNo,DocID,MonthlyAmount,Balance) as 
(select ROW_NUMBER() OVER (PARTITION BY DocID ORDER BY SchedDate desc) as RowNo,
DocID,
MonthlyValue,
Balance 
from LIABILITY_SCHEDULE 
where CAST(SchedDate as date) < CAST(@AtDate as date))


select 
lm.DocID,
lm.DocNo,
ent.Company CompanyName,
ec.FirstName + ' ' + ec.Surname as ContactName,
Cast(ls.Balance as float) as TotalBalance,
l.Value as Division
from LIABILITY_MASTER lm
left join Entity ent on lm.EntityID=ent.EntityID
left join EntityContact ec on lm.EntityContactID=ec.EntityContactID
left join (select * from ScheduleList where RowNo = 1) ls on lm.DocID = ls.DocID
left join Lookup l on lm.DivisionID=l.LookupID
GO