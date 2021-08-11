SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[SP_PayrollSummary]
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
SELECT ROW_NUMBER() OVER (ORDER BY DatePaid DESC, StaffMember, DocID,  ItemCode) AS 'RowNumber', * FROM
(SELECT
P.DocID,
ISNULL(LD.Value,'') AS [Division],  
ISNULL(LBU.Value,'') AS [BusinessUnit],
ISNULL([ST].StaffNum,'') as [StaffNo],
ISNULL([ST].[Staff Member],'') as [StaffMember],
P.DocStatus AS [Status],
CONVERT(VARCHAR, P.DateCreated, 111) AS [DateCreated],
CONVERT(VARCHAR, P.DatePaid, 111) AS [DatePaid],
P.PeriodType AS [PeriodType],
ISNULL(PDet.[Type],'') as Type,
ISNULL(PDeti.Itemcode,'') as ItemCode,
ISNULL(PDetI.ItemDescription,'') as ItemDescription,  
ISNULL(PDet.[Value],0) as [TotalAmount]
FROM AccPayroll P
LEFT JOIN (SELECT StaffID,JobDepartment,ISNULL(firstname, '') + ' ' + ISNULL(Surname, '') AS [Staff Member], StaffNum	FROM Staff) ST
	ON P.Staffid = ST.Staffid
LEFT JOIN Lookup LD
	ON P.DivisionID = LD.LookupID
LEFT JOIN Lookup LBU
	ON ST.JobDepartment = LBU.LookupID
LEFT JOIN (	SELECT Docid,SUM(ISNULL(Amount, 0)) AS [Value], StockID, 'Gross Earnings' as [Type]
			FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 0
			GROUP BY DocID,StockID
			UNION ALL
			SELECT Docid, SUM(ISNULL(Amount, 0)) AS [Value] ,StockID, 'Benefits & Allowances' as [Type]
			FROM AccPayrollEarnings WHERE ISNULL(IsBenefit,0) = 1
			GROUP BY DocID,StockID
			UNION ALL
			SELECT Docid,SUM(ISNULL(Amount, 0)) as [Value], StockID, 'Employee Deductions' as [Type]
			FROM AccPayrollDeductions
			WHERE ISNULL(IsEmployerDeduction, 0) = 0
			GROUP BY DocID,StockID
			UNION ALL
			SELECT Docid,SUM(ISNULL(Amount, 0)) as [Value],StockID, 'Employer Deductions' as [Type]
			FROM AccPayrollDeductions
			WHERE ISNULL(IsEmployerDeduction, 0) = 1	
			GROUP BY DocID,StockID
			) PDET
	ON P.DocID = PDET.DocID
LEFT JOIN (SELECT * FROM AccPayrollItem ) PDETi
	ON PDET.StockID = PDETi.PayrollItemID 
WHERE P.DatePaid >= @StartDate AND  P.DatePaid <= @EndDate
)B
)C
WHERE RowNumber > @pageNumber AND (RowNumber <= (@pageSize + @pageNumber) OR @pageSize = -1);

END
GO