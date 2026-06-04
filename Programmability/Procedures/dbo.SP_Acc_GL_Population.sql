SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Acc_GL_Population] (@StartDate DateTime, @EndDate DateTime, @DocType varchar(100) = '', @DocID bigint = 0)
AS

--Created by		: Hal Fynn
--Created date		: 2016/10/19 20:47
--Last modified by	: Johan Beukes
--Last modified		: 2026/05/25 10:08
--comment			: Added isnull to taxtypeIDs under GL Adjustment to allow individual line records to pass TaxTypeIDs
/*
DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
DECLARE @DocType as varchar(100) =''
DECLARE @DocID as bigint = 933
Set @EndDate = '2020/09/30'
Set @StartDate = '2000/01/01'
*/


SET NOCOUNT ON
SET ANSI_WARNINGS OFF


DECLARE @Started as datetime = getdate()
DECLARE @SupplierSuspenseGLCodeID as integer
DECLARE @COSonInvoice as bit 

DECLARE @ReceiptIntangibleGoods AS BIT
DECLARE @NonStockReceivingGL AS INT

SET @ReceiptIntangibleGoods = ( SELECT Selected FROM crmSetup WHERE Description = 'GenAccSettings' AND Variable = 'ReceiptIntangibleGoods')
SET @NonStockReceivingGL = (SELECT custValue FROM CRMSetup WHERE Description = 'GenAccSettings' AND Variable = 'NonStockReceivingGL')


SET @SupplierSuspenseGLCodeID = (SELECT  top 1 cast(CustValue as integer) FROM CRMSetup where Variable = 'SupplierSuspenseGLCodeID' AND [Description] =  'Freight' AND (SELECT top 1 Selected FROM CRMSetup where Variable = 'EnableFreight' AND [Description] =  'Freight') = 1)
SET @COSonInvoice =  (SELECT top 1 Selected FROM CRMSetup  where [Description]= 'COS' AND [Variable] = 'COSFromInvoice') 

DECLARE @StandardCostSetting bit = (Select Top 1 Selected From CRMSetup Where Description = 'GenAccSettings' AND Variable = 'CalculateUsingStandardCost')
DECLARE @StandardCostGL int = (Select Top 1 Convert(int,ISNULL(custValue,0)) From CRMSetup where Description = 'GenAccSettings' AND Variable = 'CostDifferenceWithThisGL')

DECLARE @StandardCostGLName varchar(200) = (Select 
												Top 1 L.Value 
											From AccGLCode GL 
											Left Join (SELECT LookupID, upper(Value) as [Value]
														FROM Lookup
														where class like 'JournalType'
														UNION ALL
														SELECT -1, 'ACCOUNTS RECEIVABLE'
														UNION ALL
														SELECT -2, 'OUTPUT VAT CONTROL'
														UNION ALL
														SELECT -3, 'COST OF SALES'
														UNION ALL
														SELECT -4, 'INVENTORY'
														UNION ALL
														SELECT -5, 'INPUT VAT CONTROL'
														UNION ALL
														SELECT -6, 'BANK'
														UNION ALL
														SELECT -8, 'FOREIGN EXCHANGE'
														UNION ALL
														SELECT -9, 'ACCOUNTS PAYABLE'
														UNION ALL
														SELECT -10, 'UN-RECEIVED INVENTORY'
														UNION ALL
														SELECT -11, 'PREPAID EXPENSE'
														UNION ALL
														SELECT -12, 'CAPITAL'
														UNION ALL
														SELECT -13, 'INVENTORY ADJUSTMENT'
														UNION ALL
														SELECT -14, 'CAPITAL INPUT VAT CONTROL'
														UNION ALL
														SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'
														UNION ALL
														SELECT -16, 'DISCOUNT ALLOWED'
														UNION ALL
														SELECT -17, 'DISCOUNT RECEIVED'  
														UNION ALL
														SELECT -18, 'OPENING BALANCE') L
													ON GL.GLCategoryID = L.LookupID
													Where GL.GLCodeID = @StandardCostGL)

DECLARE @StandardCostGLType varchar(100) = (Select Top 1 GLType From AccGLCode Where GLCodeID = @StandardCostGL)

--Create a temp table of all divisions and their earliest open periods
DECLARE @DivPeriod TABLE
(
[DivisionID] int,
[FromDate] datetime
)
INSERT INTO @DivPeriod (DivisionID, FromDate)
SELECT L.LookupID, isnull(AP.FromDate,'9999/01/01')  
FROM Lookup L
LEFT JOIN (SELECT DivisionID, Min(StartDate) as [FromDate] FROM AccAccountingPeriod WHERE isnull(IsClosed,0) = 0 GROUP BY DivisionID) AP
ON L.LookupID = AP.DivisionID
WHERE L.Class = 'Divisions'

--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Populate open periods in divisions'

IF @DocType = ''
BEGIN
	--Clear out all transactions for all divisions that are not in a closed period so that they can be recalculated
	DELETE FROM AccGL WHERE AccGLID IN (SELECT AccGLID FROM AccGL GL LEFT JOIN @DivPeriod DP ON GL.DivisionID = DP.DivisionID WHERE DP.DivisionID is not null AND GL.DateCompleted >= DP.FromDate)
END
ELSE
BEGIN
	--Clear out a specific transaction that is not in a closed period so that they can be recalculated
	DELETE FROM AccGL WHERE AccGLID IN (SELECT AccGLID FROM AccGL GL LEFT JOIN @DivPeriod DP ON GL.DivisionID = DP.DivisionID WHERE GL.Doc = @DocType AND GL.DocID = @DocID  AND DP.DivisionID is not null AND GL.DateCompleted >= DP.FromDate )
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Clear transactions'


--Create a temp table for all hard-coded GL Groups:
DECLARE @Journal TABLE
(
[LookupID] int,
[Value] varchar(4000)
)
INSERT INTO @Journal ([LookupID], [Value])
SELECT LookupID, upper(Value)
FROM Lookup
where class like 'JournalType'
UNION ALL
SELECT -1, 'ACCOUNTS RECEIVABLE'
UNION ALL
SELECT -2, 'OUTPUT VAT CONTROL'
UNION ALL
SELECT -3, 'COST OF SALES'
UNION ALL
SELECT -4, 'INVENTORY'
UNION ALL
SELECT -5, 'INPUT VAT CONTROL'
UNION ALL
SELECT -6, 'BANK'
UNION ALL
SELECT -8, 'FOREIGN EXCHANGE'
UNION ALL
SELECT -9, 'ACCOUNTS PAYABLE'
UNION ALL
SELECT -10, 'UN-RECEIVED INVENTORY'
UNION ALL
SELECT -11, 'PREPAID EXPENSE'
UNION ALL
SELECT -12, 'CAPITAL'
UNION ALL
SELECT -13, 'INVENTORY ADJUSTMENT'
UNION ALL
SELECT -14, 'CAPITAL INPUT VAT CONTROL'
UNION ALL
SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'
UNION ALL
SELECT -16, 'DISCOUNT ALLOWED'
UNION ALL
SELECT -17, 'DISCOUNT RECEIVED'  
UNION ALL
SELECT -18, 'OPENING BALANCE'

--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Populate journals'

--*******************************************************************************************************************************************
--Invoices***********************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Invoice', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (
		
		--Invoice Completed : Debit A.R.
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		isnull(DD.DivisionID,DM.DivisionID) as [DivisionID],
		'Invoice' as [Doc],'ACCOUNTS RECEIVABLE' as [GL],'ASSET' as [Type],
		'Sales to: ' + Upper([Company] ) as [Description],
		PriceEx * qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(DD.Tax,0) / 100 + 1)   as [Dr], null as [Cr],
		PriceEx * qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(DD.Tax,0) / 100 + 1) / isnull(ROE,1)  as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], -1 as [JournalID], null as [ReportCategoryID],DM.Memo as [Notes], DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		DD.TaxTypeID as [TaxTypeID], 1 as [isOutputTax], 0 as [isTax], DM.EntityID, null as [JobDepartmentID]
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo,Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) <> 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Invoice Completed : Credit Income
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Invoice' as [Doc],
		upper(L.Value) as [GL],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then 'ASSET' ELSE 'INCOME' END as [Type],
		'Sales to: ' + Upper([Company] ) as [Description],
		null as [Dr], (PriceEx * Qty) + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))  as [Cr],
		null as [ForeignDr], ((PriceEx * Qty) + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))  )/ isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID,
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then null else DD.ReportCategoryID END,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Invoice Completed : Credit Direct GL Code
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Invoice' as [Doc],
		upper(L.Value)  as [GL],
		GLType as [Type],
		'Sales to: ' + Upper([Company]) as [Description],
		null as [Dr], (PriceEx * Qty) + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))  as [Cr],
		null as [ForeignDr], ((PriceEx * Qty) + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))) / isnull(DM.ROE,1)  as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.GLCategoryID,
		CASE WHEN GLType not  in ('CAPITAL', 'LIABILITY', 'ASSET') THEN DD.ReportCategoryID ELSE Null END,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID),DD.AssetID,
		CASE WHEN STK.ISTax = 1 THEN DD.TaxTypeID ELSE 0 END as [TaxTypeID], 0 as [isOutputTax], STK.IsTax, DM.Entityid,
		CASE WHEN GLType not  in ('CAPITAL', 'LIABILITY', 'ASSET') THEN DD.JobDepartmentID ELSE Null END
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency,ProjectID FROM DEBTOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON isnull(DD.Stockid,0) = - STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN @Journal L
		ON STK.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Invoice Completed : Debit Discount Allowed Expense
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Invoice' as [Doc],
		UPPER(L.Value) as [GL],
		isnull(upper(GLC.GLType), 'INCOME') as [Type], 'Discount given to: ' + Upper( [Company] ) as [Description],
		PriceEx * Qty * (( isnull(discperc,0))/100.00) as [Dr], null as [Cr],
		(PriceEx * Qty * (( isnull(discperc,0))/100.00)) / isnull(DM.ROE,1) as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], L.LookupID  as [JournalID],DD.ReportCategoryID, DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO, Memo, Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID,IsTangible FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON   - isnull(DD.StockID,0) = GLC.GLCodeID
		LEFT JOIN @Journal L
		ON isnull(STK.JournalID, GLC.GLCategoryID ) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice' AND DocStatus = 'Completed'
		AND round(PriceEx * Qty * (( isnull(discperc,0))/100),8) * isnull(ROE,1) <>0
		AND isnull(ComponentOfLineID,0) = 0
		AND DM.DateCompleted between Divper.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Invoice Completed : Credit VAT Control
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Invoice' as [Doc], LGL.Value as [GL],isnull(GLC.GLType,'LIABILITY') as [Type],
		'Sales to: ' + Upper([Company]) as [Description],
		null as [Dr],
		PriceEx * Qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(DD.TAX,0) / 100) as [Cr],
		null as [ForeignDr],
		(PriceEx * Qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(DD.TAX,0) / 100)) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GLC.GLCategoryID , null, DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID],null as [AssetID],
		DD.TaxTypeID as [TaxTypeID], 1 as [isOutputTax], 1, DM.Entityid, null as [JobDepartmentID]
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocNo,DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo,Memo, Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON isnull(DD.TaxTypeID,0) = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON isnull(TT.OutputGLCodeID,0) = isnull(GLC.GlCodeID,0)
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-2) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) <> 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL
		
		--Invoice Completed : Debit Inventory Cost Of Sales (when setting for COS is on)
		SELECT DM.DateCompleted, DD.DocID, DD.LineID , isnull(DD.DivisionID, DM.DivisionID) as [Divisionid], 'Invoice' as [Doc], upper(L.Value)  as [GL], ISNULL(GLCC.GLType, 'EXPENSE') as [Type], 'Stock awaiting collection/delivery to: ' + Upper(E.Company) as [Description],
		DD.Qty * DD.CostPriceEx as [Dr], Null as [Cr] ,
		(DD.Qty * DD.CostPriceEx) / isnull(DM.ROE,1) as [ForeignDr], Null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID, DD.ReportCategoryID,DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], DD.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN DEBTOR_MASTER DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID, IsTangible FROM AccStock) STK
		ON DD.StockID = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (isnull(DD.DivisionID,DM.DivisionID) = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice'
		AND isnull(STK.IsTangible,0) = 1
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND DM.DocStatus = 'Completed'
		AND @COSonInvoice = 1
		AND @DocID in ( DD.DocID, 0)

		UNION ALL


		--Invoice Completed : Credit Inventory Asset (when setting for COS is on)
		SELECT DM.DateCompleted, DD.DocID, DD.LineID,  isnull(DD.DivisionID, DM.DivisionID) as [Divisionid], 'Invoice' as [Doc], upper(L.Value)  as [GL], ISNULL(GLCC.GLType, 'ASSET') as [Type], 'Stock awaiting collection/delivery to: ' + Upper(E.Company) as [Description],
		Null as [Dr] , DD.Qty * DD.CostPriceEx as [Cr],
		Null as [ForeignDr], (DD.Qty * DD.CostPriceEx) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID, DD.ReportCategoryID,DM.Memo, DD.Comments , isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], DD.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN DEBTOR_MASTER DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID, IsTangible FROM AccStock) STK
		ON DD.StockID = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'ASSET' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (isnull(DD.DivisionID,DM.DivisionID) = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Invoice'
		AND isnull(STK.IsTangible,0) = 1
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @COSonInvoice = 1
		AND @DocID in ( DD.DocID, 0)

		) Invoices
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Invoices'


--*******************************************************************************************************************************************
--Credit Notes*******************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Credit Note', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Credit Note Completed : Credit A.R.
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Credit Note' as [Doc],'ACCOUNTS RECEIVABLE' as [GL],'ASSET' as [Type],
		'Credited: ' + Upper([Company] ) as [Description],
		null as [Dr], PriceEx * qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(DD.Tax,0) / 100.00 + 1)  as [Cr],
		null as [ForeignDr], (PriceEx * qty * ((100.00 - isnull(discperc,0))/100.00)  * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(DD.Tax,0) / 100.00 + 1)) / isnull(DM.ROE,1)  as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID, DM.ClientPO as [Ref], -1 as [JournalID],  null as [ReportCatID], DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		DD.TaxTypeID as [TaxType], 1 as [IsOutputTax], 0 as [isTax], DM.Entityid, null as [JobDepartmentID]
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocNo,DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ClientPO,Memo,ROE,Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN Lookup L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE  DM.DocType = 'Credit Note' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) <> 0
		AND DM.DateCompleted between divper.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Credit Note Completed : Debit Income
		SELECT DM.DateCompleted,DD.DocID, DD.Lineid,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Credit Note' as [Doc],
		upper(L.Value)  as [GL],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then 'ASSET' ELSE 'INCOME' END as [Type],
		'Credited: ' + Upper( [Company] ) as [Description],
		PriceEx * qty  + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))  as [Dr] ,null as [Cr],
		(PriceEx * qty  + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))) / isnull(DM.ROE,1) as [ForeignDr] ,null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID,
		CASE WHEN isnull(STK.BalanceSheetOnly,0) = 1 THEN null ELSE DD.ReportCategoryID END,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0,0, 0 as [isTax], DM.Entityid, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID,DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ClientPO,Memo,ROE,Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal L
		ON STK.JournalID= L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Credit Note' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Credit Note Completed : Debit Direct GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Credit Note' as [Doc],
		upper(L.Value) as [GL],
		STK.GLType as [Type],
		'Credited: ' + Upper( [Company] ) as [Description],
		(PriceEx * Qty) + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100)) as [Dr] ,null as [Cr],
		((PriceEx * Qty) + (PriceEx * Qty * ((100.00 - isnull(discperc,0))/100.00) * (isnull(DD.HandlingFeePerc,0) / 100))) / isnull(DM.ROE,1)  as [ForeignDr] ,null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.GLCategoryID,
		CASE WHEN STK.GLType not  in ('CAPITAL', 'LIABILITY', 'ASSET') THEN DD.ReportCategoryID ELSE Null END,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		CASE WHEN STK.ISTax = 1 THEN DD.TaxTypeID ELSE 0 END as [TaxTypeID],0, STK.IsTax, DM.EntityID,
		CASE WHEN STK.GLType not  in ('CAPITAL', 'LIABILITY', 'ASSET') THEN DD.JobDepartmentID ELSE Null END
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID,DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ClientPO,Memo,ROE, Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON DD.Stockid =  - STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal L
		ON STK.GLCategoryID= L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Credit Note' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Credit Note Completed : Credit Discount Allowed Expense
		SELECT  DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Credit Note' as [Doc],
		upper(L.Value) as [GL],
		isnull(upper(GLC.GLTYPE), 'INCOME') as [Type], 'Discount credited from: ' + Upper( [Company]) as [Description],
		null as [Dr],PriceEx * Qty * (( isnull(discperc,0))/100) as [Cr],
		null as [ForeignDr], (PriceEx * Qty * (( isnull(discperc,0))/100)) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], L.LookupID as [JournalID],DD.ReportCategoryID, DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO, Memo, Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID,IsTangible FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON DD.StockID < 0 AND - DD.StockID = GLC.GLCodeID
		LEFT JOIN @Journal  L
		ON isnull(STK.JournalID, GLC.GLCategoryID ) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Credit Note' AND DocStatus = 'Completed'
		AND round(PriceEx * Qty * (( isnull(discperc,0))/100),8) * isnull(ROE,1) <>0
		AND isnull(ComponentOfLineID,0) = 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Credit Note Completed : Dr. VAT Control
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Credit Note' as [Doc], LGL.Value as [GL],isnull(GLC.GLType,'LIABILITY') as [Type],
		'Credited: ' + Upper( [Company] ) as [Description],
		PriceEx * Qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(Tax,0) /100) as [Dr], null as [Cr],
		(PriceEx * Qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.HandlingFeePerc,0) / 100 + 1) * (isnull(Tax,0) /100)) / isnull(DM.ROE,1) as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref],  GLC.GLCategoryID , null,DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID],null as [AssetID],
		DD.TaxTypeID as [TaxTypeID], 1 as [isOutputTax],1, DM.Entityid, Null as [JobDepartmentID]
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocNo,DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo,Memo, Currency, ProjectID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON DD.TaxTypeID = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON TT.OutputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-2) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Credit Note' AND DocStatus = 'Completed'
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) <> 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Credit Note Completed : Debit Cost Of Sales
		SELECT SC.AdjustDate, Sc.DocID, SC.LineID, Sc.DivisionID, 'Credit Note' AS [Doc], upper(L.Value)  as [GL], 'COST OF SALES' as [Type], 'Credited: ' + Upper( [Company]) as [Description],
		null as [Dr],SCV.LastUnitPrice * AdjustQty   as [Cr],
		null as [ForeignDr] , (SCV.LastUnitPrice *LastUnitPrice) / isnull(DM.ROE,1)  as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref], STK.JournalID, SC.ReportCategoryID, DM.Memo, DD.Comments, SC.ProjectID, null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, SC.JobDepartmentID
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments FROM DEBTOR_DETAIL ) DD
		ON SC.DocID = DD.DocID and SC.LineID = DD.LineID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID= L.LookupID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON SC.ReportCategoryID = RC.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType = 'Credit Note'
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in ( SC.DocID, 0)

		UNION ALL

		--Credit Note Completed : Credit Inventory
		SELECT SC.AdjustDate, Sc.DocID, SC.LineID, Sc.DivisionID, 'Credit Note' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Credited: ' + Upper([Company] ) as [Description],
		SCV.LastUnitPrice * AdjustQty   as [Dr], null as [Cr],
		(SCV.LastUnitPrice *LastUnitPrice) / isnull(DM.ROE,1)  as [ForeignDr], null as [ForeignCR],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref],STK.JournalID, null, DM.Memo, DD.Comments, SC.ProjectID as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation ) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments FROM DEBTOR_DETAIL ) DD
		ON SC.DocID = DD.DocID and SC.LineID = DD.LineID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal  L
		ON STK.JournalID= L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType = 'Credit Note'
		AND SC.AdjustDate between divPer.FromDate and @EndDate
		AND @DocID in ( SC.DocID, 0)
		
		) CreditNotes
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Credit Notes'

