SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PAY_LIST]
(
@Start int,
@Length int,
@UserID int = null,
@IsAdmin bit = null,
@StaffID int = null,
@DivisionID int = null,
@BusinessUnitId int = null,
@FromDate datetime = null,
@ToDate datetime = null
)
AS

IF(@Length = -1)  
BEGIN  
SET @Length = 999999  
END  

DECLARE @PayrollList TABLE
(
DocID bigint,
StaffID int,
StaffNum varchar(500),
StaffName varchar(500),
DatePaid datetime
)

insert into @PayrollList(DocID,StaffID,StaffNum,StaffName,DatePaid)
select
ap.DocID,
ap.StaffID,
s.StaffNum,
s.Firstname + ' ' +s.Surname,
ap.DatePaid
from AccPayroll ap
join Staff s on ap.StaffID = s.StaffID
join Users u on s.StaffID = u.StaffID
where ISNULL(s.isActive,0) = 1
AND (@IsAdmin = 1 OR (@IsAdmin = 0 AND u.UserID = @UserID))
AND (@StaffID IS NULL OR s.StaffID = @StaffID)
AND (@DivisionID IS NULL OR ap.DivisionID = @DivisionID)
AND (@BusinessUnitId IS NULL OR s.JobDepartment = @BusinessUnitId)
AND (@FromDate IS NULL OR CAST(ap.DatePaid as date) >= CAST(@FromDate as date))
AND (@ToDate IS NULL OR CAST(ap.DatePaid as date) >= CAST(@ToDate as date))


select 
api.ItemCode as Code,
api.ItemDescription as Description,
SUM(ISNULL(ape.Amount,0)) as Amount
from @PayrollList pl
join AccPayrollEarnings ape on pl.DocID = ape.DocID
join AccPayrollItem api on ape.StockID = api.PayrollItemID
where ISNULL(ape.IsBenefit,0) = 0
group by api.ItemCode,api.ItemDescription

select 
api.ItemCode as Code,
api.ItemDescription as Description,
SUM(ISNULL(ape.Amount,0)) as Amount
from @PayrollList pl
join AccPayrollEarnings ape on pl.DocID = ape.DocID
join AccPayrollItem api on ape.StockID = api.PayrollItemID
where ISNULL(ape.IsBenefit,0) = 1
group by api.ItemCode,api.ItemDescription

select 
api.ItemCode as Code,
api.ItemDescription as Description,
SUM(ISNULL(apd.Amount,0)) as Amount
from @PayrollList pl
join AccPayrollDeductions apd on pl.DocID = apd.DocID
join AccPayrollItem api on apd.StockID = api.PayrollItemID
where ISNULL(apd.IsEmployerDeduction,0) = 0
group by api.ItemCode,api.ItemDescription

select 
api.ItemCode as Code,
api.ItemDescription as Description,
SUM(ISNULL(apd.Amount,0)) as Amount
from @PayrollList pl
join AccPayrollDeductions apd on pl.DocID = apd.DocID
join AccPayrollItem api on apd.StockID = api.PayrollItemID
where ISNULL(apd.IsEmployerDeduction,0) = 1
group by api.ItemCode,api.ItemDescription


DECLARE @GrossEarnings TABLE
(
DocID bigint,
GrossEarnings money
)

DECLARE @Benifits TABLE
(
DocID bigint,
Benifits money
)

DECLARE @Deducations TABLE
(
DocID bigint,
Deducations money
)

DECLARE @CompanyContributions TABLE
(
DocID bigint,
CompanyContributions money
)


insert into @GrossEarnings
select DocID,SUM(ISNULL(Amount,0)) as GrossEarnings from AccPayrollEarnings 
where ISNULL(IsBenefit,0) = 0 
group by DocID

insert into @Benifits
select DocID,SUM(ISNULL(Amount,0)) as Benifits from AccPayrollEarnings 
where ISNULL(IsBenefit,0) = 1 
group by DocID

insert into @Deducations
select DocID,SUM(ISNULL(Amount,0)) as Deducations from AccPayrollDeductions 
where ISNULL(IsEmployerDeduction,0) = 0 
group by DocID

insert into @CompanyContributions
select DocID,SUM(ISNULL(Amount,0)) as CompanyContributions from AccPayrollDeductions 
where ISNULL(IsEmployerDeduction,0) = 1 
group by DocID


select outtbl.* into #tmptbl
from (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY B.[Year] desc,B.[Month] desc) AS [Key], *
FROM
(
select 
pl.DocID,
MONTH(pl.DatePaid) as [Month],
YEAR(pl.DatePaid) as [Year],
pl.StaffID,
pl.StaffNum,
pl.StaffName,
SUM(e.GrossEarnings) as GrossEarnings,
SUM(b.Benifits) as Benifits,
SUM(d.Deducations) as Deducations,
SUM(c.CompanyContributions) as CompanyContributions
from @PayrollList pl
left join @GrossEarnings e on pl.DocID = e.DocID
left join @Benifits b on pl.DocID = b.DocID
left join @Deducations d on pl.DocID = d.DocID
left join @CompanyContributions c on pl.DocID = c.DocID
group by pl.DocID,pl.StaffID,pl.StaffNum,pl.StaffName,MONTH(pl.DatePaid),YEAR(pl.DatePaid)
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)
GO