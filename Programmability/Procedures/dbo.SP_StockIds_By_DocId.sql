SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_StockIds_By_DocId](@DocId bigint, @DocType varchar(100), @IncludeComponents bit = 0, @ComponentsOnly bit = 0)
AS
BEGIN

--Created by    : Mrugendra (Yogesh) Bhure
--Created date  : 2022/09/08 09:19 GMT
--Modified by : 
--Last modified : 

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

--declare @IncludeComponents bit =  1
--declare @DocType varchar(100) -- 'Manufacturing'
--declare @DocId bigint 
--declare @ComponentsOnly bit = 0

IF @DocType in ('Quote', 'Cost Estimate')
BEGIN
SELECT StockID 
FROM COST_ESTIMATE_MASTER DM
LEFT JOIN COST_ESTIMATE_DETAIL DD ON isnull(DM.DocID,0) = isnull(DD.DocID,0)
WHERE DM.DocID = @DocID AND 
(
	(@ComponentsOnly = 1 AND isnull(Dd.ComponentOfLineID,0)>0)
	OR
	( 
		@ComponentsOnly = 0 AND
		(@IncludeComponents = 1 OR (@IncludeComponents = 0 AND isnull(DD.ComponentOfLineID,0)=0) )		
	)
)
END
IF @DocType in ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note')
BEGIN
SELECT StockID
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL DD ON isnull(DM.DocID,0) = isnull(DD.DocID,0)
WHERE DM.DocID = @DocID  AND 
(
	(@ComponentsOnly = 1 AND isnull(Dd.ComponentOfLineID,0)>0)
	OR
	( 
		@ComponentsOnly = 0 AND
		(@IncludeComponents = 1 OR (@IncludeComponents = 0 AND isnull(DD.ComponentOfLineID,0)=0) )	
	)
)
END
IF @DocType in ('Manufacturing')
BEGIN
SELECT MM.StockID
FROM AccMANUFACTURE M
LEFT JOIN AccMANUFACTURE_MATERIALS MM
ON isnull(M.DocID,0) = isnull(MM.DocID,0)
WHERE M.DocID=@DocId  AND 
(
	(@ComponentsOnly = 1 AND isnull(MM.ComponentOfLineID,0)>0)
	OR
	( 
		@ComponentsOnly = 0 AND
		(@IncludeComponents = 1 OR (@IncludeComponents = 0 AND isnull(MM.ComponentOfLineID,0)=0) )		
	)
)
END
IF @DocType in ('Project', 'Job')
BEGIN

SELECT StockID
FROM Projects DM
LEFT JOIN Job_Stock DD ON isnull(DM.ProjectID,0) = isnull(DD.DocID,0)
WHERE DM.ProjectID = @DocID  AND 
(
	(@ComponentsOnly = 1 AND isnull(Dd.ComponentOfLineID,0)>0)
	OR
	( 
		@ComponentsOnly = 0 AND
		(@IncludeComponents = 1 OR (@IncludeComponents = 0 AND isnull(DD.ComponentOfLineID,0)=0) )					
	)
)
END
--------------------------------------------------------------------------------------------------------------
IF @DocType in ('Contract')
BEGIN
SELECT StockID
FROM Projects DM
LEFT JOIN Contract_Detail DD ON isnull(DM.ProjectID,0) = isnull(DD.DocID,0)
WHERE DM.ProjectID = @DocID   AND
(
	(@ComponentsOnly = 1 AND isnull(Dd.ComponentOfLineID,0)>0)
	OR
	( 
		@ComponentsOnly = 0 AND

		(@IncludeComponents = 1 OR (@IncludeComponents = 0 AND isnull(DD.ComponentOfLineID,0)=0) )			
	)
)
END
-------------------------------------------------------------------------------------------------------------------
IF @DocType in ('Requisition', 'Stock Transfer','Stock Disbursement', 'Expense Claim')
BEGIN

SELECT DM.StockID
FROM EXPENDITURE_MASTER  DM
WHERE DM.ProjectID = @DocID
END
-------------------------------------------------------------------------------------------------------------------
IF @DocType in ('Stock Transfer')
BEGIN
SELECT DM.StockID
FROM EXPENDITURE_MASTER  DM
WHERE DM.DocID = @DocID
END

SET NOCOUNT OFF
SET ANSI_WARNINGS ON

End
GO