--*******************************************************************************************************************************************
--Supplier Invoices**************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Supplier Invoice', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Supplier Invoice Completed : Credit A.P.
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],'ACCOUNTS PAYABLE' as [GL],'LIABILITY' as [Type],
		'Purchases from: ' + Upper([Company]) as [Description],
		null as [Dr],
		PriceEx * qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.Tax,0) /100 + 1) * isnull(ROE,1) as [Cr],
		null as [ForeignDr],
		PriceEx * qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.Tax,0) /100 + 1) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], -9 as [JournalID], null as [ReportCategoryID],DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		DD.TaxTypeID, 0 as [isOutputTax],0 as [IsTax], DM.EntityID, null as [JobDepartmentID]
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo, Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock  Where 1 = (case when @ReceiptIntangibleGoods = 1 then IsTangible else 1 end )) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		

		UNION ALL

		--Supplier Invoice Completed : Debit VAT Control
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],LGL.Value as [GL],isnull(GLC.GLType,'ASSET') as [Type],'Purchases from: ' + Upper(E.Company) as [Description],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * (isnull(DD.TAX,0) /100) * isnull(ROE,1) as [Dr],
		null as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * (isnull(DD.TAX,0) /100) as [ForeignDr],
		null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GLC.GLCategoryID as [JournalID],Null,DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		DD.TaxTypeID, 0 as [IsOutputTax],1 as [IsTax], DM.EntityID, null
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON isnull(DD.TaxTypeID,0) = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON isnull(TT.InputGLCodeID,0) = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-5) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Supplier Invoice Completed-InTangible Items : Debit Expenses : With Receipt setting turned off
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],upper(L.Value)  as [GL],
		CASE
			WHEN isnull(STK.BalanceSheetOnly,0)  = 1 THEN 'LIABILITY'
		ELSE
			CASE 
				WHEN GL.ExpenseExists > 0 THEN 'EXPENSE' 
			ELSE 'COST OF SALES' 
			END
		END as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Dr],Null as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  as [ForeignDr],Null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID as [JournalID],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then null ELSE DD.ReportCategoryID END ,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN @Journal L  
		On isnull(STK.JournalID,0) = L.LookupID
		LEFT JOIN (	SELECT  GLCategoryID,DivisionID, sum(CASE WHEN GLType = 'EXPENSE' THEN 1 ELSE 0 END) as [ExpenseExists], sum(CASE WHEN GLType = 'COST OF SALES' THEN 1 ELSE 0 END) as [COSExists]
					FROM AccGLCode
					WHERE GLType in ('EXPENSE', 'COST OF SALES')
					GROUP BY GLCategoryID,DivisionID ) GL
		ON isnull(STK.JournalID,0) = GL.GLCategoryID AND (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND STK.IsTangible = 0
		AND isnull(DD.StockID,0) > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND (ISNULL(@ReceiptIntangibleGoods,0) = 0 OR ISNULL(DM.PreviousDocId,0) = 0)

		UNION ALL

		--Supplier Invoice Completed-InTangible Items : Debit Expenses : With Receipt setting turned On
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],upper(L.Value)  as [GL],
		GL.GLType as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Dr],Null as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  as [ForeignDr],Null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GL.GLCategoryID as [JournalID],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then null ELSE DD.ReportCategoryID END ,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN (	SELECT  *
					FROM AccGLCode
					WHERE GLCodeID = @NonStockReceivingGL) GL
		ON (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
		LEFT JOIN @Journal L  
		On isnull(GL.GLCategoryID,0) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND STK.IsTangible = 0
		AND isnull(DD.StockID,0) > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND (ISNULL(@ReceiptIntangibleGoods,0) = 1 AND ISNULL(DM.PreviousDocID,0) <> 0)

		UNION ALL

		--Supplier Invoice Completed-InTangible Items : Debit Direct GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],upper(L.Value)  as [GL],
		STK.GLType as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		CASE WHEN PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) > 0 THEN
			PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1)
		ELSE
			null
		END as [Dr],
		CASE WHEN PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) < 0 THEN
			- PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1)
		ELSE
			null
		END as [Cr],
		CASE WHEN PriceEx * Qty * ((100 - isnull(discperc,0)) /100) > 0 THEN
			PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  
		ELSE
			null
		END as [ForeignDr],
		CASE WHEN PriceEx * Qty * ((100 - isnull(discperc,0)) /100) < 0 THEN
			- PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  
		ELSE
			null
		END as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.GLCategoryID as [JournalID],
		CASE WHEN STK.GLType NOT IN ('CAPITAL','LIABILITY', 'ASSET') THEN  DD.ReportCategoryID ELSE null END,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		CASE WHEN STK.ISTax = 1 THEN DD.TaxTypeID ELSE 0 END as [TaxTypeID], 0 as [isOutputTax], STK.IsTax, DM.EntityID,
		CASE WHEN STK.GLType NOT IN ('CAPITAL','LIABILITY', 'ASSET') THEN  DD.JobDepartmentID ELSE null END
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON  - isnull(DD.Stockid,0) = STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN @Journal L  On STK.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND isnull(DD.StockID,0) < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND (ISNULL(@ReceiptIntangibleGoods,0) = 0 OR ISNULL(DM.PreviousDocID,0) = 0)

		UNION ALL

		--Supplier Invoice Completed-Tangible Items : Debit Unreceived Inventory Asset or Supplier Suspense account
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],upper(L.Value) as [GL],GLC.GLType  as [Type],
		'Un-received inventory from: ' + upper(E.Company)  as [Description],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Dr],Null as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) as [ForeignDr],Null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GLC.GLCategoryID  as [JournalID],null,DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax],0, DM.EntityID, Null
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID,DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO, Memo, Currency, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID,IsTangible FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON CASE WHEN isnull(DD.ShippingDocID,0) = 0 AND @SupplierSuspenseGLCodeID <> 0 THEN @SupplierSuspenseGLCodeID ELSE ( SELECT Top 1 GLCodeID FROM AccGLCode WHERE GLCategoryID = -10 AND GLType = 'ASSET') END  = GLC.GLCodeID
		LEFT JOIN @Journal  L  
		On isnull(GLC.GLCategoryID,0) = L.LookupID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND isnull(STK.IsTangible,0) = 1
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

				UNION ALL

		--Receipt Intagible Setting turned On : Credit Intangible Receipt GL Diret GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Invoice' as [Doc],upper(L.Value)  as [GL],
		GL.GLType as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Dr],NULL as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  as [ForeignDr],NULL as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GL.GLCategoryID as [JournalID],
		DD.ReportCategoryID,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON isnull(DD.Stockid,0) = - STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN (	SELECT  GLCategoryID,DivisionID, GLType
					FROM AccGLCode
					Where GLCodeID = @NonStockReceivingGL) GL
		ON (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
				LEFT JOIN @Journal L  
		On isnull(GL.GLCategoryID,0) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Invoice' AND DocStatus = 'Completed'
		AND isnull(DD.StockID,0) < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND (ISNULL(@ReceiptIntangibleGoods,0) = 1 AND ISNULL(DM.PreviousDocID,0) <> 0)

		) SupplierInvoices
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Supplier Invoices'


--*******************************************************************************************************************************************
--Supplier Credit Notes**********************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Supplier Credit Note', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Credit Note Completed : Debit A.P.
		SELECT DM.DateCompleted,DD.DocID, DD.LineId,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Credit Note' as [Doc],'ACCOUNTS PAYABLE' as [GL],'LIABILITY' as [Type],
		'Credit received from: ' + Upper([Company]) As [Description],
		PriceEx * qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.Tax,0 ) /100 + 1) * isnull(ROE,1) as [Dr],null as [Cr],
		PriceEx * qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.Tax,0 ) /100 + 1)  as [ForeignDr],null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], -9 as [JournalID],null as [ReportCatID], DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		DD.TaxTypeID as [TaxTypeID], 0 as [isOutputTax],0 as [IsTax], DM.EntityID, Null as [JobDepartmentID]
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN @Journal L On STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Credit Note' AND DocStatus = 'Completed'
		AND DD.StockID <> 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Credit Note Completed : Credit Direct GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Credit Note' as [Doc],upper(L.Value) as [GL],
		STK.GLType as [Type],
		'Credit received from: ' + Upper(E.Company) as [Description] ,
		Null as [Dr], PriceEx * Qty  * ((100 - isnull(discperc,0))/100) * isnull(ROE,1) as [Cr],
		Null as [foreignDr], PriceEx * Qty  * ((100 - isnull(discperc,0))/100) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.GLCategoryID as [JournalID],
		CASE WHEN STK.GLType NOT IN ('CAPITAL','LIABILITY', 'ASSET') THEN  DD.ReportCategoryID ELSE null END,
		DM.Memo, DD.Comments,  isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		CASE WHEN STK.ISTax = 1 THEN DD.TaxTypeID ELSE 0 END as [TaxTypeID], 0 as [isOutputTax], Stk.IsTax as [IsTax], DM.EntityID,
		CASE WHEN STK.GLType NOT IN ('CAPITAL','LIABILITY', 'ASSET') THEN  DD.JobDepartmentID ELSE null END
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON  - DD.Stockid = STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal L  
		On STK.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Credit Note' AND DocStatus = 'Completed'
		AND DD.StockID < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Supplier Credit Note Completed : Credit VAT Control
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Credit Note' as [Doc],LGL.Value as [GL],isnull(GLC.GLType, 'ASSET') as [Type],'Credit received from: ' + Upper(e.Company) as [Description],
		null as [Dr], PriceEx * Qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.Tax,0) /100) * isnull(ROE,1) as [Cr],
		null as [ForeignDr], PriceEx * Qty * ((100 - isnull(discperc,0))/100) * (isnull(DD.Tax,0) /100) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GLC.GLCategoryID as [JournalID],null, DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		DD.TaxTypeID , 0, 1 as [IsTax], DM.EntityID, null
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo,Currency,ProjectID FROM CREDITOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON DD.TaxTypeID = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON TT.InputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-5) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Credit Note' AND DocStatus = 'Completed'
		AND DD.StockID <> 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Supplier Credit Note Completed : Credit Expenses
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Credit Note' as [Doc],upper(L.Value)  as [GL],
		CASE
		WHEN isnull(STK.BalanceSheetOnly,0)  = 1 THEN 'LIABILITY'
		ELSE
		CASE WHEN GL.ExpenseExists > 0 THEN 'EXPENSE' ELSE 'COST OF SALES' END
		END as [Type],
		Upper(L.Value) as [Description],
		null as [Dr], PriceEx * Qty  * ((100 - isnull(discperc,0))/100) *  isnull(ROE,1) as [Cr],
		null as [ForeignDr], PriceEx * Qty  * ((100 - isnull(discperc,0))/100) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID as [JournalID],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then null ELSE DD.ReportCategoryID END as [ReportCategoryID],
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN @Journal L 
		On STK.JournalID = L.LookupID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT  GLCategoryID,DivisionID, sum(CASE WHEN GLType = 'EXPENSE' THEN 1 ELSE 0 END) as [ExpenseExists], sum(CASE WHEN GLType = 'COST OF SALES' THEN 1 ELSE 0 END) as [COSExists]
					FROM AccGLCode
					WHERE GLType in ('EXPENSE', 'COST OF SALES')
					GROUP BY GLCategoryID,DivisionID ) GL
		ON STK.JournalID = GL.GLCategoryID AND (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Credit Note' AND DocStatus = 'Completed'
		AND STK.IsTangible = 0
		AND DD.StockID > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Supplier Credit Note Completed-With Tangible Stock Returned : Credit Unreceived Inventory Asset or Supplier Suspense account
		SELECT DM.DateCompleted,DD.DocID,DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Credit Note' as [Doc],upper(L.Value) as [GL], GLC.GLType  as [Type],
		'Credit received from: ' + Upper(e.Company) as [Description],
		null as [Dr],PriceEx * Qty  * ((100 - isnull(discperc,0))/100) *  isnull(ROE,1) as [Cr],
		null as [ForeignDr],PriceEx * Qty  * ((100 - isnull(discperc,0))/100) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GLC.GLCategoryID  as [JournalID],null, DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo,Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID,IsTangible FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON CASE WHEN isnull(DD.ShippingDocID,0) = 0 AND @SupplierSuspenseGLCodeID <> 0 THEN @SupplierSuspenseGLCodeID ELSE ( SELECT Top 1 GLCodeID FROM AccGLCode WHERE GLCategoryID = -10 AND GLType = 'ASSET') END  = GLC.GLCodeID
		LEFT JOIN @Journal L  
		On GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Credit Note' AND DocStatus = 'Completed'
		AND STK.IsTangible = 1
		AND DD.StockID > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--*******************************************************************************************************************************************
		--Supplier Credit Notes with Returned Stock**************************************************************************************************
		--*******************************************************************************************************************************************

		--Supplier Credit Note Saved - With Tangible Stock Returned  : Credit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, SC.DivisionID, 'Supplier Credit Note' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Credit received from: ' +  Upper(E.Company) as [Description],
		null as [Dr],SCV.CalculatedCost  as [Cr],
		null as [ForeignDr] , (SCV.CalculatedCost) / isnull(CM.ROE,1)  as [ForeignCr],
		CM.Currency, CM.ROE,
		SC.StockID,cM.ClientPO as [Ref],STK.JournalID as [JournalID],null, CM.Memo, CD.Comments , SC.ProjectID as [ProjectID] , null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], CM.EntityID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation ) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, Entityid,clientpo,Memo, ROE, Currency, ProjectID FROM CREDITOR_MASTER) CM
		ON SC.DocID = CM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments FROM CREDITOR_DETAIL  ) CD
		ON SC.DocID = CD.DocID and SC.LineID = CD.LineID
		LEFT JOIN (SELECT EntityID, Company FROM Entity)E
		ON CM.EntityID = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L  
		On STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType = 'Supplier Credit Note'
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in ( SC.DocID, 0)

		UNION ALL

		--Supplier Credit Note Saved-With Tangible Stock Returned : Debit Unreceived Inventory Asset or Supplier Suspense account
		SELECT SC.AdjustDate ,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Supplier Credit Note' as [Doc],upper(L.Value) as [GL], GLC.GLType  as [Type],
		'Inventory returned to: ' + Upper(e.Company) as [Description],
		PriceEx * (-SC.Qty)  * ((100 - isnull(discperc,0))/100) *  isnull(ROE,1) as [Dr],null as [Cr],
		PriceEx * (-SC.Qty)  * ((100 - isnull(discperc,0))/100) as [ForeignDr],null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GLC.GLCategoryID  as [JournalID],null, DM.Memo, DD.Comments, SC.ProjectID as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo,Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT * FROM AccStockControl ) SC
		ON DD.LineID = SC.LineID AND DD.docID = SC.DocID AND DM.DocType = SC.DocType
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID,IsTangible FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON CASE WHEN isnull(DD.ShippingDocID,0) = 0  AND @SupplierSuspenseGLCodeID <> 0 THEN  @SupplierSuspenseGLCodeID ELSE ( SELECT Top 1 GLCodeID FROM AccGLCode WHERE GLCategoryID = -10 AND GLType = 'ASSET') END  = GLC.GLCodeID
		LEFT JOIN @Journal L  
		On GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Credit Note' 
		AND STK.IsTangible = 1
		AND SC.StockControlID is not null
		AND DD.StockID > 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)

		UNION ALL

		--Supplier Credit Note Completed-With Tangible Stock Returned : Debit Inventory Adjustment variance account
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, SC.DivisionID, 'Supplier Credit Note' AS [Doc],'INVENTORY ADJUSTMENT' as [GL], 'EXPENSE'  as [Type], 'Variance in value of inventory returned to: ' +  Upper(E.Company) as [Description],
		isnull(CalculatedCost,0) - isnull((PriceEx * (-SC.Qty)  * ((100 - isnull(discperc,0))/100) *  isnull(ROE,1)),0)     as [Dr], null as [Cr],
		((SCV.CalculatedCost ) / isnull(CM.ROE,1)) - isnull((PriceEx * (-SC.Qty)  * ((100 - isnull(discperc,0))/100) *  isnull(ROE,1)),0)   as [ForeignDr], null as [ForeignCr],
		CM.Currency, CM.ROE,
		SC.StockID,cM.ClientPO as [Ref], -13  as [JournalID],null, CM.Memo, DD.Comments, SC.ProjectID   as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], CM.EntityID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation ) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, Entityid,clientpo, Memo, Currency, ROE, DocType FROM CREDITOR_MASTER) CM
		ON SC.DocID = CM.DocID AND SC.DocType = CM.DocType 
		LEFT JOIN (SELECT DocID, LineID, Comments, PriceEx, DiscPerc FROM CREDITOR_DETAIL ) DD
		ON DD.LineID = SC.LineID AND DD.docID = SC.DocID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity)E
		ON CM.EntityID = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType = 'Supplier Credit Note'
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in ( SC.DocID, 0)
		
		)SupplierCreditNotes
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Supplier Credit Notes'

