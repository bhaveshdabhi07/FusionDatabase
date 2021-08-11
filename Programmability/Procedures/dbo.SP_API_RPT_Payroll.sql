SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
 

CREATE PROCEDURE [dbo].[SP_API_RPT_Payroll] 
(
@UserID bigint, @DateFrom datetime, @DateTo datetime, 
@FilterDivsionIDs varchar(8000) = '',
@FilterPayrollCode varchar(8000) ='',
@FilterPayrollDescription varchar(8000) ='',
@FilterStaffNum varchar(8000) = '',
@FilterStaffName varchar(8000) = '',
@FilterStaffIDs varchar(8000) ='',
@FilterBusinessUnitIDs varchar(8000) = ''
)
AS


--Created by		:	Hal Fynn
--Created date		:	2019/12/09 13:22
--Last modified by	:	Hal Fynn
--Last modified		:	2019/12/10 10:36


/*
DECLARE @UserID as bigint =1 
DECLARE @DateFrom as datetime = '2019/06/01' 
DECLARE @DateTo as datetime = '2020/09/01' 
DECLARE @FilterDivsionIDs as varchar(8000) = '1'
DECLARE @FilterPayrollCode as varchar(8000) =''
DECLARE @FilterPayrollDescription as varchar(8000) =''
DECLARE @FilterStaffNum as varchar(8000) = ''
DECLARE @FilterStaffName as varchar(8000) = ''
DECLARE @FilterStaffIDs as varchar(8000) =''
DECLARE @FilterBusinessUnitIDs as varchar(8000) = ''
*/

SELECT
Convert(varchar,(0)) + '#' + Convert(Varchar,(P.DocID)) + '#' + 'Payslip' as [ID],
P.DocID,
convert(varchar,(P.DatePaid),111) + ' - ' + 'Payslip' + ' ' + left('00000000', 8- len((P.DocID))) + convert(varchar,(P.DocID))  as [Doc. Full Description],
P.DivisionID,
LD.Value AS [Division],  
P.BusinessUnitID,
isnull(LBU.Value,'Not set') AS [Business Unit],
P.StaffID,
isnull([ST].StaffNum, 'Not set') as [Staff No.],
[ST].[Staff Member],
P.DocStatus AS [Status],
CONVERT(VARCHAR, P.DateCreated, 111) AS [Date Created],
CONVERT(VARCHAR, P.DatePaid, 111) AS [Date Paid],
P.PeriodType AS [Period Type],
PDet.[Type],
CASE WHEN PUS.UserID is null then 'PERMISSION DENIED' ELSE PDeti.Itemcode END as [Item Code],
CASE WHEN PUS.UserID is null then 'PERMISSION DENIED' ELSE PDetI.ItemDescription END as [Item Description],  
CASE WHEN PUS.UserID is null then 0 ELSE CASE WHEN PDET.[Type] = 'Gross Earnings'   THEN isnull(PDet.[Value],0) ELSE 0  END END as [Gross Earnings],
CASE WHEN PUS.UserID is null then 0 ELSE CASE WHEN PDET.[Type] = 'Benefits & Allowances'   THEN isnull(PDet.[Value],0) ELSE 0  END END as [Benefits & Allowances],
CASE WHEN PUS.UserID is null then 0 ELSE CASE WHEN PDET.[Type] = 'Employer Deductions'   THEN isnull(PDet.[Value],0) ELSE 0  END END as [Employer Deductions],
CASE WHEN PUS.UserID is null then 0 ELSE CASE WHEN PDET.[Type] = 'Employee Deductions'   THEN isnull(PDet.[Value],0) ELSE 0  END END as [Employee Deductions],
CASE WHEN PUS.UserID is null then 0 ELSE CASE WHEN PDET.[Type] in ('Employee Deductions','Gross Earnings')   THEN isnull(PDet.[Value],0) ELSE 0  END END as [Nett Pay]
FROM AccPayroll P
LEFT JOIN (SELECT StaffID,ISNULL(firstname, '') + ' ' + ISNULL(Surname, '') AS [Staff Member], StaffNum	FROM Staff) ST
	ON P.Staffid = ST.Staffid
LEFT JOIN Lookup LD
	ON P.DivisionID = LD.LookupID
LEFT JOIN Lookup LBU
	ON P.BusinessUnitID = LBU.LookupID
LEFT JOIN (	SELECT Docid,SUM(ISNULL(Amount, 0)) AS [Value], StockID, 'Gross Earnings' as [Type]
			FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 0
			GROUP BY DocID,StockID
			UNION ALL
			SELECT Docid, SUM(ISNULL(Amount, 0)) AS [Value] ,StockID, 'Benefits & Allowances' as [Type]
			FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 1
			GROUP BY DocID,StockID
			UNION ALL
			SELECT Docid, - SUM(ISNULL(Amount, 0)) as [Value], StockID, 'Employee Deductions' as [Type]
			FROM AccPayrollDeductions
			WHERE ISNULL(IsEmployerDeduction, 0) = 0
			GROUP BY DocID,StockID
			UNION ALL
			SELECT Docid, - SUM(ISNULL(Amount, 0)) as [Value],StockID, 'Employer Deductions' as [Type]
			FROM AccPayrollDeductions
			WHERE ISNULL(IsEmployerDeduction, 0) = 1	
			GROUP BY DocID,StockID
			) PDET
	ON P.DocID = PDET.DocID
LEFT JOIN (SELECT * FROM AccPayrollItem ) PDETi
	ON PDET.StockID = PDETi.PayrollItemID 
LEFT JOIN (SELECT distinct userid, staffid FROM PayrollSecurityStaff WHERE UserID = @UserID  ) PUS
	ON P.StaffID = PUS.StaffID 
WHERE P.DatePaid between @DateFrom  AND @DateTo 
AND Charindex( ',' + convert(varchar,isnull(P.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND (ST.StaffNum  like '%' + @FilterStaffNum   + '%')
AND (ST.[Staff Member] like  '%' +  @FilterStaffName  + '%')
AND (Charindex( ',' + convert(varchar,isnull(P.StaffID   ,0 )) +',' , ',' + @FilterStaffIDs + ','  ) > 0 OR isnull(@FilterStaffIDs,'') = '' )
AND (Charindex( ',' + convert(varchar,isnull(P.BusinessUnitID     ,0 )) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR isnull(@FilterBusinessUnitIDs,'') = '' )
AND (PDeti.Itemcode like '%' + @FilterPayrollCode +'%' )
AND (PDeti.ItemDescription like '%' + @FilterPayrollCode  +'%' )
GO