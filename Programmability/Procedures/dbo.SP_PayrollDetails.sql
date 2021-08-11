SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_PayrollDetails]
@StartDate date,
@EndDate date,
@pageNumber int = null,
@pageSize int = null
AS
/***************************************************************************

Created by        :     Hemanshu Goswami

Created date      :     2019/03/06

Last modified by  :     Bhavesh Dabhi

Last modified     :     17/09/2020

Comments		  :		Resolved the issue of the division and business unit

***************************************************************************/
BEGIN

SET @pageNumber = (CASE WHEN @pageNumber is null THEN 0 ELSE @pageNumber END)
SET @pageSize = (CASE WHEN @pageSize is null THEN -1 ELSE @pageSize END)

SELECT * FROM (
SELECT ROW_NUMBER() OVER (ORDER BY DatePaid DESC, StaffMember) AS 'RowNumber', * FROM
(
SELECT
P.DocID,
ISNULL(LD.Value,'') AS [Division],  
ISNULL(LBU.Value,'') AS [BusinessUnit],
ISNULL([ST].StaffNum,'') as [StaffNo],
ISNULL([ST].[Staff Member],'') as StaffMember,
P.DocStatus AS [Status],
CONVERT(VARCHAR, P.DateCreated, 111) AS [DateCreated],
CONVERT(VARCHAR, P.DatePaid, 111) AS [DatePaid],
P.PeriodType AS [PeriodType],
CONVERT(VARCHAR, CAST(ISNULL([PE].[Gross Earnings], 0) AS MONEY), 1) AS [GrossEarnings],
CONVERT(VARCHAR, CAST(ISNULL([PED].[Employee Deductions], 0) AS MONEY), 1) AS [EmployeeDeductions],
CONVERT(VARCHAR, CAST(ISNULL([PCD].[Employer Deductions], 0) AS MONEY), 1) AS [CompanyContributions],
CONVERT(VARCHAR, CAST(ISNULL(PBA.[Benefits & Allowances], 0) AS MONEY), 1) AS [BenifitAllownce],
CONVERT(VARCHAR, CAST((ISNULL([PE].[Gross Earnings], 0)) - ISNULL([PED].[Employee Deductions], 0) AS MONEY), 1) AS [NettPay]
FROM AccPayroll P
LEFT JOIN (SELECT StaffID,JobDepartment,ISNULL(firstname, '') + ' ' + ISNULL(Surname, '') AS [Staff Member], StaffNum	FROM Staff) ST
	ON P.Staffid = ST.Staffid
LEFT JOIN Lookup LD
	ON P.DivisionID = LD.LookupID
LEFT JOIN Lookup LBU
	ON ST.JobDepartment = LBU.LookupID
LEFT JOIN (	SELECT Docid,SUM(ISNULL(Amount, 0)) AS [Gross Earnings]
			FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 0
			GROUP BY DocID) PE
	ON P.DocID = PE.DocID
LEFT JOIN (	SELECT Docid, SUM(ISNULL(Amount, 0)) AS [Benefits & Allowances]
			FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 1
			GROUP BY DocID) PBA
	ON P.DocID = PBA.DocID
LEFT JOIN (	SELECT Docid,SUM(ISNULL(Amount, 0)) AS [Employee Deductions]
			FROM AccPayrollDeductions
			WHERE ISNULL(IsEmployerDeduction, 0) = 0
			GROUP BY DocID) PED
	ON P.DocID = PED.DocID
LEFT JOIN (	SELECT Docid,SUM(ISNULL(Amount, 0)) AS [Employer Deductions]
			FROM AccPayrollDeductions
			WHERE ISNULL(IsEmployerDeduction, 0) = 1	
			GROUP BY DocID) PCD
	ON P.DocID = PCD.DocID
--{where}
WHERE P.DatePaid >= @StartDate AND  P.DatePaid <= @EndDate
)B
)C
WHERE RowNumber > @pageNumber AND (RowNumber <= (@pageSize + @pageNumber) OR @pageSize = -1);
END
GO