SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_SERIALNO_LIST]

As

SELECT 
ROW_NUMBER() OVER(ORDER BY STK.StockCode, SC.SerialNumber) AS ID,
SC.StockControlID, LDiv.Value as [Division],
STK.StockCode as [Code], STK.StockDescription as [Description],
SC.SerialNumber as [SerialNo] ,AdjustDate as [Date Adjusted],
SC.ContainerID,LLC.Value as [Container],
Case WHEN SC.Qty < 0 THEN 'Out' ELSE 'In' END as [Direction],
SC.DocType as [Adjusting Doc Type],
Isnull(DM.DocNo, isnull(CM.DocNo, isnull(EM.DocNo, SC.DocID))) as [Adjusting Doc No],
E.AccountNum as [Account],
E.Company as [Client Supplier],
E.EntityID
FROM AccStockControl SC
LEFT JOIN (SELECT StockID , StockCode, StockDescription FROM AccStock) STK
	ON SC.StockID = STK.StockID
LEFT JOIN LinkLookup LLC
	ON SC.ContainerID = LLC.LinkLookupID
LEFT JOIN Lookup LDiv
	ON SC.DivisionID = LDiv.LookupID
LEFT JOIN (SELECT DocID, EntityID, DocNo FROM DEBTOR_MASTER) DM
	ON SC.DocID = DM.DocID AND SC.DocType IN ('Credit Note','Dispatch Note', 'Invoice')
LEFT JOIN (SELECT DocID, EntityID, DocNo FROM CREDITOR_MASTER) CM
	ON SC.DocID = CM.DocID AND SC.DocType IN ('Goods Received Note')
LEFT JOIN (SELECT DocID, ClientID, SupplierID, DocNo FROM Expenditure_Master) EM
	ON SC.DocID = EM.DocID AND SC.DocType IN ('Stock Transfer', 'Stock Disbursement', 'Stock Purchase')
LEFT JOIN (SELECT EntityID, Company, AccountNum FROM Entity) E
	ON isnull(DM.EntityID, isnull(CM.EntityID, isnull(EM.ClientID, isnull(EM.SupplierID,0)))) = E.EntityID
WHERE isnull(SC.SerialNumber,'') <> ''
--{where}
--ORDER BY STK.StockCode, SC.SerialNumber

GO