--*******************************************************************************************************************************************
--GL Adjustments*****************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('General Ledger Adjustment', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (
		
		SELECT LAD.AdjustDate as [DateCompleted], LAD.DocID, LAD.LineID, isnull(LAD.DivisionID,0) as [DivisionID], 'General Ledger Adjustment' as [Doc] ,
		upper(LGL.Value)  as [GL], upper(GLC.GLType)  as [Type], 'General Ledger Adjustment' as [Description],
		isnull(Debit,0) as [Dr], isnull(Credit,0)  as [Cr],
		isnull(Debit,0)* isnull(LAM.ROE,1) as [ForeignDr], isnull(Credit,0)* isnull(LAM.ROE,1) as [ForeignCr],
		LAM.Currency, LAM.ROE,
		null as [StockID], LAD.Notes as [Ref], GLC.GLCategoryID as [JournalId],
		LAD.ReportCategoryID as [ReportCategoryID],
		LAM.TransNotes, LAD.Notes, 
		LAD.ProjectID, LAD.AssetID,  
		ISNULL(LAD.TaxTypeID,LAM.TaxTypeID)  as [TaxTypeID], 
		CASE WHEN GLC.GLCategoryID in (-1,-2) THEN 1 ELSE 0 END  as [isOutputTax], 
		GLC.IsTax, 
		LAD.EntityID,
		LAD.JobDepartmentID as [JobDepartmentID]
		FROM LEDGER_ADJUST_DETAIL LAD
		LEFT JOIN LEDGER_ADJUST_MASTER LAM ON LAD.DocID = LAM.DocID
		LEFT JOIN ACCGLCode GLC ON LAD.GLCodeID = GLC.GLCodeID
		LEFT JOIN @Journal LGL ON GLC.GLCategoryID = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer ON LAD.DivisionID = DivPer.DivisionID
		LEFT JOIN AccTaxType TT ON LAM.TaxTypeID = TT.TaxTypeID 
		WHERE isnull(LAM.IsComplete,0) = 1
		AND AdjustDate between  DivPer.FromDate and @EndDate
		AND @DocID in ( LAD.DocID, 0)

		) LedgerAdjustments
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Ledger Adjustments'

--*******************************************************************************************************************************************
--Opening Balances***************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Opening Balance','')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Opening Balance : Debit A.R., Credit A.P.
		SELECT DM.DateCreated as [DateCompleted],DM.Entityid as [DocID],DM.EntityID as [LineID], dm.[DivisionID], 'Opening Balance' as [Doc],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then 'ACCOUNTS PAYABLE' ELSE 'ACCOUNTS RECEIVABLE' END as [GL],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then 'LIABILITY' ELSE 'ASSET' END as [Type],
		'Opening balance: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 0 then
		-(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0)) * ROE END as [Dr],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then
		(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0)) * ROE END as [Cr],

		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 0 then
		-(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0))  END as [ForeignDr],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then
		(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0))  END as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],Null as [Client PO], Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then -9 ELSE -1 END as [Journalid],null as [ReportCategoryID], null as [Notes], null as [Comments], null as [ProjectID], null as [AssetID],0 as [TaxTypeID],0 as [isOutputTax],0 as [IsTax],DM.EntityID, null as [JobDepartmentID]
		FROM ACCOpeningBalance DM
		LEFT JOIN (SELECT EntityID, Company,IsSupplier FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact],IsSupplier FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE  DM.DateCreated Between DivPer.FromDate and @enddate
		AND @DocID in ( DM.EntityID, 0)

		UNION ALL

		--Opening Balance : Debit Capital, Credit Capital.
		SELECT DM.DateCreated as [DateCompleted],DM.Entityid as [DocID], DM.EntityID as [LineID], dm.[DivisionID], 'Opening Balance' as [Doc],
		'OPENING BALANCE' as [GL],
		'CAPITAL' as [Type],
		'Opening balance: ' + upper(case isnull(DM.UseEC,0) when 0 then E.Company else EC.Contact End)   as [Description],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then
		(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0)) * ROE END as [Dr],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 0 then
		-(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0)) * ROE END as [Cr],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 1 then
		(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0))  END as [ForeignDr],
		Case WHEN (CASE When isnull(DM.UseEC,0) = 1 THEN 0 ELSE isnull(E.Issupplier,0) END) = 0 then
		-(isnull(AmtCurrent,0) + isnull(amt30,0) + isnull(amt60,0) + isnull(amt90,0) + isnull(amt120,0))  END as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],Null as [Client PO],-18 as [Journalid],null,null, null as [Comments], null as [ProjectID], null as [AssetID],0,0,0,DM.EntityID, null
		FROM ACCOpeningBalance DM
		LEFT JOIN (SELECT EntityID, Company,IsSupplier FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact],IsSupplier FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE  DM.DateCreated Between DivPer.FromDate and @enddate
		AND @DocID in ( DM.EntityID, 0)

		) OpeningBalances
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Opening Balances'

--*******************************************************************************************************************************************
--Opening Bank Balances**********************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Bank Account Opening Balance','')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Bank Opening Balances: Debit Bank
		SELECT OBDate, BankAccountID,BankAccountID as [LineID], BNK.DivisionID ,
		'Bank Account Opening Balance' as [Doc], upper(L.Value) as [GL],
		upper(GLC.GLType) as [Type], 'Bank account opening balance' as [Description],
		round(round(Case when ISNULL(OpeningBal,0) >= 0 then abs(ISNULL(OpeningBal,0)) END,3),2) AS [Dr],
		round(round(Case when ISNULL(OpeningBal,0) < 0 then abs(ISNULL(OpeningBal,0)) END,3),2) AS [Cr],
		round(round(Case when ISNULL(OpeningBal,0) >= 0 then abs(ISNULL(OpeningBal,0)) END,3),2) AS [ForeignDr],
		round(round(Case when ISNULL(OpeningBal,0) < 0 then abs(ISNULL(OpeningBal,0)) END,3),2) AS [ForeignCr],
		(SELECT Top 1 Currency FROM ExchangeRates where isDefault =1 ) as [Currency], 1 as [ROE],
		Null as [Stockid], null as [Ref], GLC.GLCategoryID as [JournalID],null as [ReportCatID],null as [Notes],null as [Comments],
		Null as [ProjectID],
		Null as [AssetID],0 as [TaxTypeID],0 as [IsOutputTax], GLC.IsTax, null as [EntityID], null as [JobDepartmentID]
		FROM AccBankAccount BNK
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON BNK.GLCodeID = GLC.GLCodeID
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON BNK.DivisionID = DivPer.DivisionID
		WHERE OBDate between DivPer.FromDate and @EndDate
		AND @DocID in ( BNK.BankAccountID, 0)

		UNION ALL

		--Bank Opening Balances: Credit Capital
		SELECT OBDate, BankAccountID,BankAccountID as [LineID], BNK.DivisionID,
		'Bank Account Opening Balance' as [Doc], 'OPENING BALANCE' as [GL],
		'CAPITAL' as [Type], L.Value as [Description],
		Case when ISNULL(OpeningBal,0) < 0 then abs(ISNULL(OpeningBal,0)) END AS [Dr],
		Case when ISNULL(OpeningBal,0) >= 0 then ISNULL(OpeningBal,0) END AS [Cr],
		Case when ISNULL(OpeningBal,0) < 0 then abs(ISNULL(OpeningBal,0)) END AS [Dr],
		Case when ISNULL(OpeningBal,0) >= 0 then ISNULL(OpeningBal,0) END AS [Cr],
		(SELECT Top 1 Currency FROM ExchangeRates where isDefault =1 ), 1,
		Null as [Stockid], null as [Ref], -18 as [JournalID] ,null,null,null,
		Null as [ProjectID],null,0,0, GLC.IsTax,null,null
		FROM AccBankAccount BNK
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON -18 = GLC.GLCodeID
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON BNK.DivisionID = DivPer.DivisionID
		WHERE OBDate between DivPer.FromDate and @EndDate
		AND @DocID in ( BNK.BankAccountID, 0)

		) OpeningBankBalances
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Opening Bank Balances'


--*******************************************************************************************************************************************
--Cash Transactions**************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Bank Journal', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Cash Transaction Completed : Debit/Credit Bank line-by-line
		SELECT CTD.DatePaid as [DateCompleted],CTD.DocID, CTD.LineID, isnull(CTD.DivisionID,0) as [Divisionid], 'Bank Journal' as [Doc], UPPER(L.Value) as [GL], upper(GLC.GLTYPE)  as [Type], 'Cash Transaction' as [Description],
		CASE WHEN TotalIncl < 0 THEN abs(TotalIncl) * isnull(CTM.ROE,1) ELSE 0 END as [Dr],
		CASE WHEN TotalIncl > 0 THEN abs(TotalIncl) * isnull(CTM.ROE,1) ELSE 0 END as [Cr],
		CASE WHEN TotalIncl < 0 THEN abs(TotalIncl) ELSE 0 END as [ForeignDr],
		CASE WHEN TotalIncl > 0 THEN abs(TotalIncl) ELSE 0 END as [ForeignCr],
		CTM.Currency, CTM.ROE,
		null as [stockid], RefNo, GLC.GLCategoryID as [JournalID], null as [ReportCategoryID], CTD.Notes, CTD.RefNo as [Comments], 
		CTD.ProjectID, null as [AssetID],CTD.TaxTypeID,case when  TotalIncl >= 0 THEN 0 ELSE  1 END as [IsOutputTax], 0 as [IsTax],CTD.EntityID, null as [JobDepartmentID]
		FROM CASH_TRANSACTION_DETAIL CTD
		LEFT JOIN CASH_TRANSACTION_MASTER CTM
		ON CTD.DocID = CTM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName,OBDate,GLCodeID  FROM ACCBankAccount) BNK
		ON CTM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT GLCodeID, DivisionID,GLCategoryID, IsTax, GLType  FROM AccGLCode ) GLC
		ON BNK.GLCodeId = GLC.GLCodeID
		LEFT JOIN (SELECT GLCodeID, DivisionID,GLCategoryID  FROM AccGLCode ) GLC2
		ON CTD.GLCodeId = GLC2.GLCodeID
		LEFT JOIN @Journal L 
		On GLC.GLCategoryID = L.LookupID  
		LEFT JOIN @DivPeriod DivPer
		ON CTD.DivisionID = DivPer.DivisionID
		WHERE isnull(CTM.IsComplete,0)= 1
		and ISNULL(CTM.SingleTransaction,0) = 0
		AND GLC2.GLCategoryID NOT IN (-1,-9)
		AND CTD.DatePaid >= ISNULL(Obdate,'1900/01/01')
		AND CTD.DatePaid between DivPer.FromDate and @EndDate
		AND @DocID in ( CTD.DocID, 0)

		UNION ALL

		---Cash Transaction Completed : Debit/Credit Bank all lines combined
		SELECT max(CTD.DatePaid),CTD.DocID, max(CTD.LineID), max(isnull(CTD.DivisionID,0)) as [Divisionid], 'Bank Journal' as [Doc], UPPER(L.Value) as [GL], upper(GLC.GLTYPE) as [Type], 'Cash Transaction' as [Description],
		sum(CASE WHEN TotalIncl < 0 THEN abs(TotalIncl) * isnull(CTM.ROE,1) ELSE 0 END) as [Dr],
		sum(CASE WHEN TotalIncl > 0 THEN abs(TotalIncl) * isnull(CTM.ROE,1) ELSE 0 END) as [Cr],
		sum(CASE WHEN TotalIncl < 0 THEN abs(TotalIncl)  ELSE 0 END) as [ForeignDr],
		sum(CASE WHEN TotalIncl > 0 THEN abs(TotalIncl)  ELSE 0 END) as [ForeignCr],
		CTM.Currency, CTM.ROE,
		null as [stockid], max(isnull(RefNo,'')), GLC.GLCategoryID as [JournalID], null as [ReportCategoryID], max(CTD.Notes), max(isnull(RefNo,'')) as [Comments],
		CTD.ProjectID, null as [AssetID],CTD.TaxTypeID,case when  TotalIncl >= 0 THEN 0 ELSE  1 END as [IsOutputTax], 0 as [IsTax],CTD.EntityID, Null as [JobDepartmentID]
		FROM CASH_TRANSACTION_DETAIL CTD
		LEFT JOIN CASH_TRANSACTION_MASTER CTM
		ON CTD.DocID = CTM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName,OBDate,GLCodeID  FROM ACCBankAccount) BNK
		ON CTM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT GLCodeID, DivisionID ,GLCategoryID, IsTax, GLType  FROM AccGLCode ) GLC
		ON BNK.GLCodeId = GLC.GLCodeID
		LEFT JOIN (SELECT GLCodeID, DivisionID,GLCategoryID  FROM AccGLCode ) GLC2
		ON CTD.GLCodeId = GLC2.GLCodeID
		LEFT JOIN @Journal L 
		On GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON CTD.DivisionID = DivPer.DivisionID
		WHERE isnull(CTM.IsComplete,0)= 1
		and ISNULL(CTM.SingleTransaction,0) = 1
		AND GLC2.GLCategoryID NOT IN (-1,-9)
		AND CTD.DatePaid between DivPer.FromDate and @EndDate
		AND @DocID in ( CTD.DocID, 0)
		Group by CTD.DocID , L.Value ,GLC.GLCategoryID, CTD.ProjectID, CTM.Currency, CTM.ROE, CTD.TaxTypeID,case when  TotalIncl >= 0 THEN 0 ELSE  1 END,CTD.EntityID, CTD.ReportCategoryID,upper(GLC.GLTYPE)

		UNION ALL

		--Cash Transaction Completed : Debit/Credit Contra GL)
		SELECT CTD.DatePaid,CTD.DocID, CTD.LineID, isnull(CTD.DivisionID,0), 'Bank Journal' as [Doc],
		upper(L.Value)  as [GL], GLC.GLType as [Type], 'Cash Transaction' as [Description],
		CASE WHEN TotalIncl > 0 THEN round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END * isnull(CTM.ROE,1) as [Dr],
		CASE WHEN TotalIncl < 0 THEN round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END * isnull(CTM.ROE,1) as [Cr],
		CASE WHEN TotalIncl > 0 THEN round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END as [ForeignDr],
		CASE WHEN TotalIncl < 0 THEN round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END as [ForeignCr],
		CTM.Currency, CTM.ROE,
		null as [stockid], RefNo, L.LookupID as [JournalID],
		CASE WHEN GLC.GLType NOT IN ('ASSET', 'LIABILITY', 'CAPITAL') THEN CTD.ReportCategoryID ELSE null END,
		Notes, CTD.RefNo ,CTD.ProjectID, CTD.AssetID,
		CASE WHEN GLC.IsTax = 1 THEN CTD.TaxTypeID ELSE 0 END,
		case when GLC.IsTax = 1 AND  TotalIncl < 0 THEN 1 ELSE  0 END as [IsOutputTax],
		GLC.IsTax as [IsTax],CTD.EntityID,
		CASE WHEN GLC.GLType NOT IN ('ASSET', 'LIABILITY', 'CAPITAL') THEN CTD.JobDepartmentID ELSE null END
		FROM CASH_TRANSACTION_DETAIL CTD
		LEFT JOIN CASH_TRANSACTION_MASTER CTM
		ON CTD.DocID = CTM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON CTM.BankAccountID = BNK.BankAccountID
		LEFT JOIN AccGLCode GLC ON CTD.GLCodeID = GLC.GLCodeID
		LEFT JOIN @Journal  L 
		On GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON CTD.DivisionID = DivPer.DivisionID
		WHERE isnull(CTM.IsComplete,0)= 1
		AND GLC.GLCategoryID NOT IN (-1,-9)
		AND CTD.DatePaid between DivPer.FromDate and @EndDate
		AND @DocID in ( CTD.DocID, 0)

		UNION ALL

		--Cash Transaction Completed : Debit VAT Control GL
		SELECT CTD.DatePaid,CTD.DocID, CTD.LineID, ISNULL(CTD.DivisionID,0), 'Bank Journal' as [Doc], LGL.Value as [GL], isnull(GLC.GLType,'LIABILITY') as [Type], 'Bank Journal'  as [Description],
		null as [Dr],
		CASE WHEN TotalIncl < 0 THEN abs(TotalIncl) - round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END * isnull(CTM.ROE,1) as [Cr],
		null as [ForeignDr],
		CASE WHEN TotalIncl < 0 THEN abs(TotalIncl) - round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END as [ForeignCr],
		CTM.Currency, CTM.ROE,
		null as [stockid], RefNo, GLC.GLCategoryID as [JournalID], null  AS [ReportCategoryID], CTD.Notes, CTD.RefNo,
		CTD.ProjectID, null as [AssetID],
		CTD.TaxTypeID,1 , 1,CTD.EntityID, null
		FROM CASH_TRANSACTION_DETAIL CTD
		LEFT JOIN CASH_TRANSACTION_MASTER CTM
		ON CTD.DocID = CTM.DocID
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON CTD.TaxTypeID = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON TT.OutputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-2) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON CTD.DivisionID = DivPer.DivisionID
		WHERE isnull(CTM.IsComplete,0)= 1
		AND isnull(totalincl,0) < 0
		AND GLC.GLCategoryID NOT IN (-1,-9)
		AND CTD.DatePaid between DivPer.FromDate and @EndDate
		AND @DocID in ( CTD.DocID, 0)

		UNION ALL

		--Cash Transaction Completed : Credit VAT Control GL
		SELECT CTD.DatePaid,CTD.DocID, CTD.LineID, ISNULL(CTD.DivisionID,0), 'Bank Journal' as [Doc], lgl.value as [GL], isnull(GLC.GLType,'ASSET') as [Type],'Bank Journal' as [Description],
		CASE WHEN TotalIncl > 0 THEN abs(TotalIncl) - round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END * isnull(CTM.ROE,1) as [Dr],
		null as [Cr],
		CASE WHEN TotalIncl > 0 THEN abs(TotalIncl) - round(abs(TotalIncl) / (isnull(VatPerc,0) /100 + 1),2) ELSE 0 END as [ForeignDr],
		null as [ForeignCr],
		CTM.Currency, CTM.ROE,
		null as [stockid], RefNo,GLC.GLCategoryID as [JournalID], NULL AS [ReportCategoryID], CTD.Notes,CTD.RefNo,
		CTD.ProjectID, null as [AssetID],
		CTD.TaxTypeID, 0,1,CTD.EntityID, null
		FROM CASH_TRANSACTION_DETAIL CTD
		LEFT JOIN CASH_TRANSACTION_MASTER CTM
		ON CTD.DocID = CTM.DocID
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON CTD.TaxTypeID = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON TT.InputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-5) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON CTD.DivisionID = DivPer.DivisionID
		WHERE isnull(CTM.IsComplete,0)= 1
		AND isnull(totalincl,0) > 0
		AND GLC.GLCategoryID NOT IN (-1,-9)
		AND CTD.DatePaid between DivPer.FromDate and @EndDate
		AND @DocID in ( CTD.DocID, 0)

		) CashTransactions
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Cash Transactions'


