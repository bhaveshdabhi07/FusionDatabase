SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GET_REVIEW_PAYROLL_SUMMARY]
@StaffID int,
@StartDate datetime,
@EndDate datetime
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020/08/20
Last modified by  :     
Last modified     :     
Comments		  :		
***************************************************************************/

WITH PayrollTable  as
    (SELECT Docid,ISNULL(Amount, 0) as Amount,1 as Type,StockID
	FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 0
	UNION ALL
	SELECT Docid, ISNULL(Amount, 0) as Amount, 2 as Type,StockID
	FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 1
	UNION ALL
	SELECT Docid,ISNULL(Amount, 0) as Amount,3 as Type,StockID
	FROM AccPayrollDeductions
	WHERE ISNULL(IsEmployerDeduction, 0) = 0
	UNION ALL
	SELECT Docid,ISNULL(Amount, 0) as Amount,4 as Type,StockID
	FROM AccPayrollDeductions
	WHERE ISNULL(IsEmployerDeduction, 0) = 1)

SELECT
P.DocID,
ST.StaffID,
ISNULL([ST].[Staff Member],'') as StaffMember,
P.DocStatus AS [Status],
P.DateCreated,
P.DatePaid,
P.PeriodType AS [PeriodType],
ISNULL([PE].Amount, 0) as Amount,
PE.Type,
API.ItemDescription
FROM AccPayroll P
LEFT JOIN (SELECT StaffID,ISNULL(firstname, '') + ' ' + ISNULL(Surname, '') AS [Staff Member], StaffNum	FROM Staff) ST
	ON P.Staffid = ST.Staffid
LEFT JOIN Lookup LD
	ON P.DivisionID = LD.LookupID
LEFT JOIN Lookup LBU
	ON P.BusinessUnitID = LBU.LookupID
LEFT JOIN PayrollTable PE
	ON P.DocID = PE.DocID
LEFT JOIN AccPayrollItem API on PE.StockID = API.PayrollItemID
where ST.StaffID = @StaffID
AND CAST(P.DatePaid as date) >= CAST(@StartDate as date)
AND CAST(P.DatePaid as date) <= CAST(@EndDate as date)
order by P.DatePaid
GO