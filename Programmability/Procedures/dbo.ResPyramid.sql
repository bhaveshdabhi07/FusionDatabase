SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[ResPyramid]
@JobDeptID  INT = NULL,
@DivID  INT = NULL,
@DateFrom  DATETIME,
@DateTo  DATETIME

AS
declare @NewLeads decimal

BEGIN
SET  ARITHABORT ON

SELECT sum(isnull(A.TotalEarings,0)) as TotalEarings, isnull(PC.Category_Name,'No Pay Category')  as PayCategory
FROM (
      SELECT  Sum(isnull(PE.Amount,0)) as TotalEarings, P.DocID
      FROM AccPayrollEarnings PE
      LEFT JOIN AccPayroll P
            ON PE.DocID = P.DocID
      LEFT JOIN (SELECT StaffID, DepartmentID, JobDepartment FROM Staff) S
            ON P.StaffID = S.StaffID
      LEFT JOIN (SELECT LookupID, Value as [JobDept] FROM Lookup) LJD
            ON S.JobDepartment = LJD.LookupID
      LEFT JOIN (SELECT LookupID,Value as [Division] FROM Lookup) LD
            ON S.DepartmentID = LD.LookupID
      WHERE
      P.DatePaid Between @DateFrom AND @DateTo
      AND (S.DepartmentID = @DivID OR 0 = @DivID)
      AND (S.JobDepartment = @JobDeptID OR 0 = @JobDeptID )
      GROUP BY P.DocID
) A
LEFT JOIN Dashboard_RP_PayCategory PC
ON A.TotalEarings between PC.ValueFrom AND PC.ValueTo
GROUP BY PC.Category_Name
ORDER BY TotalEarings

END
GO