--*******************************************************************************************************************************************
--Payment Receipts***************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Payment Receipt', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (
		--Allocated Payment Receipt : Debit Bank
		SELECT Dm.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID, DM.DivisionID, 'Payment Receipt' as [Doc], upper(L.Value) as [GL], upper(GLC.GLTYPE) as [Type],'Payment Received' as [Description] ,
		round(round((PaymentPortion * isnull(DM.ROE,1)),3),2)  as [Dr], null as [Cr],
		round(round((PaymentPortion),3),2)  as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], GLC.GLCategoryID, Null as [ReportCatID],DM.Memo, DM.ClientPO , Null as [ProjectID], Null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null as [JobDeparmentID]
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientPO,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName, OBdate,GLCodeID FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON BNK.GLCodeID = GLC.GLCodeID
		LEFT JOIN @Journal  L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID > 0
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		---Allocated Payment Receipt : Credit Accounts receivable
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID , DM.DivisionID, 'Payment Receipt' as [Doc], 'ACCOUNTS RECEIVABLE' as [GL], 'ASSET' as [Type],
		'Payment received from: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		null as [Dr],round(round((PaymentPortion * isnull(DM2.ROE,1)),3),2) as [Cr],
		null as [ForeignDr],round(round((PaymentPortion ),3),2) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], -1,Null, DM.Memo, DM.ClientPO , DM2.ProjectID  as [ProjectID], Null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo,Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,ProjectID FROM DEBTOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >0
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		---Allocated Payment Receipt with discount : Credit Accounts receivable
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID, DM.DivisionID, 'Payment Receipt' as [Doc], 'ACCOUNTS RECEIVABLE' as [GL], 'ASSET' as [Type],
		'Discount Allowed: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		null as [Dr],round(round((SettlementDiscount * isnull(DM2.ROE,1)),3),2) as [Cr],
		null as [ForeignDr],round(round((SettlementDiscount),3),2) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], -1,Null, DM.Memo, DM.ClientPO, DM2.[ProjectID], Null as [AssetID],
		TT.TaxTypeID  as [TaxTypeID],
		1 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo,Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, ProjectID, TaxTypeID  FROM DEBTOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON (DM2.TaxTypeID = TT.TaxTypeID OR (DM2.TaxTypeID is null AND TT.IsDefault = 1 ))
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >-2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Payment Receipt with discount : Debit Discount Allowed
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID, DM.DivisionID, 'Payment Receipt' as [Doc], 'DISCOUNT ALLOWED' as [GL], 'EXPENSE' as [Type],
		'Discount Allowed: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		round(round(((SettlementDiscount / (1 + isnull(DM2.Tax, TT.TaxPercentage)/100)  ) * isnull(DM2.ROE,1)),3),2) as [Dr],null as [Cr],
		round(round(((SettlementDiscount / (1 + isnull(DM2.Tax, TT.TaxPercentage)/100)) ),3),2) as [ForeignDr],null as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], -16,[ReportCategoryID], DM.Memo, DM.ClientPO , DM2.ProjectID, Null as [AssetID],
		0 as [TaxTypeID], 
		0 as [isOutputTax], 0 as [isTax], DM.EntityID,Null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,Tax AS [Tax],ProjectID, TaxTypeID   FROM DEBTOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		LEFT JOIN (SELECT Top 1 cast(custValue as int) as [ReportCategoryID] FROM CRMSetup WHERE Description = 'GenAccSettings' AND Variable = 'SettlementDiscRepCat' ) RC
		ON 1= 1
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON (isnull(DM2.TaxTypeID,0) = isnull(TT.TaxTypeID,0) OR (DM2.TaxTypeID is null AND TT.IsDefault = 1 ))
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >-2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Payment Receipt with discount : Debit VAT Control GL
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID, DM.DivisionID, 'Payment Receipt' as [Doc], UPPER(LGL.Value) as [GL], upper(isnull(GLC.GLType,'LIABILITY'))  as [Type],
		'Discount Allowed: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		round(round(( (SettlementDiscount - SettlementDiscount / (1+isnull(DM2.Tax, TT.TaxPercentage)/100)) * isnull(DM2.ROE,1)),3),2) as [Dr],null as [Cr],
		round(round(((SettlementDiscount - SettlementDiscount / (1+isnull(DM2.Tax, TT.TaxPercentage) /100)) ),3),2) as [ForeignDr],null as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], GLC.GLCategoryID ,null as [ReportCategoryID], DM.Memo, DM.ClientPO , DM2.[ProjectID], Null as [AssetID],
		TT.TaxTypeID  as [TaxTypeID], 
		1 as [isOutputTax], 1 as [isTax], DM.EntityID,Null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, Tax AS [Tax], TaxTypeID, ProjectID   FROM DEBTOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON (isnull(DM2.TaxTypeID,0) = isnull(TT.TaxTypeID,0) OR (DM2.TaxTypeID is null AND TT.IsDefault = 1 ))
		LEFT JOIN AccGLCode GLC
		ON TT.OutputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-2) = LGL.LookupID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >-2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Payment Receipt : Debit/Credit ForeEx Profit/Loss
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID, DM.DivisionID, 'Payment Receipt' as [Doc], 'FOREIGN EXCHANGE' as [GL],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) <= 0 then 'EXPENSE' ELSE 'OTHER INCOME' END  as [Type],
		'Payment received from: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		round(round(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) <= 0 then -1 * ((PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1))) END,3),2) as [Dr],
		round(round(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) >= 0 then (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) END,3),2) as [Cr],
		round(round(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) <= 0 then -1 * ((PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1))) END / isnull(DM.ROE,1) ,3),2) as [ForeignDr],
		round(round(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) >= 0 then (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) END / isnull(DM.ROE,1),3),2) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref],-8,null, DM.Memo, DM.ClientPO , DM2.ProjectID  as [ProjectID], Null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, Null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, ProjectID FROM DEBTOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >0
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Un-Allocated Payment Receipt : Debit Bank
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID , DM.DivisionID, 'Payment Receipt' as [Doc],  upper(L.Value) as [GL], upper(GLC.GLTYPE) as [Type],'Payment Received' as [Description] ,
		round(round((PaymentPortion * isnull(DM.ROE,1)),3),2)  as [Dr], null as [Cr],
		round(round((PaymentPortion),3),2)  as [ForeignDr], null as [ForeignCr],
		DM.Currency,DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], GLC.GLCategoryID,null, DM.Memo, DM.ClientPO, Null as [ProjectID], Null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName,OBDate,GLCodeID  FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON BNK.GLCodeID = GLC.GLCodeID
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN (SELECT DocID, DateCompleted FROM DEBTOR_MASTER) DMU
		ON DP.InvoiceDocID = DMU.docid
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID = -2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND (isnull(DMU.DateCompleted,'2200/01/01')) > DM.DateCompleted
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Un-Allocated Payment Receipt : Credit Accounts Receivable
		SELECT DM.Datecompleted, DM.DocID, DP.DEBTOR_PAYMENTID , DM.DivisionID, 'Payment Receipt' as [Doc], 'ACCOUNTS RECEIVABLE' as [GL], 'ASSET' as [Type],
		'Payment received from: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		null as [Dr], round(round((PaymentPortion * isnull(DM.ROE,1)),3),2)  as [Cr],
		null as [ForeignDr], round(round((PaymentPortion ),3),2)  as [ForeignCr],
		DM.Currency,DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], -1,null, DM.Memo, DM.ClientPO , DM2.ProjectID  as [ProjectID], Null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, ProjectID FROM DEBTOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT DocID, DateCompleted FROM DEBTOR_MASTER) DMU
		ON DP.InvoiceDocID = DMU.docid
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND DM.Datecompleted Between DivPer.FromDate and @enddate
		AND InvoiceDocID = -2
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL 

		--Opening Balance Payment Receipt : Debit Bank
		SELECT DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID as [LineID], DM.DivisionID, 'Payment Receipt' as [Doc], upper(L.Value) as [GL], upper(GLC.GLTYPE) as [Type],'Payment Receipt' as [Description] ,
		(PaymentPortion * isnull(DM.ROE,1))  as [Dr], null as [Cr],
		(PaymentPortion )  as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID], DM.ClientPO, GLC.GLCategoryID as [JournalID],null, DM.Memo, DM.ClientPO as [Comments], null as [ProjectID], null as [AssetID],0,0, 0,DM.EntityID, null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,ClientPO, Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName,OBDate,GLCodeID  FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON BNK.GLCodeID = GLC.GLCodeID
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID = -1
		AND DM.DateCompleted Between ISNULL(CASE WHEN obdate < DivPer.FromDate THEN DivPer.FromDate ELSE OBDate END,'1900/01/01') and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		---Opening Balance Payment Receipt : Credit A.R.
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID as [LineID], DM.DivisionID, 'Payment Receipt' as [Doc], 'ACCOUNTS RECEIVABLE' as [GL], 'ASSET' as [Type],
		'Payment received from: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		null as [Dr],(PaymentPortion * isnull(DM2.ROE,1)) as [Cr],
		null as [ForeignDr],(PaymentPortion ) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID], DM.ClientPO, -1 as [JournalID],null, DM.Memo, DM.ClientPO as [Comments], null as [ProjectID], null as [AssetID],0,0,0,DM.EntityID,null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo, Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT Entityid, UseEC, ROE, DivisionID FROM AccOpeningBalance) DM2
		ON DM.Entityid = DM2.Entityid AND isnull(DM.UseEc,0) = isnull(DM2.UseEC,0) AND DM.DivisionID = DM2.DivisionID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID = -1
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Opening Balance Payment Receipt : Dr/Cr. ForeEx Profit/Loss
		SELECT DM.DateCompleted, PaymentDocID, DP.DEBTOR_PAYMENTID as [LineID], DM.DivisionID, 'Payment Receipt' as [Doc], 'FOREIGN EXCHANGE' as [GL],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) <= 0 then 'EXPENSE' ELSE 'OTHER INCOME' END  as [Type],
		'Payment received from: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) <= 0 then -1 * ((PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1))) END as [Dr],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) >= 0 then (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) END as [Cr],
		(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) <= 0 then -1 * ((PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1))) END) / isnull(DM.ROE,1) as [ForeignDr],
		(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) >= 0 then (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,1)) END) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID], DM.ClientPO, -8 as [JournalID],null, DM.Memo, DM.ClientPO, null as [ProjectID], null as [AssetID],0,0,0,DM.EntityID, Null
		FROM DEBTOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM DEBTOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT Entityid, UseEC, ROE, DivisionID FROM AccOpeningBalance) DM2
		ON DM.Entityid = DM2.Entityid AND isnull(DM.UseEc,0) = isnull(DM2.UseEC,0) AND DM.DivisionID = DM2.DivisionID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Payment Receipt'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID = -1
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		) PaymentReceipts
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Payment Receipts'

 
--*******************************************************************************************************************************************
--Supplier Payment***************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Supplier Payment', '')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Allocated Supplier Payment: Credit Bank
		SELECT DateCompleted, PaymentDocID, DP.CREDITOR_PAYMENTID, DM.DivisionID, 'Supplier Payment' as [Doc],  upper(L.Value) as [GL], upper(GLC.GLTYPE) as [Type], 'Payment Made' as [Description] ,
		null as [Dr], (PaymentPortion * isnull(DM.ROE,1))  as [Cr],
		null as [ForeignDr], (PaymentPortion )  as [ForeignCr],
		DM.Currency, DM.ROE,
		Null as [StockID],DM.ClientPO as [Ref], GLC.GLCategoryID as [JournalID],null as [ReportCatID], DM.Memo, DM.ClientPO , Null as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null as [JobDeptID]
		FROM CREDITOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM CREDITOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT BankAccountID, AccName,OBDate,GLCodeID  FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN AccGLCode GLC
		ON BNK.GlCodeID = GLC.GLCodeID
		LEFT JOIN @Journal  L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Payment'
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Supplier Payment: Debit Accounts Payable
		SELECT DM.DateCompleted, PaymentDocID, DP.CREDITOR_PAYMENTID , DM.DivisionID, 'Supplier Payment' as [Doc], 'ACCOUNTS PAYABLE' as [GL], 'LIABILITY' as [Type],
		'Paid: ' + Upper([Company]) as [Description],
		(isnull(PaymentPortion,0)  * isnull(DM2.ROE,isnull(DM.ROE,1))) as [Dr], Null as [Cr],
		(isnull(PaymentPortion,0)) as [ForeignDr], Null as [ForeignCr],
		DM.Currency, DM.ROE,
		Null as [stockid],DM.ClientPO as [Ref], -9 as [JournalID],null, DM.Memo, DM.ClientPO , DM2.[ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null
		FROM CREDITOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,Clientpo,Memo, Currency FROM CREDITOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, ProjectID FROM CREDITOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Payment'
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Supplier Payment : Debit/Credit ForeEx Profit/Loss
		SELECT DM.DateCompleted, PaymentDocID, DP.CREDITOR_PAYMENTID, DM.DivisionID, 'Supplier Payment' as [Doc], 'FOREIGN EXCHANGE' as [GL],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) <= 0 then 'OTHER INCOME' ELSE 'EXPENSE' END  as [Type],
		'Paid: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) >= 0 then (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) END as [Dr],
		CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) <= 0 then -1 * ((PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1)))) END as [Cr],
		(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) >= 0 then (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) END)/ isnull(DM.ROE,1) as [ForeignDr],
		(CASE WHEN (PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1))) <= 0 then -1 * ((PaymentPortion * isnull(DM.ROE,1)) - (PaymentPortion * isnull(DM2.ROE,isnull(DM.ROE,1)))) END) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [Stockid],DM.ClientPO as [Ref], -8 as [JournalID],null,DM.Memo, DM.ClientPO , DM2.[ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null
		FROM CREDITOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,ClientPO,Memo, Currency FROM CREDITOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, ProjectID FROM CREDITOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Supplier Payment'
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		---Allocated Supplier Payment with discount : Debit Accounts Payable
		SELECT DM.DateCompleted, PaymentDocID, DP.CREDITOR_PAYMENTID, DM.DivisionID, 'Supplier Payment' as [Doc], 'ACCOUNTS PAYABLE' as [GL], 'LIABILITY' as [Type],
		'Discount Received: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		round(round((SettlementDiscount * isnull(DM2.ROE,1)),3),2) as [Dr],null as [Cr],
		round(round((SettlementDiscount),3),2) as [ForeignDr],null as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], -9,Null, DM.Memo, DM.ClientPO , isnull(discproj.ProjectID, DM2.ProjectID) , Null as [AssetID],
		DM2.TaxTypeID  as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null
		FROM CREDITOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo,Currency FROM CREDITOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, ProjectID,TaxTypeID  FROM CREDITOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		LEFT JOIN (	SELECT Max(ProjectID) as [ProjectID], DivID 
					FROM Projects P
					RIGHT JOIN (SELECT Top 1 * FROM CRMSetup Where [Variable] = 'SettlementDiscProjCode' AND isnull(custValue,'') <> '' ) DiscProj
					ON ProjectNum Like Discproj.custValue 
					GROUP BY  DivID  
					) DiscProj
		ON DM.DivisionID = DiscProj.DivID 
		WHERE DM.DocType = 'Supplier Payment'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >-2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Supplier Payment with discount : Credit Discount Received
		SELECT DM.DateCompleted, PaymentDocID, DP.CREDITOR_PAYMENTID, DM.DivisionID, 'Supplier Payment' as [Doc], 'DISCOUNT RECEIVED' as [GL], 'OTHER INCOME' as [Type],
		'Discount Received: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		null as [Dr],round(round(((isnull(SettlementDiscount,0) /DM2.Tax) * isnull(DM2.ROE,1)),3),2) as [Cr],
		null as [ForeignDr],round(round(((isnull(SettlementDiscount,0) /DM2.tax) ),3),2) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], -17,RC.ReportCategoryID , DM.Memo, DM.ClientPO , isnull(DiscProj.[ProjectID], DM2.ProjectID), Null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, null
		FROM CREDITOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM CREDITOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, (ISNULL(Tax,0) /100  +1) as [Tax],TaxTypeID, ProjectID FROM CREDITOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		LEFT JOIN (SELECT Top 1 cast(custValue as int) as [ReportCategoryID] FROM CRMSetup WHERE Description = 'GenAccSettings' AND Variable = 'SettlementDiscRepCat' ) RC
		ON 1= 1
		LEFT JOIN (	SELECT Max(ProjectID) as [ProjectID], DivID 
					FROM Projects P
					RIGHT JOIN (SELECT Top 1 * FROM CRMSetup Where [Variable] = 'SettlementDiscProjCode' AND isnull(custValue,'') <> '' ) DiscProj
					ON ProjectNum Like Discproj.custValue 
					GROUP BY  DivID  
					) DiscProj
		ON DM.DivisionID = DiscProj.DivID 
		WHERE DM.DocType = 'Supplier Payment'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID >-2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		UNION ALL

		--Allocated Supplier Payment with discount : Credit VAT Control GL
		SELECT DM.DateCompleted, PaymentDocID, DP.CREDITOR_PAYMENTID, DM.DivisionID, 'Supplier Payment' as [Doc], UPPER(LGL.Value) as [GL], upper(GLC.GLType)  as [Type],
		'Discount Received: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		null as [Dr],round(round(( (SettlementDiscount - SettlementDiscount / DM2.Tax) * isnull(DM2.ROE,1)),3),2) as [Cr],
		null as [ForeignDr],round(round(((SettlementDiscount - SettlementDiscount /DM2.Tax) ),3),2) as [ForeignCr],
		DM.Currency, DM.ROE,
		null as [StockID],DM.ClientPO as [Ref], GLC.GLCategoryID ,null as [ReportCategoryID], DM.Memo, DM.ClientPO , isnull(discproj.ProjectID,  dm2.[ProjectID]), Null as [AssetID],
		DM2.TaxTypeID  as [TaxTypeID], 0 as [isOutputTax], 1 as [isTax], DM.EntityID,Null
		FROM CREDITOR_PAYMENT DP
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE,clientpo,Memo, Currency FROM CREDITOR_MASTER) DM
		ON DP.PaymentDocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,BankAccountID,ROE, (isnull(Tax,0) / 100 +1) AS [Tax], TaxTypeID, ProjectID    FROM CREDITOR_MASTER) DM2
		ON DP.InvoiceDocID = DM2.DocID
		LEFT JOIN (SELECT BankAccountID, AccName FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON DM2.TaxTypeID = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON TT.InputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-5) = LGL.LookupID
		LEFT JOIN (	SELECT Max(ProjectID) as [ProjectID], DivID 
					FROM Projects P
					RIGHT JOIN (SELECT Top 1 * FROM CRMSetup Where [Variable] = 'SettlementDiscProjCode' AND isnull(custValue,'') <> '' ) DiscProj
					ON ProjectNum Like Discproj.custValue 
					GROUP BY  DivID  
					) DiscProj
		ON DM.DivisionID = DiscProj.DivID 
		WHERE DM.DocType = 'Supplier Payment'
		AND DM.DocStatus = 'Completed'
		AND InvoiceDocID > -2
		AND DM.DateCompleted Between DivPer.FromDate and @enddate
		AND @DocID in ( DP.PaymentDocID, 0)

		) SupplierPayments
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Supplier Payments'




