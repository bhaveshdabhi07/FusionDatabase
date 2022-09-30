SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_GET_CREDITORMASTERDOCS]
(
	@DateFrom datetime = NULL,
	@DateTo datetime = NULL,
	@DocNo bigint = NULL,
	@DocID bigint = NULL,
	@DocType varchar(100) = NULL,
	@Exported bit = NULL,
	@ExportedDocNo varchar(100) = NULL
)

AS

--Created By	:	Freddy
--Created Date	:	2022-06-23

/*
DECLARE @DateFrom datetime = NULL
DECLARE @DateTo datetime = NULL
DECLARE @DocNo bigint = NULL
DECLARE @DocID bigint = NULL
DECLARE @DocType varchar(100) = 'Sales Order'
DECLARE @Exported bit = NULL
DECLARE @ExportedDocNo varchar(100) = NULL
*/


IF (@DocNo = 0)
BEGIN
Set @DocNo = NULL
END

if (@DocID = 0)
BEGIN
Set @DocID = NULL
END

if (@DocType = '')
BEGIN
Set @DocType = NULL
END

if (@ExportedDocNo = '')
BEGIN
Set @ExportedDocNo = NULL
END

Select
	DM.DocID as [DocID],
	DM.DocNo as [DocNo],
	DM.DocType as [DocType],
	DM.DateCreated,
	DM.DateCompleted as [DocDate],
	DM.EntityID as [EntityID],
	E.Company,
	E.accountnum,
	DM.DocStatus,
	DM.ClientPO,
	DM.DivisionID,
	L.Value as [Division],
	DM.Address as [DeliveryAddress],
	DM.City as [DeliveryCity],
	DM.Region as [DeliveryRegion],
	DM.Country as [DeliveryCountry],
	DM.Code as [DeliveryCode],
	DM.Currency,
	DM.ROE as [RateOfExchange],
	DM.Tax as [DocTaxPerc],
	DM.Exported as [IsIntegrated],
	DM.ExportedDoc as [IntegrationDocIdentifier],
	DM.Descr as [Description],
	AL.DeviceName,
	DM.StockReturned,
	SM.Cost as [ShippingCost],
	SUP.accountnum as [ShippingSupplier],
	U.FirstName as [CreatedUserName],
	U.Surname as [CreatedUserSurname],
	DM.Memo AS Memo
From CREDITOR_MASTER DM
Left Join Entity E
ON DM.EntityID = E.EntityID
Left Join Lookup L
ON DM.DivisionID = L.LookupID
Left Join AccTaxType TT
ON DM.TaxTypeID = TT.TaxTypeID
Left Join (Select MAX(LogDate) as LogDate, MAX(DeviceName) as DeviceName, RecordID From AuditTrail where FormName IN ('frmAccCreditorOrder','frmAccCreditorPurchaseOrder','frmAccCreditorCreditNote','frmAccReceiptStock') AND FieldName = 'cmdComplete' Group By RecordID) AL
ON DM.DocID = AL.RecordID
Left Join (Select 
			SUM(Convert(float,C.TotalEstimatedCost)) as Cost, 
			C.ShippingManifestID, 
			CD.DocID,
			E.EntityID
		From SHIPPING_COST_ESTIMATE_LINE C 
		Left Join (Select MAX(ShippingDocID) as ShippingDocID, DocID From CREDITOR_DETAIL CD Where ShippingDocID IS NOT NULL Group By DocID) CD 
		ON C.ShippingManifestID = CD.ShippingDocID 
		Left Join SHIPPING_MANIFEST SM
		ON C.ShippingManifestID = SM.ShippingManifestID
		Left Join Entity E
		ON SM.ClearingAgentID = E.EntityID
		Group By C.ShippingManifestID, CD.DocID, E.EntityID) SM
ON DM.DocID = SM.DocID
Left Join Entity SUP
ON SM.EntityID = SUP.EntityID
Left Join Users U
ON DM.CreatedBy = U.UserID
Where (@DocType IS NULL OR DM.DocType = @DocType)
AND (@DocID IS NULL OR DM.DocID = @DocID)
AND (@DocNo IS NULL OR DM.DocNo = @DocNo)
AND (@Exported IS NULL OR ISNULL(DM.Exported,0) = @Exported)
AND (@ExportedDocNo IS NULL OR DM.ExportedDoc = @ExportedDocNo)
AND ((@DateFrom IS NULL OR @DateTo IS NULL) OR DM.DateCompleted BETWEEN @DateFrom AND @DateTo)
AND DM.DocStatus = 'Completed'
AND DM.DocType <> 'Supplier Payment'
GO