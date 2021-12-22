SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_STAFF_INCREASE_EXPORT]
@StaffIDs nvarchar(max) = null
AS

DECLARE @IsAnnual varchar(50)
DECLARE @FirstDay datetime = DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
DECLARE @LMFirstDay datetime = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 0)
set @IsAnnual = (select SettingValue from SystemSetting where SettingName = 'ANNUAL_TFCE_HISTORY')


select A.*,
(CASE WHEN A.Percentile50 != 0 THEN A.Percentile50 
WHEN (Select top 1 Percentile50 from AccPayrollPercentile where ReportCategory = A.ReportCategory
 AND BusinessUnit = A.BusinessUnit AND Year = Year(A.DatePaid) order by ImportDate desc) is null
 THEN  
 ISNULL((Select top 1 Percentile50 from AccPayrollPercentile where LOWER(ReportCategory) = 'corporate office'
 AND BusinessUnit = A.BusinessUnit AND Year = Year(A.DatePaid) order by ImportDate desc),0)
ELSE ISNULL((Select top 1 Percentile50 from AccPayrollPercentile where ReportCategory = A.ReportCategory
 AND BusinessUnit = A.BusinessUnit AND Year = Year(A.DatePaid) order by ImportDate desc),0) 
 END) as Percentile50th,

(CASE @IsAnnual WHEN 'TRUE' THEN
 ISNULL((select TOP 1 NewProposedTFCE from StaffPayIncrease where StaffID = A.StaffID AND YEAR(DateApproved) = YEAR(GETDATE()) AND IsApproved = 1 AND 
 (MONTH(DateApproved) = 11 OR MONTH(DateApproved) = 9 OR MONTH(DateApproved) = 3) order by DateApproved desc),
 (ISNULL((select TOP 1 ISNULL(ape.Amount,0) from AccPayroll ap join AccPayrollEarnings ape on ap.DocID = ape.DocID
 where ap.StaffID = A.StaffID AND (ap.PeriodType = 'Annually' OR ap.PeriodType = 'Annual') AND YEAR(ap.DatePaid) = YEAR(GetDATE()) AND
 (MONTH(ap.DatePaid) = 11 OR MONTH(ap.DatePaid) = 9 OR MONTH(ap.DatePaid) = 3)  order by ap.DatePaid desc),0) - 
 ISNULL((select TOP 1 ISNULL(apd.Amount,0) from AccPayroll ap join AccPayrollDeductions apd on ap.DocID = apd.DocID
 where ap.StaffID = A.StaffID AND apd.IsEmployerDeduction = 0 AND (ap.PeriodType = 'Annually' OR ap.PeriodType = 'Annual') AND YEAR(ap.DatePaid) = YEAR(GetDATE()) AND
 (MONTH(ap.DatePaid) = 11 OR MONTH(ap.DatePaid) = 9 OR MONTH(ap.DatePaid) = 3)  order by ap.DatePaid desc),0))
 )
 ELSE 
	(ISNULL((select TOP 1 ISNULL(ape.Amount,0) from AccPayroll ap join AccPayrollEarnings ape on ap.DocID = ape.DocID
 where ap.StaffID = A.StaffID AND ap.PeriodType = 'Monthly' AND (DATEADD(m, DATEDIFF(m, 0, ap.DatePaid), 0) = @FirstDay)  order by ap.DatePaid desc),0) - 
 ISNULL((select TOP 1 ISNULL(apd.Amount,0) from AccPayroll ap join AccPayrollDeductions apd on ap.DocID = apd.DocID
 where ap.StaffID = A.StaffID AND apd.IsEmployerDeduction = 0 AND ap.PeriodType = 'Monthly' AND (DATEADD(m, DATEDIFF(m, 0, ap.DatePaid), 0) = @FirstDay)
 order by ap.DatePaid desc),0))
 END)
 as ProposedTFCE,

  (CASE @IsAnnual WHEN 'TRUE' THEN
 ISNULL((select TOP 1 NewProposedTFCE from StaffPayIncrease where StaffID = A.StaffID AND YEAR(DateApproved) = YEAR(GETDATE()) - 1 AND IsApproved = 1 AND 
 (MONTH(DateApproved) = 11 OR MONTH(DateApproved) = 9 OR MONTH(DateApproved) = 3) order by DateApproved desc),
 (ISNULL((select TOP 1 ISNULL(ape.Amount,0) from AccPayroll ap join AccPayrollEarnings ape on ap.DocID = ape.DocID
 where ap.StaffID = A.StaffID AND (ap.PeriodType = 'Annually' OR ap.PeriodType = 'Annual') AND YEAR(ap.DatePaid) = YEAR(GetDATE()) - 1 AND
 (MONTH(ap.DatePaid) = 11 OR MONTH(ap.DatePaid) = 9 OR MONTH(ap.DatePaid) = 3)  order by ap.DatePaid desc),0) - 
 ISNULL((select TOP 1 ISNULL(apd.Amount,0) from AccPayroll ap join AccPayrollDeductions apd on ap.DocID = apd.DocID
 where ap.StaffID = A.StaffID AND apd.IsEmployerDeduction = 0 AND (ap.PeriodType = 'Annually' OR ap.PeriodType = 'Annual') AND YEAR(ap.DatePaid) = YEAR(GetDATE()) - 1 AND
 (MONTH(ap.DatePaid) = 11 OR MONTH(ap.DatePaid) = 9 OR MONTH(ap.DatePaid) = 3)  order by ap.DatePaid desc),0))
 )
 ELSE 
	(ISNULL((select TOP 1 ISNULL(ape.Amount,0) from AccPayroll ap join AccPayrollEarnings ape on ap.DocID = ape.DocID
 where ap.StaffID = A.StaffID AND ap.PeriodType = 'Monthly' AND (DATEADD(m, DATEDIFF(m, 0, ap.DatePaid), 0) = @LMFirstDay)  order by ap.DatePaid desc),0) - 
 ISNULL((select TOP 1 ISNULL(apd.Amount,0) from AccPayroll ap join AccPayrollDeductions apd on ap.DocID = apd.DocID
 where ap.StaffID = A.StaffID AND apd.IsEmployerDeduction = 0 AND ap.PeriodType = 'Monthly' AND (DATEADD(m, DATEDIFF(m, 0, ap.DatePaid), 0) = @LMFirstDay)
 order by ap.DatePaid desc),0))
 END)
 as PYTFCE
  from 