--*******************************************************************************************************************************************
--Expenditure Purchases**********************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ('Purchase','')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Expenditure Purchase: Debit Contra Account
		SELECT DM.DateCompleted, DM.DocID, DM.DocID as [LineID], DM.DivisionID, DM.DocType,
		Upper(L.VALUE) [GL],
		CASE WHEN DM.StockID < 0 THEN GLC.GLType ELSE  CASE WHEN isnull(STK.IsTangible,0) = 1 then 'ASSET' ELSE 'EXPENSE' END END as [Type],
		'Purchases from ' + DM.SupplierName as [Description],
		isnull(Qty,0) * isnull(CostPriceEx,0) * isnull(ROE,1) as [Dr], null as [Cr],
		isnull(Qty,0) * isnull(CostPriceEx,0)  as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		DM.StockID, DM.Memo,  L.LookupID ,  
		CASE WHEN isnull(STK.IsTangible,0) = 0 AND GLC.GLType Not in ('CAPITAL','LIABILITY', 'ASSET') THEN DM.ReportCategoryID ELSE null END as [ReportCategoryID],
		Memo as [Notes], DM.Comments,
		DM.[Projectid],
		DM.[AssetID],
		DM.TaxTypeID, 0 as [IsOutputTax], GLC.IsTax, DM.ClientID,
		CASE WHEN isnull(STK.IsTangible,0) = 0 AND GLC.GLType Not in ('CAPITAL','LIABILITY', 'ASSET') THEN DM.JobDepartmentID ELSE null END as [JobDepartmentID]
		FROM EXPENDITURE_MASTER DM
		LEFT JOIN (SELECT StockID, IsTangible, JournalID FROM AccStock) STK
		ON DM.StockID = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON ABS(DM.StockID) = GLC.GLCodeID AND DM.StockID < 0
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DM.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal  L
		ON (STK.JournalID = L.LookupID AND DM.StockID > 0 ) OR (GLC.GLCategoryID = L.LookupID AND DM.StockID < 0)
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Purchase'
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate AND @EndDate
		AND @DocID in (DM.DocID, 0)

		UNION ALL

		--Expenditure Purchase: Credit Bank Account
		SELECT DM.DateCompleted, DM.DocID, DM.DocID, DM.DivisionID, DM.DocType,
		upper(LGL.Value) as [GL],upper(GLC.GLTYPE) as [Type],
		'Purchases from ' + DM.SupplierName,
		null as [Dr],  isnull(Qty,0) * isnull(CostPriceEx,0) * isnull(ROE,1) * (isnull(DM.TAX,0) /100 + 1) as [Cr],
		null as [ForeignDr],  isnull(Qty,0) * isnull(CostPriceEx,0) * (isnull(DM.TAX,0) /100 + 1) as [ForeignCr],
		DM.Currency,DM.ROE,
		DM.StockID, DM.Memo,GLC.GLCategoryID, null, Memo, DM.Comments, null as [ProjectID], null as [AssetID],0,0, GLC.IsTax, DM.ClientID, null
		FROM EXPENDITURE_MASTER DM
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DM.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT BankAccountID, AccName,OBDate,GLCodeID  FROM ACCBankAccount) BNK
		ON DM.BankAccountID = BNK.BankAccountID
		LEFT JOIN ACCGlCode GLC
		ON BNK.GLCodeID = GLC.GLCodeID
		LEFT JOIN (SELECT LookupID, Value FROM Lookup where class like 'JournalType') LGL
		ON GLC.GLCategoryID = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Purchase'
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate AND @EndDate
		AND @DocID in (DM.DocID, 0)

		UNION ALL

		--Expenditure Purchase: Debit VAT Control
		SELECT DM.DateCompleted, DM.DocID, DM.DocID, DM.DivisionID, DM.DocType,
		LGL.Value as [GL], isnull(GLC.GLType,'ASSET') as [Type],
		'Purchases from ' + DM.SupplierName,  
		isnull(Qty,0) * isnull(CostPriceEx,0) * isnull(ROE,1) * (isnull(DM.TAX,0) /100 )  as [Dr], null as [Cr],
		isnull(Qty,0) * isnull(CostPriceEx,0) * (isnull(DM.TAX,0) /100 )  as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		DM.StockID, DM.Memo, GLC.GLCategoryID as [JournalID],null, Memo, DM.Comments , DM.[ProjectID], DM.[AssetID],
		DM.TaxTypeID, 0 as [isOutputTax],1, DM.ClientID,null
		FROM EXPENDITURE_MASTER DM
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DM.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT * FROM AccTaxType) TT
		ON DM.TaxTypeID = TT.TaxTypeID
		LEFT JOIN AccGLCode GLC
		ON TT.InputGLCodeID = GLC.GlCodeID
		LEFT JOIN @Journal LGL 
		ON isnull(GLC.GLCategoryID,-2) = LGL.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType = 'Purchase'
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate AND @EndDate
		AND @DocID in (DM.DocID, 0)

		) ExpenditurePurchases
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Expenditure Purchases'


--*******************************************************************************************************************************************
--Stock Disbursements************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Stock Disbursement','')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (
 
		--Disbursement Completed : Debit Cost Of Sales/Expense or Override GL Code
		SELECT SC.AdjustDate, SC.DocID, SC.LineId, SC.DivisionID,'Stock Disbursement' AS [Doc],
		upper(L.Value)  as [GL],
		isnull(GL.GLType, 'EXPENSE') as [Type],
		'Stock disbursed: ' + DM.StockCode + ' - '  +  DM.StockDescription as [Description],
		SCV.CalculatedCost as [Dr], Null as [Cr],
		SCV.CalculatedCost as [ForeignDr], Null as [ForeignCr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1) as [Currency],1 as [ROE],
		SC.StockID,DM.ClientPO as [Ref],
		isnull(GL.GlCategoryID,STK.JournalID) as [JournalID],
		CASE WHEN isnull(GL.GLType, 'EXPENSE') in ('ASSET', 'LIABILITY', 'CAPITAL') THEN Null ELSE SC.ReportCategoryID END as [ReportCategoryID],
		DM.Memo, DM.Comments , DM.ProjectID, DM.AssetID, 0 as [TaxTypeID],0 as [IsOutputTax], GL.IsTax, DM.ClientID,
		CASE WHEN isnull(GL.GLType, 'EXPENSE') in ('ASSET', 'LIABILITY', 'CAPITAL') THEN Null ELSE SC.JobDepartmentID END as [JobDeaprtmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, ClientPO, Memo, ProjectID, AssetID,OverrideGLCodeID, StockCode, StockDescription,ClientID,Comments FROM EXPENDITURE_MASTER) DM
		ON SC.DocID = DM.DocID AND SC.DocType= DM.DocType
		LEFT JOIN (SELECT * FROM AccGLcode) GL
		ON DM.OverrideGLCodeID = GL.GLCodeID
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON SC.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal  L
		ON isnull(GL.GLCategoryID, STK.JournalID) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType = 'Stock Disbursement'
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)
		
		UNION ALL

		--Disbursement Completed : Credit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Stock Disbursement' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type],
		'Stock disbursed: ' + DM.StockCode + ' - '  +  DM.StockDescription as [Description],
		Null as [Dr],SCV.CalculatedCost as [Cr],
		Null as [ForeignDr],SCV.CalculatedCost as [ForeignCr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1),1 as [Currency],
		SC.StockID,DM.ClientPO as [Ref],  STK.JournalID,null, DM.Memo, DM.Comments , DM.ProjectID  as [ProjectID], DM.AssetID as [AssetID],0,0,0, DM.ClientID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, ROE,ClientPO,Memo, ProjectID, StockCode, StockDescription, ClientID, Comments, AssetID FROM EXPENDITURE_MASTER) DM
		ON SC.DocID = DM.DocID AND SC.Doctype = DM.DocType
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType = 'Stock Disbursement'
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)

		) StockDisbursements
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Stock Disbursements'



--*******************************************************************************************************************************************
--Stock Transfers****************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Stock Transfer','')
BEGIN
		
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Stock Transfer Completed : Credit Inventory (From)
		SELECT SC.AdjustDate, SC.DocID, SC.LineID , llcf.LinkedTo, 'Stock Transfer' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock transferred from '+ llcf.value +' to '+ llct.value +'.' as [Description],
		Null as [Dr],SCV.CalculatedCost as [Cr],
		Null as [ForeignDr], SCV.CalculatedCost / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref],  STK.JournalID,null as [ReportCatID], DM.Memo, DM.Comments , SC.ProjectID  as [ProjectID],DM.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.ClientID, null as [JobDeptID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, ClientID,DivisionID,ROE,ClientPO,Memo, Currency,AssetID,FromContainerID,ToContainerID , Comments  FROM EXPENDITURE_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN LinkLookup LLCF
		ON DM.FromContainerID = LLCF.LinkLookupID
		LEFT JOIN LinkLookup LLCT
		ON DM.ToContainerID = LLCT.LinkLookupID
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON LLCF.LinkedTo = DivPer.DivisionID
		WHERE SC.DocType in ('Stock Transfer')
		AND isnull(SC.Qty,0) < 0
		--AND LLCF.LinkedTo <> llct.LinkedTo
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)

		UNION ALL

		--Stock Transfer Completed : Debit Inventory Adjustment (From)
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, llcf.LinkedTo, 'Stock Transfer' AS [Doc], 'INVENTORY ADJUSTMENT' as [GL], 'ASSET' as [Type],  'Stock in transit from ' + llcf.value +' to '+ llct.value +'.' as [Description],
		SCV.CalculatedCost as [Dr],Null as [Cr],
		SCV.CalculatedCost / isnull(DM.ROE,1) as [ForeignDr], Null as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref],  -13 as [JournalID],null, DM.Memo, DM.Comments, SC.ProjectID as [ProjectID],DM.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.ClientID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, ClientID,DivisionID,ROE,ClientPO,Memo, Currency,AssetID,FromContainerID,ToContainerID, Comments   FROM EXPENDITURE_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN LinkLookup LLCF
		ON DM.FromContainerID = LLCF.LinkLookupID
		LEFT JOIN LinkLookup LLCT
		ON DM.ToContainerID = LLCT.LinkLookupID
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON LLCF.LinkedTo = DivPer.DivisionID
		WHERE SC.DocType in ('Stock Transfer')
		AND isnull(SC.Qty,0) < 0
		--AND LLCF.LinkedTo <> llct.LinkedTo
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)

		UNION ALL

		--Stock Transfer Completed : Debit Inventory (To)
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, llct.LinkedTo, 'Stock Transfer' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock transferred from '+ llcf.value +' to '+ llct.value +'.' as [Description],
		SCV.LastUnitPrice * AdjustQty  as [Dr],null as [Cr],
		(SCV.LastUnitPrice * AdjustQty ) / isnull(DM.ROE,1) as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref],  STK.JournalID,null, DM.Memo, DM.Comments, SC.ProjectID  as [ProjectID],DM.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.ClientID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, ClientID,DivisionID,ROE,ClientPO,Memo, Currency,AssetID,FromContainerID,ToContainerID , Comments  FROM EXPENDITURE_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN LinkLookup LLCF
		ON DM.FromContainerID = LLCF.LinkLookupID
		LEFT JOIN LinkLookup LLCT
		ON DM.ToContainerID = LLCT.LinkLookupID
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON LLCT.LinkedTo = DivPer.DivisionID
		WHERE SC.DocType in ('Stock Transfer')
		AND isnull(SC.Qty,0) > 0
		--AND LLCF.LinkedTo <> llct.LinkedTo
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)

		UNION ALL

		--Stock Transfer Completed : Credit Inventory Adjustment (To)
		SELECT SC.AdjustDate, SC.DocID,SC.LineID, llct.LinkedTo, 'Stock Transfer' AS [Doc], 'INVENTORY ADJUSTMENT' as [GL], 'ASSET' as [Type],  'Stock in transit from ' + llcf.value +' to '+ llct.value +'.' as [Description],
		null as [Dr],SCV.lastunitprice * AdjustQty as [Cr],
		null as [ForeignDr], (SCV.lastunitprice * AdjustQty ) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref],  -13 as [JournalID],null, DM.Memo,DM.Comments, SC.ProjectID as [ProjectID],DM.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.ClientID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, ClientID,DivisionID,ROE,ClientPO,Memo, Currency,AssetID,FromContainerID,ToContainerID, Comments   FROM EXPENDITURE_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN LinkLookup LLCF
		ON DM.FromContainerID = LLCF.LinkLookupID
		LEFT JOIN LinkLookup LLCT
		ON DM.ToContainerID = LLCT.LinkLookupID
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON LLCT.LinkedTo = DivPer.DivisionID
		WHERE SC.DocType in ('Stock Transfer')
		AND isnull(SC.Qty,0) > 0
		--AND LLCF.LinkedTo <> llct.LinkedTo
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)

		UNION ALL

		--Stock Transfer Completed : Credit Duties and Tax Tariffs
		SELECT DM.DateCompleted , DM.DocID, DM.DocID as [LinedID], llct.LinkedTo, 'Stock Transfer' AS [Doc], upper(L.Value) as [GL], upper(GLC.GLType ) as [Type], 'Stock transferred from '+ llcf.value +' to '+ llct.value +'.' as [Description],
		null as [Dr],(isnull(DTR.DutyValue,0) + isnull(DTR.TaxValue,0)) as [Cr],
		null as [ForeignDr], (isnull(DTR.DutyValue,0) + isnull(DTR.TaxValue,0)) / isnull(DM.ROE,1)  as [ForeignCr],
		DM.Currency, DM.ROE,
		DTR.StockID,DM.ClientPO as [Ref],  GLC.GLCategoryID ,null, DM.Memo, DM.Comments, dm.ProjectID  as [ProjectID],DM.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.ClientID, null
		FROM AccDutyTaxRegister  DTR
		LEFT JOIN (SELECT DocID,Projectid, DocType, DocStatus, DateCompleted, ClientID,DivisionID,ROE,ClientPO,Memo, Currency,AssetID,FromContainerID,ToContainerID,Comments   FROM EXPENDITURE_MASTER) DM
		ON DTR.DocID = DM.DocID AND DTR.DocType = DM.DocType
		LEFT JOIN LinkLookup LLCF
		ON DM.FromContainerID = LLCF.LinkLookupID
		LEFT JOIN LinkLookup LLCT
		ON DM.ToContainerID = LLCT.LinkLookupID
		LEFT JOIN AccDutyTax DT
		ON DTR.DutyTaxID = DT.DutyTaxID
		LEFT JOIN AccGLCode GLC
		ON DT.GLCodeID = GLC.GLCodeID
		LEFT JOIN (SELECT LookupID, Value
		FROM Lookup
		where class like 'JournalType') L
		ON GLC.GLCategoryID  = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON LLCT.LinkedTo = DivPer.DivisionID
		WHERE DTR.DocType in ('Stock Transfer')
		AND (isnull(DTR.DutyValue,0) + isnull(DTR.TaxValue,0)) <> 0
		AND DM.DateCompleted  between DivPer.FromDate and @EndDate
		AND @DocID in (DM.DocID, 0)

		) StockTransfers
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Stock Transfers'



