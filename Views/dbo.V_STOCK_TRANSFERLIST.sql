SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_STOCK_TRANSFERLIST]

AS
select 
EM.DocID,
EM.DocNo,
EM.CreatedBy,
EM.DateCreated,
EM.DateCompleted,
EM.DocType,
EM.DocStatus,
EM.PreviousDocID,
EM.ClientID,
EM.CostPriceEx,
EM.FromContainerID,
EM.ToContainerID,
EM.ProcessedBy,
EM.StockCode,
EM.StockDescription,
EM.Comments,
u.FirstName + ' ' + u.Surname as CreatedName,
uu.FirstName + ' ' + uu.Surname as AuthorisedName,
EM.DivisionID,
l.Value as DivisionName,
e.Company as ClientName,
ll.Value as FromContainerName,
lll.Value as ToContainerName,
EM.Qty,
EM.StockID,
EM.ClientPO,
EM.Memo,
EM.Currency,
EM.ROE,
bankdet.CoRegNo,
bankdet.VatRegNo,
add1.Address1,
add1.City,add1.State,add1.Code, add1.Tel, add1.Fax,add1.Email,acstk.Barcode,
EM.SerialNumber,
EM.StockBatchID,
acstk.RequiresScanning,
acstk.RequiresBatchNo,
asb.BatchNumber
 from EXPENDITURE_MASTER EM
left join Users u on EM.CreatedBy = u.UserID
left join Users uu on EM.ProcessedBy = uu.UserID
left join Lookup l on EM.DivisionID = l.LookupID
left join Entity e on EM.ClientID = e.EntityID
left join LinkLookup ll on EM.FromContainerID = ll.LinkLookupID
left join LinkLookup lll on EM.ToContainerID = lll.LinkLookupID
left join AccDocumentSetup bankdet on EM.DivisionID = bankdet.DivisionID
left join DivisionAddress add1 on EM.DivisionID = add1.DivisionID
left join AccStock acstk on EM.StockID = acstk.StockID
left join AccStockBatch asb on EM.StockBatchID = asb.StockBatchID
where EM.DocType = 'stock transfer'

GO