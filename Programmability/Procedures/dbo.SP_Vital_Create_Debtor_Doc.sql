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

Insert Into DEBTOR_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, SalesRepID, LastUpdated, ProjectID, ETA, DivisionID, Currency, ROE, TaxTypeID, Tax, Memo)
Select Distinct
1,
GetDate(),
GetDate(),
E.EntityId,
@DocType,
@DocStatus,
E.SalesConsID,
GETDATE(),
P.ProjectID,
GetDate(),
L.LookupID,
'R',
1,
ISNULL(TT.TaxTypeID, (Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1)),
ISNULL(TT.TaxPercentage, (Select Top 1 TaxPercentage From AccTaxType where IsDefault = 1)),
'Invoice Import'
From VitalInvoiceImport V
LEft Join Entity E
ON V.AccountNum = E.accountnum
Left Join (Select ProjectNum, MAX(ProjectID) as ProjectID From Projects Where ProjectNum IS NOT NULL Group By ProjectNum) P
ON V.PayRun = P.ProjectNum
Left Join (Select * From Lookup Where Class = 'Divisions') L
ON V.Divisions = L.Value
Left Join AccTaxType TT
ON E.TaxTypeID = TT.TaxTypeID


Insert Into Debtor_Detail (DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, TaxTypeID, Tax, DivisionID, ReportCategoryID, ProjectID)
Select
DM.DocID,
ISNULL(AST.StockID, '-1' + GL.GLCodeID),
ISNULL(AST.StockCode, Convert(varchar,GL.GLCode)),
ISNULL(AST.StockDescription, GL.[GL Name]),
V.QTY,
(Select Top 1 LookupID From Lookup where Class = 'PriceCategory' AND Value LIKE '%Standard%'),
V.Price,
V.Price,
DM.TaxTypeID,
DM.Tax,
DM.DivisionID,
RC.LookupID,
DM.ProjectID
From VitalInvoiceImport V
Left Join (Select
MAX(DocID) as [DocID],
E.accountnum,
P.ProjectID,
P.ProjectNum,
L.Value as [Division],
DM.DivisionID,
DM.TaxTypeID,
DM.Tax
From DEBTOR_MASTER DM
Left Join Lookup L ON DM.DivisionID = L.LookupID
Left Join Projects P ON DM.ProjectID = P.ProjectID
Left Join Entity E ON DM.EntityID = E.EntityID
Where DocType = @DocType AND DocStatus = @DocStatus AND DM.Memo = 'Invoice Import'
Group By E.accountnum, P.ProjectID,P.ProjectNum, L.Value, DM.TaxTypeID, DM.Tax, DM.DivisionID) DM
ON V.AccountNum = DM.accountnum
AND V.Divisions = DM.Division
Left Join AccStock AST
ON V.Code = AST.StockCode
Left Join (Select GLCodeID, GLCode, GLCategoryID, L.VAlue as [GL Name] From AccGLCode GL Left Join Lookup L ON GL.GLCategoryID = L.LookupID) GL
ON V.Code = Convert(varchar,GL.GLCode)
Left Join (Select * From Lookup where Class = 'GLReportCategory') RC
ON V.ReportCat = RC.Value
GO