--*******************************************************************************************************************************************
--Stock Takes********************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Stock Take','')
BEGIN

		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Stock Take Shortage : Credit Inventory
		SELECT DM.AdjustDate as [DateCompleted], DM.DocID as [DocID], DM.LineID, DM.DivisionID, 'Stock Take' as [Doc],upper(L.Value) as [GL], 'ASSET' as [Type],
		'Stock take' as [Description],
		CASE WHEN Qty > 0 THEN SCV.LastUnitPrice * AdjustQty ELSE Null END  as [Dr],
		CASE WHEN Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [Cr],
		CASE WHEN Qty > 0 THEN SCV.LastUnitPrice * AdjustQty ELSE Null END as [ForeignDr],
		CASE WHEN Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [ForeignCr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1) as [Currency],1 as [ROE],
		DM.StockID,null as [Ref], L.LookupID as [JournalID],null as [ReportCategoryID],null as [Notes],null as [Comments], null as [ProjectID], null as [AssetID],0 as [TaxTypeID],0 as [IsOutputTax],0 as [IsTax],null as [Entityid], null as [JobDepartmentID]
		FROM ACCStockControl DM
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON DM.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT StockID, JournalID,SoldByToPurchasedByRatio FROM AccStock) STK
		ON DM.Stockid = STK.StockID
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType like 'Stock Take'  
		AND DM.AdjustDate between DivPer.FromDate AND @enddate
		AND @DocID in (DM.DocID, 0)

		UNION ALL

		--Stock Take Shortage : Debit Expense
		SELECT DM.AdjustDate as [DateCompleted], DM.DocID as [DocID], DM.LineID, DM.DivisionID, 'Stock Take' as [Doc], 'INVENTORY ADJUSTMENT' as [GL], 'EXPENSE' as [Type],
		'Stock take' as [Description],
		CASE WHEN Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [Dr],
		CASE WHEN Qty > 0 THEN SCV.LastUnitPrice * AdjustQty ELSE Null END  as [Cr],
		CASE WHEN Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [ForeignDr],
		CASE WHEN Qty > 0 THEN SCV.LastUnitPrice * AdjustQty ELSE Null END as [ForeignCr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1),1 as [ROE],
		DM.StockID,null as [Ref], -13 as [JournalID],DM.ReportCategoryID,null, null as [Comments], null as [ProjectID], null as [AssetID],0,0,0,null, null
		FROM ACCStockControl DM
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON DM.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT StockID, JournalID,SoldByToPurchasedByRatio FROM AccStock) STK
		ON DM.Stockid = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE DM.DocType like 'Stock Take'
		AND DM.AdjustDate between DivPer.FromDate AND @enddate
		AND @DocID in (DM.DocID, 0)

		) StockTakes
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Stock Takes'





--*******************************************************************************************************************************************
--Dispatch Notes*****************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Dispatch Note','')
BEGIN



		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Dispatch Note Completed : Debit Cost Of Sales or Expense without Standard Cost
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, SC.DivisionID, 'Dispatch Note' AS [Doc], upper(L.Value)  as [GL], ISNULL(GLCC.GLType, 'EXPENSE') as [Type], 'Stock dispatched to: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END  as [Dr], Null as [Cr],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END / isnull(DM.ROE,1) as [ForeignDr], Null as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref], STK.JournalID,SC.ReportCategoryID,DM.Memo, DD.Comments, isnull(DD.ProjectID, DM.ProjectID) as [ProjectID], DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, SC.JobDepartmentID
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo, Memo, Currency, ProjectID  FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments, ProjectID, AssetID FROM DEBTOR_DETAIL ) DD
		ON SC.DocID = DD.DocID AND SC.LineID = DD.LineID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (SC.DivisionID = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON SC.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Dispatch Note', 'Invoice')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)
		AND (@StandardCostSetting = 0 OR @StandardCostGL = 0)

		UNION ALL

		
		--Dispatch Note Completed : Debit Cost Of Sales or Expense with Standard Cost
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, SC.DivisionID, 'Dispatch Note' AS [Doc], @StandardCostGLName  as [GL], @StandardCostGLType as [Type], 'Stock dispatched to: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		CASE WHEN DD.CostPriceEx < (CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice END) THEN CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END - DD.CostPriceEx ELSE 0 END as [Dr], 
		CASE WHEN DD.CostPriceEx > (CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice END) THEN DD.CostPriceEx - CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END ELSE 0 END as [Cr],
		CASE WHEN DD.CostPriceEx < (CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice END) THEN CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END - DD.CostPriceEx  ELSE 0 END / isnull(DM.ROE,1) as [ForeignDr], 
		CASE WHEN DD.CostPriceEx > (CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice END) THEN DD.CostPriceEx - CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END ELSE 0 END as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref], STK.JournalID,SC.ReportCategoryID,DM.Memo, DD.Comments, isnull(DD.ProjectID, DM.ProjectID) as [ProjectID], DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, SC.JobDepartmentID
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo, Memo, Currency, ProjectID  FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments, ProjectID, AssetID, CostPriceEx FROM DEBTOR_DETAIL ) DD
		ON SC.DocID = DD.DocID AND SC.LineID = DD.LineID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (SC.DivisionID = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON SC.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Dispatch Note')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)
		AND @StandardCostGL > 0
		AND @StandardCostSetting = 1

		UNION ALL

		--Dispatch Note Completed : Debit Cost Of Sales or Expense with Standard Cost
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, SC.DivisionID, 'Dispatch Note' AS [Doc], upper(L.Value)  as [GL], ISNULL(GLCC.GLType, 'EXPENSE') as [Type], 'Stock dispatched to: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		DD.CostPriceEx  as [Dr], Null as [Cr],
		DD.CostPriceEx / isnull(DM.ROE,1) as [ForeignDr], Null as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref], STK.JournalID,SC.ReportCategoryID,DM.Memo, DD.Comments, isnull(DD.ProjectID, DM.ProjectID) as [ProjectID], DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, SC.JobDepartmentID
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo, Memo, Currency, ProjectID  FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments, ProjectID, AssetID, CostPriceEx FROM DEBTOR_DETAIL ) DD
		ON SC.DocID = DD.DocID AND SC.LineID = DD.LineID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (SC.DivisionID = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON SC.ReportCategoryID = RC.LookupID
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON DM.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Dispatch Note')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)
		AND @StandardCostGL > 0
		AND @StandardCostSetting = 1

		UNION ALL

		--Dispatch Note Completed : Credit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Dispatch Note' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock dispatched to: ' + Upper(CASE isnull(dm.UseEC,0) WHEN 0 then [Company] WHEN 1 THEN Contact END) as [Description],
		Null as [Dr],CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END as [Cr],
		Null as [ForeignDr], CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID,DM.ClientPO as [Ref],  STK.JournalID,null, DM.Memo, DD.Comments, isnull(DD.ProjectID, DM.ProjectID ) as [ProjectID], null as [AssetID] ,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID  FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments, ProjectID, AssetID  FROM DEBTOR_DETAIL ) DD
		ON SC.DocID = DD.DocID AND SC.LineID = DD.LineID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT EntitycontactID, isnull(firstname, '') + ' ' + Isnull(Surname,'') AS [Contact] FROM EntityContact)  EC
		ON DM.Entityid = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Dispatch Note', 'Invoice')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID, 0)

		UNION ALL

		--Dispatch Note Completed : Credit Inventory Cost Of Sales (reversal)  (when setting for COS is on)
		SELECT DM.DateCompleted, DD.DocID, DD.LineID,  isnull(DD.DivisionID, DM.DivisionID) as [Divisionid], 'Dispatch Note' as [Doc], upper(L.Value)  as [GL], ISNULL(GLCC.GLType, 'EXPENSE') as [Type], 'Stock collected/delivered to: ' + Upper(E.Company) as [Description],
		null as [Dr], DD.Qty * DD.CostPriceEx as [Cr] ,
		null as [ForeignDr], (DD.Qty * DD.CostPriceEx) / isnull(DM.ROE,1) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID, DD.ReportCategoryID,DM.Memo, DD.Comments , isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], DD.AssetID as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, DD.JobDepartmentID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN DEBTOR_MASTER DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID, IsTangible FROM AccStock) STK
		ON DD.StockID = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (isnull(DD.DivisionID,DM.DivisionID) = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Dispatch Note'
		AND isnull(STK.IsTangible,0) = 1
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND (SELECT top 1 Selected FROM CRMSetup  where [Description]= 'COS' AND [Variable] = 'COSFromInvoice') = 1
		AND @DocID in (DD.DocID, 0)

		UNION ALL


		--Dispatch Note Completed : Debit Inventory Asset (Reversal)  (when setting for COS is on)
		SELECT DM.DateCompleted, DD.DocID, DD.LineID,  isnull(DD.DivisionID, DM.DivisionID) as [Divisionid], 'Dispatch Note' as [Doc], upper(L.Value)  as [GL], ISNULL(GLCC.GLType, 'ASSET') as [Type], 'Stock collected/delivered to: ' + Upper(E.Company) as [Description],
		DD.Qty * DD.CostPriceEx as [Dr] , null as [Cr],
		(DD.Qty * DD.CostPriceEx) / isnull(DM.ROE,1) as [ForeignDr], null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID, DD.ReportCategoryID,DM.Memo, DD.Comments , isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null
		FROM DEBTOR_DETAIL DD
		LEFT JOIN DEBTOR_MASTER DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid AND isnull(DM.UseEC,0) = 0
		LEFT JOIN (SELECT StockID, JournalID, IsTangible FROM AccStock) STK
		ON DD.StockID = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'ASSET' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (isnull(DD.DivisionID,DM.DivisionID) = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Dispatch Note'
		AND isnull(STK.IsTangible,0) = 1
		AND DM.DocStatus = 'Completed'
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND (SELECT top 1 Selected FROM CRMSetup  where [Description]= 'COS' AND [Variable] = 'COSFromInvoice') = 1
		AND @DocID in (DD.DocID, 0)

		) DispatchNotes
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Dispatch Notes'



--*******************************************************************************************************************************************
--Goods Received Notes***********************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Goods Received Note','')
BEGIN

		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Goods Received Note Completed-Stock Received : Debit Inventory
		SELECT AdjustDate, SCV.DocID, SC.LineID,  SCV.DivisionID, 'Goods Received Note' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Inventory received from: ' + Upper(E.Company) as [Description],
		SCV.LastUnitPrice * SCV.AdjustQty   as [Dr], null as [Cr],
		SCV.LastUnitPrice * SCV.AdjustQty  / isnull(CM.ROE,1)  as [ForeignDr], null as [ForeignCr],
		CM.Currency, CM.ROE,
		SCV.StockID,cM.ClientPO as [Ref], STK.JournalID [JournalID],null as [ReportCatID], CM.Memo, CD.Comments, isnull(CD.ProjectID, CM.ProjectID ) as [ProjectID], null as [AssetID] ,
		0 as [TaxTypeID], 0 as [isOutputTax],0 as [IsTax], CM.EntityID,null as [JobDepartmentID]
		FROM AccStockControlValuation  SCV
		LEFT JOIN (SELECT StockControlID, LineID, DocID, DocType FROM AccStockControl ) SC
		ON SCV.CosID = SC.StockControlID 
		LEFT JOIN (SELECT DocID, EntityID,ClientPO, Memo, Currency, ROE, ProjectID  FROM CREDITOR_MASTER ) CM
		ON SCV.DocID = CM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments, ProjectID, AssetID  FROM CREDITOR_DETAIL) CD
		ON SC.DocID = CD.DocID AND SC.LineID = CD.LineID 
		LEFT JOIN (SELECT Entityid, company FROM Entity ) E
		ON CM.Entityid= E.Entityid
		LEFT JOIN (SELECT StockID, JournalID, IsTangible FROM AccStock) STK
		ON SCV.Stockid = STK.StockID
		LEFT JOIN @Journal  L  
		On STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SCV.DivisionID = DivPer.DivisionID
		WHERE SCV.DocType = 'Goods Received Note'
		AND ISNULL(STK.IsTangible,0) = 1
		AND SCV.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SCV.DocID, 0)

		UNION ALL

		--Goods Received Note Completed-Stock Received : Credit Un-Received Inventory or Supplier suspense account
		SELECT AdjustDate, SCV.DocID, SC.LineID,  SCV.DivisionID, 'Goods Received Note' AS [Doc],upper(L.Value) as [GL], GLC.GLType  as [Type], 'Inventory received from: ' + Upper(E.Company) as [Description],
		null as [Dr], SCV.LastUnitPrice * SCV.AdjustQty    as [Cr],
		null as [ForeignDr], SCV.LastUnitPrice * SCV.AdjustQty  / isnull(CM.ROE,1)  as [ForeignCr],
		CM.Currency, CM.ROE,
		SCV.StockID,cM.ClientPO as [Ref], GLC.GLCategoryID as [JournalID],null as [ReportCatID], CM.Memo, CD.Comments, isnull(CD.ProjectID, CM.ProjectID ) as [ProjectID], null as [AssetID] ,
		0 as [TaxTypeID], 0 as [isOutputTax],0 as [IsTax], CM.EntityID,null as [JobDepartmentID]
		FROM AccStockControlValuation  SCV
		LEFT JOIN (SELECT StockControlID, LineID, DocID, DocType, ShippingContainerID  FROM AccStockControl ) SC
		ON SCV.CosID = SC.StockControlID 
		LEFT JOIN (SELECT DocID, EntityID,ClientPO, Memo, Currency, ROE, ProjectID  FROM CREDITOR_MASTER) CM
		ON SCV.DocID = CM.DocID
		LEFT JOIN (SELECT DocID, LineID, Comments, ProjectID, AssetID  FROM CREDITOR_DETAIL) CD
		ON SC.DocID = CD.DocID AND SC.LineID = CD.LineID 
		LEFT JOIN (SELECT Entityid, company FROM Entity ) E
		ON CM.Entityid= E.Entityid
		LEFT JOIN (SELECT StockID, JournalID, IsTangible FROM AccStock ) STK
		ON SCV.Stockid = STK.StockID
		LEFT JOIN @DivPeriod DivPer
		ON SCV.DivisionID = DivPer.DivisionID
		LEFT JOIN (SELECT * FROM AccGLCode) GLC
		ON CASE WHEN isnull(SC.ShippingContainerID,0) = 0 AND @SupplierSuspenseGLCodeID <> 0 THEN @SupplierSuspenseGLCodeID ELSE ( SELECT Top 1 GLCodeID FROM AccGLCode WHERE GLCategoryID = -10 AND GLType = 'ASSET') END  = GLC.GLCodeID
		LEFT JOIN @Journal  L 
		On GLC.GLCategoryID = L.LookupID
		WHERE SCV.DocType = 'Goods Received Note'
		AND ISNULL(STK.IsTangible,0) = 1
		AND SCV.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SCV.DocID, 0)

		UNION ALL

		--Receipt Intagible Setting turned On : Debit Expense / Cost of Sales Account linked to item
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Goods Received Note' as [Doc],upper(L.Value)  as [GL],
		CASE
			WHEN isnull(STK.BalanceSheetOnly,0)  = 1 THEN 'LIABILITY'
		ELSE
			CASE 
				WHEN GL.ExpenseExists > 0 THEN 'EXPENSE' 
			ELSE 'COST OF SALES' 
			END
		END as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Dr],Null as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  as [ForeignDr],Null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.JournalID as [JournalID],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then null ELSE DD.ReportCategoryID END ,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN @Journal L  
		On isnull(STK.JournalID,0) = L.LookupID
		LEFT JOIN (	SELECT  GLCategoryID,DivisionID, sum(CASE WHEN GLType = 'EXPENSE' THEN 1 ELSE 0 END) as [ExpenseExists], sum(CASE WHEN GLType = 'COST OF SALES' THEN 1 ELSE 0 END) as [COSExists]
					FROM AccGLCode
					WHERE GLType in ('EXPENSE', 'COST OF SALES')
					GROUP BY GLCategoryID,DivisionID ) GL
		ON isnull(STK.JournalID,0) = GL.GLCategoryID AND (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Goods Received Note' AND DocStatus = 'Completed'
		AND STK.IsTangible = 0
		AND isnull(DD.StockID,0) > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND ISNULL(@ReceiptIntangibleGoods,0) = 1

		UNION ALL

		--Receipt Intagible Setting turned On : Credit Intangible Receipt GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Goods Received Note' as [Doc],upper(L.Value)  as [GL],
		GL.GLType as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		NULL as [Dr],PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Cr],
		NULL  as [ForeignDr],PriceEx * Qty * ((100 - isnull(discperc,0)) /100) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GL.GLCategoryID as [JournalID],
		CASE WHEN isnull(STK.BalanceSheetOnly,0)  = 1 then null ELSE DD.ReportCategoryID END ,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly FROM AccStock) STK
		ON isnull(DD.Stockid,0) = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN (	SELECT  GLCategoryID,DivisionID, GLType
					FROM AccGLCode
					Where GLCodeID = @NonStockReceivingGL) GL
		ON (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
				LEFT JOIN @Journal L  
		On isnull(GL.GLCategoryID,0) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Goods Received Note' AND DocStatus = 'Completed'
		AND STK.IsTangible = 0
		AND isnull(DD.StockID,0) > 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND ISNULL(@ReceiptIntangibleGoods,0) = 1

		UNION ALL

		--Receipt Intagible Setting turned On : Debit Direct GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Goods Received Note' as [Doc],
		upper(L.Value)  as [GL],
		GLType as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Dr],Null as [Cr],
		PriceEx * Qty * ((100 - isnull(discperc,0)) /100)  as [ForeignDr],Null as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], STK.GLCategoryID as [JournalID],
		DD.ReportCategoryID,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON isnull(DD.Stockid,0) = - STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN @Journal L
		ON STK.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Goods Received Note' AND DocStatus = 'Completed'
		AND isnull(DD.StockID,0) < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND ISNULL(@ReceiptIntangibleGoods,0) = 1

		UNION ALL

		--Receipt Intagible Setting turned On : Credit Intangible Receipt GL Diret GL
		SELECT DM.DateCompleted,DD.DocID, DD.LineID,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID],
		'Goods Received Note' as [Doc],upper(L.Value)  as [GL],
		GL.GLType as [Type],
		'Purchases from: ' + Upper(E.Company) as [Description] ,
		NULL as [Dr],PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * isnull(ROE,1) as [Cr],
		NULL  as [ForeignDr],PriceEx * Qty * ((100 - isnull(discperc,0)) /100) as [ForeignCr],
		DM.Currency, DM.ROE,
		DD.StockID,DM.ClientPO as [Ref], GL.GLCategoryID as [JournalID],
		DD.ReportCategoryID,
		DM.Memo, DD.Comments, isnull(DD.ProjectID,DM.ProjectID), DD.AssetID,
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [IsTax], DM.EntityID, DD.JobDepartmentID
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,Clientpo,Memo, Currency, ProjectID FROM CREDITOR_MASTER) DM
		ON isnull(DD.DocID,0) = DM.DocID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON isnull(DM.Entityid,0) = E.Entityid 
		LEFT JOIN (SELECT * FROM AccGLCode) STK
		ON isnull(DD.Stockid,0) = - STK.GLCodeID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON isnull(DD.ReportCategoryID,0) = RC.LookupID
		LEFT JOIN (	SELECT  GLCategoryID,DivisionID, GLType
					FROM AccGLCode
					Where GLCodeID = @NonStockReceivingGL) GL
		ON (isnull(DD.DivisionID, DM.DivisionID) = GL.DivisionID OR GL.DivisionID = 0)
				LEFT JOIN @Journal L  
		On isnull(GL.GLCategoryID,0) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON isnull(DD.DivisionID,DM.DivisionID) = DivPer.DivisionID
		WHERE DM.DocType = 'Goods Received Note' AND DocStatus = 'Completed'
		AND isnull(DD.StockID,0) < 0
		AND DM.DateCompleted between DivPer.FromDate and @EndDate
		AND @DocID in ( DD.DocID, 0)
		AND ISNULL(@ReceiptIntangibleGoods,0) = 1

		) GoodsReceivedNotes
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Goods Received Notes'


