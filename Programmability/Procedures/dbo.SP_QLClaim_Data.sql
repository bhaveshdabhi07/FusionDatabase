SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_QLClaim_Data]
(
@StartDate Datetime=null,
@EndDate Datetime=null,
@Division nvarchar(max) = null,
@BusinessUnit nvarchar(max) = null,
@StaffIDs nvarchar(max) = null,
@ProjectID int = null,
@CreatedBy int = null,
@ShowAccepted bit = null
)

AS
--Created by		:	Bhavesh Dabhi
--Created date		:	2020/04/20
--Last modified by	:	Bhavesh Dabhi	
--Last modified		:	2020/04/28
--Comments			:	Changed the code for display selected claims

SET NOCOUNT ON 
 
SELECT
S.StaffID,
S.StaffPicture as StaffPic,
S.Firstname +' '+S.Surname as CreatedName,
S.StaffNum as EmployeeNo,
pr.Value as StaffPosition,
E.DocID,
(Case  when ISNULL(E.Tax,0) > 0 then ((ISNULL(E.CostPriceEx,0) * ((100 + E.Tax) / 100)) * ISNULL(E.Qty,0))
else (E.CostPriceEx * ISNULL(E.Qty,0)) end) as Total,
E.ActualClaimDate,
P.ProjectName, 
en.Company as ClientName,
E.StockDescription,
E.Memo,
E.Qty,
E.CostPriceEx,
CASE WHEN E.DocumentName IS NOT NULL THEN ('/Uploads/Claim/' + E.DocumentName) ELSE '' END as DocumentName
FROM EXPENDITURE_MASTER E
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON E.CreatedBy = U.UserID 
LEFT JOIN (SELECT StaffID,StaffPicture, Firstname, Surname,StaffNum,position FROM Staff) S
	ON U.StaffID = S.StaffID 
LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
	ON E.ProjectID = P.ProjectID 
LEFT JOIN (SELECT EntityID, Company FROM Entity) en
	ON E.ClientID = en.EntityID 
LEFT join Lookup pr
	on S.position = pr.LookupID
WHERE E.DocType = 'Expense Claim' AND ((ISNULL(@ShowAccepted,0) = 1 AND E.DocStatus = 'Approved') OR (ISNULL(@ShowAccepted,0) = 0 AND E.DocStatus = 'Pending'))
AND (@StartDate IS NULL OR CAST(DateCreated as date) >= CAST(@StartDate as date))
AND (@EndDate IS NULL OR Cast(DateCreated as date) <= Cast(@EndDate as date))
AND (@Division IS NULL OR CharIndex(',' + convert(varchar,E.DivisionID) +',' ,  ',' + @Division + ',') > 0)
AND (@BusinessUnit IS NULL OR CharIndex(',' + convert(varchar,E.JobDepartmentID) +',' ,  ',' + @BusinessUnit + ',') > 0)
AND (@StaffIDs IS NULL OR CharIndex(',' + convert(varchar,U.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0)
AND (@ProjectID IS NULL OR E.ProjectID = @ProjectID)
AND (@CreatedBy IS NULL OR E.CreatedBy = @CreatedBy)
SET NOCOUNT OFF
GO