(
select  
s.StaffID,
s.Firstname,
s.Surname,
s.StaffNum,
s.NickName,
s.IDNum,
s.DateEmployed,
s.TerminationDate,
DG.Value as Division,
BG.Value as BusinessUnit,
OL.Value as OccLevel,
OC.Value as OccCat,
RC.Value as ReportCategory,
DA.Value as Position,
J.Value as Gender,
s.TaxOffice,
s.TaxRefNo,
s.Tel,
s.Ext,
s.BusCell,
s.isActive,
AP.DatePaid,
CONVERT(decimal(18,2),ISNULL(SUM(APE.Amount),0)) as Total,
ISNULL((select TOP 1 Percentil50th from StaffPayIncrease where StaffID = s.StaffID AND IsApproved is null order by StaffPayIncreaseID desc),0) as Percentile50,
ISNULL((select TOP 1 CAST(ISNULL(OldTFCE,0) as varchar(50)) + ',' + CAST(ISNULL(OLDApprovedTFCE,0) as varchar(50)) + ',' + CAST(ISNULL(NewTFCE,0) as varchar(50))+ ',' + CAST(ISNULL(NewProposedTFCE,0) as varchar(50)) from StaffPayIncrease where StaffID = s.StaffID AND IsApproved is null  order by StaffPayIncreaseID desc),
ISNULL((select TOP 1 CAST(ISNULL(NewTFCE,0) as varchar(50)) + ',' + CAST(ISNULL(NewProposedTFCE,0) as varchar(50)) + ',' + CAST(ISNULL(NewProposedTFCE,0) as varchar(50))+ ',0' from StaffPayIncrease where StaffID = s.StaffID AND ApprovedByUserID is not null  order by StaffPayIncreaseID desc),'0,0,0,0')) as NEWProposedTFCE,
ISNULL((select TOP 1 l.Value from StaffPayIncrease spi join Lookup l on spi.CommentId = l.LookupID  where spi.StaffID = s.StaffID AND spi.IsApproved is null order by spi.StaffPayIncreaseID desc),'') as Comments,
ISNULL((select TOP 1 AdditionalComments from StaffPayIncrease where StaffID = s.StaffID AND IsApproved is null order by StaffPayIncreaseID desc),'') as AdditionalComments
from Staff s 
LEFT JOIN Lookup DG on s.Departmentid = DG.LookupID
LEFT JOIN Lookup BG on s.JobDepartment = BG.LookupID
LEFT JOIN Lookup OC on s.OccCat = OC.LookupID
LEFT JOIN Lookup OL on s.OccLevel = OL.LookupID
LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
LEFT JOIN Lookup DA on s.position = DA.LookupID
LEFT JOIN Lookup J on s.Gender = J.LookupID
LEFT JOIN AccPayroll AP on s.StaffID = AP.StaffID
LEFT JOIN AccPayrollEarnings APE on AP.DocID = APE.DocID
where s.isActive = 1
AND (@StaffIDs is null OR CharIndex(',' + convert(varchar, s.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0) 
GROUP BY s.StaffID,s.Firstname,s.Surname,s.StaffNum,s.NickName,s.IDNum,s.DateEmployed,s.TerminationDate,s.TaxOffice,s.BusCell,s.isActive,s.TaxRefNo,s.Tel,s.Ext,DG.Value,BG.Value,OL.Value,OC.Value,RC.Value,Da.Value,J.Value,AP.DatePaid) A
GO