--*******************************************************************************************************************************************
--Asset Registry*****************************************************************************************************************************
--*******************************************************************************************************************************************

IF @DocType in ( 'Asset Depreciation' ,'')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID], [LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (


		--Asset : Debit Depreciation Expense
		SELECT AD.SchedDate as [DateCompleted],  AssetDetailID, AD.AssetDetailID as [LineID], A.DivisionID, 'Asset Depreciation' as [Doc],upper( L.value) as [GL], ISNULL(GLC.GLType,'EXPENSE') as [Type],
		'Asset Depreciation: ' + isnull(A.SerialNo + ' - ','')   + Stk.StockDescription as [Decription],
		DepExpense * (CASE WHEN DepType = 'Monetary Value Expenditure' THEN isnull(A.depRate,1) /100 ELSE 1 END) as [Dr],
		null as [Cr],
		DepExpense * (CASE WHEN DepType = 'Monetary Value Expenditure' THEN isnull(A.depRate,1) /100 ELSE 1 END) as [ForeignDr],
		null as [ForeignCr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1) as [Currency],1 as [ROE],
		A.StockID as [StockID], null as [Ref], GLC.GLCategoryID as [JournalID],ISNULL(AD.ReportCategoryID,A.ReportCategoryID) as [ReportCategoryID], A.RefNo as [Notes], A.Notes as [Comments],
		null as [ProjectID], A.AssetID,0 as [TaxTypeID],0 as [IsOutputTax],GLC.IsTax,null as [Entityid], A.JobDepartmentID
		FROM AccAssetDetail AD
		LEFT JOIN (SELECT Stockid,AssetID, DivisionID, RefNo, GLCodeID, SerialNo,ReportCategoryID, JobDepartmentID, DepType , depRate, Notes  FROM AccAsset) A
		ON AD.AssetID = A.AssetID
		LEFT JOIN (SELECT StockID, JournalID,StockDescription FROM AccStock) STK
		ON A.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON A.GLCodeID = GLC.GLCodeID
		LEFT JOIN Lookup L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON A.DivisionID = DivPer.DivisionID
		where  AD.SchedDate between  DivPer.FromDate and @EndDate
		AND A.DepType <> 'Monetary Value Expenditure'
		AND @DocID in (AD.AssetDetailID , 0)

		UNION ALL

		--Asset : Dr. Depreciation Expense (where project assigned)
		SELECT AD.SchedDate,  AssetDetailID, AD.AssetDetailID  , A.DivisionID, 'Asset Depreciation' as [Doc],upper( L.value) as [GL], 'EXPENSE' as [Type],
		'Asset Depreciation: ' + isnull(A.SerialNo + ' - ','')   + Stk.StockDescription,
		(isnull(DepExpense,0) /  datediff(d, dateadd(m,-1,AD.SchedDate), AD.SchedDate))
		*
		(DATEDIFF(d, CASE WHEN PA.StartDate <  dateadd(m,-1,AD.SchedDate) THEN  dateadd(m,-1,AD.SchedDate) ELSE PA.StartDate END, CASE WHEN PA.EndDate > AD.SchedDate THEN AD.SchedDate ELSE PA.EndDate END))
		as [Dr],
		null as [Cr],
		(isnull(DepExpense,0) /  datediff(d, dateadd(m,-1,AD.SchedDate), AD.SchedDate))
		*
		(DATEDIFF(d, CASE WHEN PA.StartDate <  dateadd(m,-1,AD.SchedDate) THEN  dateadd(m,-1,AD.SchedDate) ELSE PA.StartDate END, CASE WHEN PA.EndDate > AD.SchedDate THEN AD.SchedDate ELSE PA.EndDate END))
		as [Dr],
		null as [Cr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1),1 as [ROE],
		A.StockID as [StockID], null as [Ref], GLC.GLCategoryID as [JournalID],A.ReportCategoryID, A.RefNo, A.Notes as [Comments],
		PA.ProjectID, A.AssetID,0,0,GLC.IsTax, P.EntityID, A.JobDepartmentID
		FROM AccAssetDetail AD
		LEFT JOIN (SELECT Stockid,AssetID, DivisionID, RefNo, GLCodeID, SerialNo,ReportCategoryID, JobDepartmentID, DepType, Notes FROM AccAsset) A
		ON AD.AssetID = A.AssetID
		LEFT JOIN (SELECT StockID, JournalID,StockDescription FROM AccStock) STK
		ON A.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON A.GLCodeID = GLC.GLCodeID
		LEFT JOIN Lookup L ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN (SELECT * FROM ProjectAsset) PA
		ON AD.AssetID = PA.AssetID
		AND (PA.StartDate between dateadd(m,-1,AD.SchedDate) AND AD.SchedDate
		OR PA.EndDate between dateadd(m,-1,AD.SchedDate) AND AD.SchedDate
		OR (PA.StartDate <= dateadd(m,-1,AD.SchedDate) AND  PA.EndDate >= AD.SchedDate))
		LEFT JOIN (SELECT ProjectID, EntityID FROM Projects) P
		ON PA.ProjectID = P.ProjectID
		LEFT JOIN @DivPeriod DivPer
		ON A.DivisionID = DivPer.DivisionID
		where  
		PA.ProjectID is not null
		AND AD.SchedDate between  DivPer.FromDate and @EndDate
		AND A.DepType <> 'Monetary Value Expenditure'
		AND @DocID in (AD.AssetDetailID , 0)

		UNION ALL

		--Asset : Credit Depreciation Expense (where project assigned)
		SELECT AD.SchedDate,  AssetDetailID, AD.AssetDetailID , A.DivisionID, 'Asset Depreciation' as [Doc],upper( L.value) as [GL], 'EXPENSE' as [Type],
		'Asset Depreciation: ' + isnull(A.SerialNo + ' - ','')   + Stk.StockDescription,
		-(isnull(DepExpense,0) /  datediff(d, dateadd(m,-1,AD.SchedDate), AD.SchedDate))
		*
		(DATEDIFF(d, CASE WHEN PA.StartDate <  dateadd(m,-1,AD.SchedDate) THEN  dateadd(m,-1,AD.SchedDate) ELSE PA.StartDate END, CASE WHEN PA.EndDate > AD.SchedDate THEN AD.SchedDate ELSE PA.EndDate END))
		as [Dr],
		null as [Cr],
		-(isnull(DepExpense,0) /  datediff(d, dateadd(m,-1,AD.SchedDate), AD.SchedDate))
		*
		(DATEDIFF(d, CASE WHEN PA.StartDate <  dateadd(m,-1,AD.SchedDate) THEN  dateadd(m,-1,AD.SchedDate) ELSE PA.StartDate END, CASE WHEN PA.EndDate > AD.SchedDate THEN AD.SchedDate ELSE PA.EndDate END))
		as [Dr],
		null as [Cr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1),1 as [ROE],
		A.StockID as [StockID], null as [Ref], GLC.GLCategoryID as [JournalID],A.ReportCategoryID, A.RefNo, A.Notes as [Comments],
		null as [ProjectID], A.AssetID,0,0,GLC.IsTax, P.EntityID, A.JobDepartmentID
		FROM AccAssetDetail AD
		LEFT JOIN (SELECT Stockid,AssetID, DivisionID, RefNo, GLCodeID, SerialNo,ReportCategoryID, JobDepartmentID, DepType, Notes FROM AccAsset) A
		ON AD.AssetID = A.AssetID
		LEFT JOIN (SELECT StockID, JournalID,StockDescription FROM AccStock) STK
		ON A.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON A.GLCodeID = GLC.GLCodeID
		LEFT JOIN Lookup L ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN (SELECT * FROM ProjectAsset) PA
		ON AD.AssetID = PA.AssetID
		AND (PA.StartDate between dateadd(m,-1,AD.SchedDate) AND AD.SchedDate
		OR PA.EndDate between dateadd(m,-1,AD.SchedDate) AND AD.SchedDate
		OR (PA.StartDate <= dateadd(m,-1,AD.SchedDate) AND  PA.EndDate >= AD.SchedDate))
		LEFT JOIN (SELECT ProjectID, EntityID FROM Projects) P
		ON PA.ProjectID = P.ProjectID
		LEFT JOIN @DivPeriod DivPer
		ON A.DivisionID = DivPer.DivisionID
		where  
		PA.ProjectID is not null
		AND AD.SchedDate between  DivPer.FromDate and @EndDate
		AND A.DepType <> 'Monetary Value Expenditure'
		AND @DocID in (AD.AssetDetailID , 0)

		UNION ALL

		--Asset : Credit Accumulated Depreciated Liability
		SELECT AD.SchedDate,  AssetDetailID, AD.AssetDetailID, A.DivisionID, 'Asset Depreciation' as [Doc],upper( L.value) as [GL], GLC.GLType as [Type],
		'Asset Depreciation: ' + isnull(A.SerialNo + ' - ','')  + Stk.StockDescription, null as [Dr], DepExpense  * (CASE WHEN DepType = 'Monetary Value Expenditure' THEN isnull(A.depRate,1) /100 ELSE 1 END) as [Cr],
		null as [Dr], DepExpense * (CASE WHEN DepType = 'Monetary Value Expenditure' THEN isnull(A.depRate,1) /100 ELSE 1 END)  as [Cr],
		(SELECT top 1 Currency from ExchangeRates where isdefault =1),1 as [ROE],
		A.StockID as [StockID], null as [Ref], GLC.GLCategoryID as [JournalID],A.ReportCategoryID, A.RefNo, A.Notes as [Comments],
		null as [ProjectID], A.AssetID as [AssetID],0,0,GLC.IsTax,null, null
		FROM AccAssetDetail AD
		LEFT JOIN (SELECT Stockid,AssetID, DivisionID, RefNo, GLCodeID, AccumulationGLCodeID, Serialno, JobDepartmentID, DepType, depRate, Notes, ReportCategoryID  FROM AccAsset) A
		ON AD.AssetID = A.AssetID
		LEFT JOIN (SELECT StockID, JournalID,StockDescription FROM AccStock) STK
		ON A.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM AccGLCode ) GLC
		ON A.AccumulationGLCodeID = GLC.GLCodeID
		LEFT JOIN Lookup L ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON A.DivisionID = DivPer.DivisionID
		where  AD.SchedDate between  DivPer.FromDate and @EndDate
		AND A.DepType <> 'Monetary Value Expenditure'
		AND @DocID in (AD.AssetDetailID , 0)

		) Assets
END
 


