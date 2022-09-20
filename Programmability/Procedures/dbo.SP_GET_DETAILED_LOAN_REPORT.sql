SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_DETAILED_LOAN_REPORT]
AS


WITH ScheduleList(RowNo,DocID,MonthlyAmount,Balance) as 
(select ROW_NUMBER() OVER (PARTITION BY DocID ORDER BY SchedDate) as RowNo,
DocID,
MonthlyValue,
Balance 
from LIABILITY_SCHEDULE 
where CAST(SchedDate as date) >= CAST(GETDATE() as date))

select 
lm.DocID,
lm.DocNo,
ent.Company EntityName,
lm.OriginalCapitalBalance,
lm.RaisingFee + lm.AdminFee as RaisingAdminFee,
lm.PrimePlus,
lm.OriginalIntrestRate as InterestRate,
lm.FirstInvDate,
lm.FirstPaymentDate,
Cast(ls.MonthlyAmount as float) as MonthlyAmount,
Cast(ls.Balance as float) as Balance,
(select COUNT(*) from ScheduleList where DocID = lm.DocID) as NoPeriodsRemaining
from LIABILITY_MASTER lm
left join Entity ent on lm.EntityID=ent.EntityID
left join (select * from ScheduleList where RowNo = 1) ls on lm.DocID = ls.DocID
GO