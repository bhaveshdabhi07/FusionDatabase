SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Vital_Create_Debtor_Doc]
(
@DocType varchar(max),
@DocStatus varchar(max)
)
AS

--DECLARE @DocType varchar(max) = 'Invoice'
--DECLARE @DocStatus varchar(max) = 'Open'

Insert Into DEBTOR_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, SalesRepID, LastUpdated, ETA, DivisionID, Currency, ROE, TaxTypeID, Tax, Memo, ClientPO)
Select Distinct
1,
GetDate(),
ISNULL(Convert(datetime,V.[Date]),GetDate()),
E.EntityId,
@DocType,
@DocStatus,
E.SalesConsID,
GETDATE(),
GetDate(),
L.LookupID,
'R',
1,
ISNULL(TT.TaxTypeID, (Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1)),
ISNULL(TT.TaxPercentage, (Select Top 1 TaxPercentage From AccTaxType where IsDefault = 1)),
'Invoice Import ' + Convert(varchar,GetDate(),111),
V.PONum

From VitalInvoiceImport V
LEft Join Entity E
ON V.AccountNum = E.accountnum
Left Join (Select * From Lookup where Class = 'Divisions') ED
ON V.Divisions = ED.Value
Left Join EntityDivision EDD
ON E.EntityID = EDD.EntityID AND ED.LookupID = EDD.DivisionID
--Left Join (Select ProjectNum, MAX(ProjectID) as ProjectID From Projects Where ProjectNum IS NOT NULL Group By ProjectNum) P
--ON V.PayRun = P.ProjectNum
Left Join (Select * From Lookup Where Class = 'Divisions') L
ON V.Divisions = L.Value
Left Join AccTaxType TT
ON E.TaxTypeID = TT.TaxTypeID
Where EDD.EntityDivisionID IS NOT NULL



Insert Into Debtor_Detail (DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, TaxTypeID, Tax, DivisionID, ReportCategoryID, ProjectID, Comments, ContainerID)
Select
DM.DocID,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE ISNULL(-1 * GL.GLCodeID,0) END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE ISNULL(Convert(varchar,GL.GLCode),'') END,
ISNULL(GL.[GL Name],V.[Description]),
CASE WHEN V.Code = 'Comment' THEN 0 ELSE Convert(float,V.QTY) END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE (Select Top 1 LookupID From Lookup where Class = 'PriceCategory' AND Value LIKE '%Standard%') END,
CASE WHEN Convert(float,V.Price) < 0 THEN CASE WHEN V.Code = 'Comment' THEN 0 ELSE 0 END ELSE CASE WHEN V.Code = 'Comment' THEN 0 ELSE Convert(float,V.Price) END END,
CASE WHEN V.Code = 'Comment' THEN 0 ELSE Convert(float,V.Price) END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE DM.TaxTypeID END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE DM.Tax END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE DM.DivisionID END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE RC.LookupID END,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE ISNULL(DM.ProjectID,P.ProjectID) END,
V.Comments,
CASE WHEN V.Code = 'Comment' THEN NULL ELSE (Select Top 1 LinkLookupID From LinkLookup where Class = 'StockContainer' AND LinkedTo = DM.DivisionID) END
From VitalInvoiceImport V
Left Join (Select
MAX(DocID) as [DocID],
E.accountnum,
P.ProjectID,
P.ProjectName,
L.Value as [Division],
DM.DivisionID,
DM.TaxTypeID,
DM.Tax
From DEBTOR_MASTER DM
Left Join Lookup L ON DM.DivisionID = L.LookupID
Left Join Projects P ON DM.ProjectID = P.ProjectID
Left Join Entity E ON DM.EntityID = E.EntityID
Where DocType = @DocType AND DocStatus = @DocStatus AND DM.Memo = 'Invoice Import ' + Convert(varchar,GetDate(),111)
Group By E.accountnum, P.ProjectID,P.ProjectName, L.Value, DM.TaxTypeID, DM.Tax, DM.DivisionID) DM
ON V.AccountNum = DM.accountnum
AND V.Divisions = DM.Division
--Left Join AccStock AST
--ON V.Code = AST.StockCode
Left Join (Select GLCodeID, GLCode, GLCategoryID, L.VAlue as [GL Name] From AccGLCode GL Left Join Lookup L ON GL.GLCategoryID = L.LookupID) GL
ON V.Code = Convert(varchar,GL.GLCode)
Left Join (Select Distinct MAX(LookupID) as LookupID, Value From Lookup where Class = 'GLReportCategory' Group By Value) RC
ON V.ReportCat = RC.Value
Left Join (Select ProjectName, MAX(ProjectID) as ProjectID From Projects Where ProjectName IS NOT NULL Group By ProjectName) P
ON V.PayRun = P.ProjectName
Where Convert(float,V.Qty) <> 0 OR V.Code = 'Comment'

Delete From VitalInvoiceImport
GO