--*******************************************************************************************************************************************
--Jobs***************************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Job' ,'')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Job Completed OR In Progress: Credit Inventory
		SELECT 
		SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Job' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 
		'Job stock work-in-progress for: ' + Upper(E.[Company]) as [Description],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue ELSE  Null END as [Dr],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [Cr],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue  / isnull(DM.ROE,1) ELSE  Null END as [ForeignDr],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost / isnull(DM.ROE,1) ELSE Null END as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID, DM.ClientPO as [Ref],  STK.JournalID,null as [ReportCategory] , DM.ClientPO as [Notes], JSTK.Comments , SC.DocID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null as [JobDepartmentID]
		FROM  (	SELECT min(StockControlID) as [StockControlID], min(AdjustDate) as [AdjustDate], DocID, DocType, LineID, StockID, DivisionID, Qty
				FROM  AccStockControl 
				GROUP BY DocID, DocType, LineID,DivisionID, StockID, Qty, SerialNumber ) SC
		LEFT JOIN (SELECT StockControlID,  CalculatedCost , LastUnitPrice * AdjustQty as [CalculatedValue], AdjustQty as [Qty] FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID AND SC.Qty = SCV.Qty
		LEFT JOIN (SELECT ProjectID, 'Job' as [DocType], 'Completed' as [DocStatus], DateCompleted, UseEC,Entityid,DivID,ROE,clientpo, Currency,ContainerID, Container1ID,IsComplete  FROM Projects) DM
		ON SC.DocID = DM.ProjectID
		LEFT JOIN Job_Stock JSTK
		ON SC.DocID = JSTK.DocID and SC.LineId = JSTK.LineID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal  L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Job')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Job Completed OR In Progress: Debit Work-In-Progress
		SELECT SC.AdjustDate, SC.DocID, SC.LineID , Sc.DivisionID, 'Job' AS [Doc], UPPER(isnull(L.Value, 'WORK IN PROGRESS')) as [GL], isnull(GLC.GLType,'ASSET')  as [Type], 
		'Job stock work-in-progress for: ' + Upper(E.[Company]) as [Description],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [Dr],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue ELSE  Null END as [Cr],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost / isnull(DM.ROE,1) ELSE Null END as [ForeignDr],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue  / isnull(DM.ROE,1) ELSE  Null END as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID, DM.ClientPO as [Ref],  GLC.GLCategoryID ,null as [ReportCategory] , DM.ClientPO, JSTK.Comments, SC.DocID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null as [JobDepartmentID]
		FROM  (	SELECT min(StockControlID) as [StockControlID], min(AdjustDate) as [AdjustDate], DocID, DocType, LineID, StockID, DivisionID, Qty
				FROM  AccStockControl 
				GROUP BY DocID, DocType, LineID,DivisionID, StockID, Qty, SerialNumber ) SC
		LEFT JOIN (SELECT StockControlID,  CalculatedCost , LastUnitPrice * AdjustQty as [CalculatedValue], AdjustQty as [Qty] FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID AND SC.Qty = SCV.Qty
		LEFT JOIN (SELECT ProjectID, 'Job' as [DocType], 'Completed' as [DocStatus], DateCompleted, UseEC,Entityid,DivID,ROE,clientpo, Currency,ContainerID, Container1ID,IsComplete  FROM Projects) DM
		ON SC.DocID = DM.ProjectID
		LEFT JOIN Job_Stock JSTK
		ON SC.DocID = JSTK.DocID and SC.LineId = JSTK.LineID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid 
		CROSS JOIN (SELECT top 1 custValue  FROM CRMSetup  WHERE Variable = 'JobWIPGLCodeID' AND [Description] = 'Acc' and custValue is not null ) CS
		LEFT JOIN AccGLCode GLC
		ON CS.custValue = GLC.GLCodeID 
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Job')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Job Completed : Debit Cost Of Sales or Expense
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Job' AS [Doc], upper(L.Value) as [GL], isnull(GLC.GLType, 'COST OF SALES') as [Type], 
		'Job stock ' + CASE WHEN SCV.Qty > 0 THEN 'received from: ' ELSE  'dispatched to: ' END + Upper([Company]) as [Description],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [Dr],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue ELSE  Null END as [Cr],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost / isnull(DM.ROE,1) ELSE Null END as [ForeignDr],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue  / isnull(DM.ROE,1) ELSE  Null END as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID, DM.ClientPO as [Ref],  isnull(GLC.GLCategoryID, STK.JournalID),null as [ReportCategory] , DM.ClientPO, jstk.Comments, SC.DocID as [ProjectID],JSTK.AssetID  as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null as [JobDepartmentID]
		FROM  (	SELECT Max(StockControlID) as [StockControlID], max(AdjustDate) as [AdjustDate], DocID, DocType, LineID, StockID, DivisionID,qty
				FROM  AccStockControl 
				GROUP BY DocID, DocType, LineID,DivisionID, StockID, qty, SerialNumber ) SC
		LEFT JOIN (SELECT StockControlID,  CalculatedCost , LastUnitPrice * AdjustQty as [CalculatedValue],AdjustQty as [Qty] FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID and sc.qty = scv.qty 
		LEFT JOIN (SELECT ProjectID, 'Job' as [DocType], 'Completed' as [DocStatus], DateCompleted, UseEC,Entityid,DivID,ROE,clientpo, Currency,ContainerID, Container1ID,IsComplete  FROM Projects) DM
		ON SC.DocID = DM.ProjectID
		LEFT JOIN Job_Stock JSTK
		ON SC.DocID = JSTK.DocID and SC.LineId = JSTK.LineID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid 
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM CRMSetup WHERE [Variable] = 'JobCostGLCodeID' AND [Description] = 'Acc') CS
		ON CS.CustValue is not null
		LEFT JOIN (SELECT * FROM accGLCode) GLC
		ON CS.custValue = GLC.GLCodeID 
		LEFT JOIN @Journal L
		ON  isnull(GLC.GLCategoryID,STK.JournalID) = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Job')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND DM.IsComplete = 1
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Job Completed : Credit Work-In-Progress
		SELECT SC.AdjustDate, SC.DocID, SC.LineID,  Sc.DivisionID, 'Job' AS [Doc], UPPER(isnull(L.Value, 'WORK IN PROGRESS')) as [GL], isnull(GLC.GLType,'ASSET')  as [Type], 
		'Job stock ' + CASE WHEN SCV.Qty > 0 THEN 'received from: ' ELSE  'dispatched to: ' END + Upper([Company]) as [Description],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue ELSE  Null END as [Dr],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost ELSE Null END as [Cr],
		CASE WHEN SCV.qty > 0 THEN SCV.CalculatedValue  / isnull(DM.ROE,1) ELSE  Null END as [ForeignDr],
		CASE WHEN SCV.Qty < 0 THEN SCV.CalculatedCost / isnull(DM.ROE,1) ELSE Null END as [ForeignCr],
		DM.Currency, DM.ROE,
		SC.StockID, DM.ClientPO as [Ref],  GLC.GLCategoryID , null as [ReportCategory] , DM.ClientPO as [Notes], JSTK.Comments ,  SC.DocID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], DM.EntityID, null as [JobDepartmentID]
		FROM  (	SELECT Max(StockControlID) as [StockControlID], max(AdjustDate) as [AdjustDate], DocID, DocType, LineID, StockID, DivisionID, qty
				FROM  AccStockControl 
				GROUP BY DocID, DocType, LineID,DivisionID, StockID, qty, SerialNumber ) SC
		LEFT JOIN (SELECT StockControlID,  CalculatedCost , LastUnitPrice * AdjustQty as [CalculatedValue],AdjustQty as [Qty] FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID and sc.qty = scv.qty 
		LEFT JOIN (SELECT LineID, DocID, Comments FROM Job_Stock ) JSTK
		ON Sc.LineID = JSTK.LineID AND SC.DocID = JSTK.DocID 
		LEFT JOIN (SELECT ProjectID, 'Job' as [DocType], 'Completed' as [DocStatus], DateCompleted, UseEC,Entityid,DivID,ROE,clientpo, Currency,ContainerID, Container1ID,IsComplete  FROM Projects) DM
		ON SC.DocID = DM.ProjectID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON DM.Entityid = E.Entityid 
		CROSS JOIN (SELECT top 1 custValue  FROM CRMSetup  WHERE Variable = 'JobWIPGLCodeID' AND [Description] = 'Acc' and custValue is not null ) CS
		LEFT JOIN AccGLCode GLC
		ON CS.custValue = GLC.GLCodeID 
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Job')
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND DM.IsComplete = 1
		AND @DocID in (SC.DocID , 0)

		) Jobs
END
--Print Convert(varchar,datediff(second,@Started,getdate())) + ' Jobs'



--*******************************************************************************************************************************************
--Manufacturing******************************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Manufacturing' ,'')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Manufacturing Stock Moved : Credit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Manufacturing' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock consumed in manufacturing job: ' + CONVERT(varchar,SC.DocID ) as [Description],
		Null as [Dr],CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END as [Cr],
		Null as [ForeignDr], CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END / isnull(er.rate,1) as [ForeignCr],
		er.Currency,isnull(ER.Rate,1) as [ROE],
		SC.StockID,M.ExtJobNo as [Ref],  STK.JournalID,null as [ReportCatID], null as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], M.EntityID, null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, UseEC,Entityid,DivisionID,Projectid,ExtJobNo  FROM AccMANUFACTURE ) M
		ON SC.DocID = M.DocId
		LEFT JOIN (SELECT DocID, LineID, Comments FROM AccMANUFACTURE_MATERIALS ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON M.Entityid = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Manufacturing')
		AND SC.Qty < 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Manufacturing Stock Moved  : Debit Work in Progress 
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Manufacturing' AS [Doc],  UPPER(isnull(L.Value, 'WORK IN PROGRESS')) as [GL], isnull(GLC.GLType,'ASSET')  as [Type], 
		'Manufacturing work-in-progress for job: '  + CONVERT(varchar,SC.DocID ) as [Description],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END as [Dr],null as [Cr],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END / isnull(er.rate,1) as [ForeignDr], Null as [ForeignCr],
		er.Currency,isnull(ER.Rate,1) as [ROE],
		SC.StockID,M.ExtJobNo as [Ref],  L.LookupID as [JournalID],null as [ReportCatID], null as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], M.EntityID, null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, UseEC,Entityid,DivisionID,Projectid,ExtJobNo  FROM AccMANUFACTURE ) M
		ON SC.DocID = M.DocId
		LEFT JOIN (SELECT DocID, LineID, Comments FROM AccMANUFACTURE_MATERIALS ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON M.Entityid = E.Entityid
		CROSS JOIN (SELECT top 1 custValue  FROM CRMSetup  WHERE Variable = 'JobWIPGLCodeID' AND [Description] = 'Acc' and custValue is not null ) CS
		LEFT JOIN AccGLCode GLC
		ON CS.custValue = GLC.GLCodeID 
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Manufacturing')
		AND SC.Qty < 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)


		UNION ALL

		--Manufacturing Completed : Debit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Manufacturing' AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock created in manufacturing job: ' + CONVERT(varchar,SC.DocID ) as [Description],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE SCV.AdjustQty * SCV.LastUnitPrice  END as [Dr], null as [Cr],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE SCV.AdjustQty * SCV.LastUnitPrice  END / isnull(ER.Rate,1) as [ForeignDr], Null as [ForeignCr],
		er.Currency, isnull(ER.Rate,0),
		SC.StockID,M.ExtJobNo as [Ref],  STK.JournalID,null, null as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], M.EntityID, null
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, UseEC,Entityid,DivisionID,Projectid,ExtJobNo  FROM AccMANUFACTURE ) M
		ON SC.DocID = M.DocId
		LEFT JOIN (SELECT DocID, LineID, Comments, RepairsCompleted  FROM AccMANUFACTURE_MATERIALS ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON M.Entityid = E.Entityid
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Manufacturing')
		AND SC.Qty > 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)
		AND isnull(MM.RepairsCompleted,0) = 1
		
		UNION ALL

		--Manufacturing Completed : Credit Labour Recovery Income
		SELECT SC.AdjustDate , MM.DocID, MM.LineID,  M.DivisionID, 'Manufacturing' AS [Doc], upper(L.Value) as [GL], 'INCOME' as [Type], isnull(MM.StockDescription,'Labour') + ' utilized in  manufacturing job: ' + CONVERT(varchar,M.DocID ) as [Description],
		null as [Dr], isnull(MM.LabourCost,0) as [Cr],
		null as [ForeignDr], isnull(MM.LabourCost,0) as [ForeignCr],
		ER.Currency, isnull(ER.Rate,1),
		MM.StockID,M.ExtJobNo as [Ref],  STK.JournalID,null, null as [Memo], MM.Comments, M.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], M.EntityID, null
		FROM AccMANUFACTURE_MATERIALS MM
		LEFT JOIN (SELECT DocID, MAX(AdjustDate ) as [AdjustDate] FROM AccStockControl WHERE DocType = 'Manufacturing' Group By DocID) SC
		ON MM.DocID = SC.DocID
		LEFT JOIN (SELECT DocID, UseEC,Entityid,DivisionID,Projectid,ExtJobNo  FROM AccMANUFACTURE ) M
		ON MM.DocID = M.DocId
		LEFT JOIN (SELECT Stockid, JournaLID, IsTangible FROM accStock) STK
		ON MM.StockID = STK.StockID
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON M.Entityid = E.Entityid
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON M.DivisionID = DivPer.DivisionID
		WHERE isnull(MM.LabourCost,0)  <> 0
		AND MM.RepairsCompleted = 1
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (MM.DocID , 0)

		UNION ALL

		--Manufacturing Completed : Credit Work in Progress 
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, 'Manufacturing' AS [Doc],  UPPER(isnull(L.Value, 'WORK IN PROGRESS')) as [GL], isnull(GLC.GLType,'ASSET')  as [Type], 
		'Manufacturing work-completed for job: '  + CONVERT(varchar,SC.DocID ) as [Description],
		null as [Dr],CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END as [Cr],
		null as [ForeignDr], CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END / isnull(er.rate,1) as [ForeignCr],
		er.Currency,isnull(ER.Rate,1) as [ROE],
		SC.StockID,M.ExtJobNo as [Ref],  L.LookupID as [JournalID],null as [ReportCatID], null as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], M.EntityID, null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, UseEC,Entityid,DivisionID,Projectid,ExtJobNo  FROM AccMANUFACTURE ) M
		ON SC.DocID = M.DocId
		LEFT JOIN (SELECT DocID, LineID, Comments, RepairsCompleted  FROM AccMANUFACTURE_MATERIALS ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
		ON M.Entityid = E.Entityid
		CROSS JOIN (SELECT top 1 custValue  FROM CRMSetup  WHERE Variable = 'JobWIPGLCodeID' AND [Description] = 'Acc' and custValue is not null ) CS
		LEFT JOIN AccGLCode GLC
		ON CS.custValue = GLC.GLCodeID 
		LEFT JOIN @Journal L
		ON GLC.GLCategoryID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Manufacturing')
		AND SC.Qty < 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)
		AND isnull(MM.RepairsCompleted,0) = 1 


		)  Manufacturing 
END

--*******************************************************************************************************************************************
--Assembly / Disassembly*********************************************************************************************************************
--*******************************************************************************************************************************************
IF @DocType in ( 'Assembly', 'Disassembly' ,'')
BEGIN
		INSERT INTO AccGL ([DateCompleted],[DocID],[LineID],[DivisionID],[Doc],[GL],[Type],[Description],[Dr],[Cr],[ForeignDr],[ForeignCr],[Currency],[ROE],[StockID],[Ref],[JournalID],[ReportCategoryID],[Notes],[Comments],[ProjectID],AssetID, TaxTypeID, IsOutputTax,IsTax, EntityID, JobDepartmentID)
		SELECT * FROM (

		--Assembly Stock used : Credit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, SC.DocType AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock consumed in '+ SC.DocType  + ' job: ' + CONVERT(varchar,SC.DocID ) as [Description],
		Null as [Dr],CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END as [Cr],
		Null as [ForeignDr], CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END   as [ForeignCr],
		er.Currency, 1 as [ROE],
		SC.StockID,M.ClientPO  as [Ref],  STK.JournalID,null as [ReportCatID], M.Memo as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], null as [EntityID], null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT * FROM Assembly_Master ) M
		ON SC.DocID = M.DocId AND SC.docType = M.DocType
		LEFT JOIN (SELECT DocID, LineID, Comments FROM ASSEMBLY_DETAIL  ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Assembly','Disassembly')
		AND SC.Qty < 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Assembly Stock used : Debit Cost Of Sales
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, SC.DocType AS [Doc], upper(L.Value) as [GL], 'COST OF SALES' as [Type], 'Stock consumed in '+ SC.DocType  + ' job: ' + CONVERT(varchar,SC.DocID ) as [Description],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END  as [Dr],null as [Cr],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE - SCV.AdjustQty * SCV.LastUnitPrice  END  as [ForeignDr], null  as [ForeignCr],
		er.Currency, 1 as [ROE],
		SC.StockID,M.ClientPO  as [Ref],  STK.JournalID,null as [ReportCatID], M.Memo as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], null as [EntityID], null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT * FROM Assembly_Master ) M
		ON SC.DocID = M.DocId AND SC.docType = M.DocType
		LEFT JOIN (SELECT DocID, LineID, Comments FROM ASSEMBLY_DETAIL  ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Assembly','Disassembly')
		AND SC.Qty < 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Assembly Stock created : Debit Inventory
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, SC.DocType AS [Doc], upper(L.Value) as [GL], 'ASSET' as [Type], 'Stock created in '+ SC.DocType  + ' job: ' + CONVERT(varchar,SC.DocID ) as [Description],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE   SCV.AdjustQty * SCV.LastUnitPrice END as [Dr],null  as [Cr],
		CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE   SCV.AdjustQty * SCV.LastUnitPrice  END   as [ForeignDr], null  as [ForeignCr],
		er.Currency, 1 as [ROE],
		SC.StockID,M.ClientPO  as [Ref],  STK.JournalID,null as [ReportCatID], M.Memo as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], null as [EntityID], null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT * FROM Assembly_Master ) M
		ON SC.DocID = M.DocId AND SC.docType = M.DocType
		LEFT JOIN (SELECT DocID, LineID, Comments FROM ASSEMBLY_DETAIL  ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Assembly','Disassembly')
		AND SC.Qty > 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		UNION ALL

		--Assembly Stock created : Credit Cost Of Sales
		SELECT SC.AdjustDate, SC.DocID, SC.LineID, Sc.DivisionID, SC.DocType AS [Doc], upper(L.Value) as [GL], 'COST OF SALES' as [Type], 'Stock created in '+ SC.DocType  + ' job: ' + CONVERT(varchar,SC.DocID ) as [Description],
		null as [Dr],CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE   SCV.AdjustQty * SCV.LastUnitPrice  END  as [Cr],
		null  as [ForeignDr] , CASE WHEN SCV.AdjustQty < 0 THEN SCV.CalculatedCost ELSE   SCV.AdjustQty * SCV.LastUnitPrice  END  as [ForeignCr],
		er.Currency, 1 as [ROE],
		SC.StockID,M.ClientPO  as [Ref],  STK.JournalID,null as [ReportCatID], M.Memo as [Memo], MM.Comments,  SC.ProjectID as [ProjectID],null as [AssetID],
		0 as [TaxTypeID], 0 as [isOutputTax], 0 as [isTax], null as [EntityID], null as [JobDepartmentID]
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT * FROM Assembly_Master ) M
		ON SC.DocID = M.DocId AND SC.docType = M.DocType
		LEFT JOIN (SELECT DocID, LineID, Comments FROM ASSEMBLY_DETAIL  ) MM
		ON SC.DocID = MM.DocID AND SC.LineID = MM.LineID 
		CROSS JOIN (SELECT top 1 *  FROM ExchangeRates where IsDefault = 1) ER
		LEFT JOIN (SELECT StockID, JournalID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN @Journal L
		ON STK.JournalID = L.LookupID
		LEFT JOIN @DivPeriod DivPer
		ON SC.DivisionID = DivPer.DivisionID
		WHERE SC.DocType in ('Assembly','Disassembly')
		AND SC.Qty > 0
		AND SC.AdjustDate between DivPer.FromDate and @EndDate
		AND @DocID in (SC.DocID , 0)

		)  AssemblyDisassembly 
END
 
 

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO