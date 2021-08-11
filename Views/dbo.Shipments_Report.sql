SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE view [dbo].[Shipments_Report] as
(
Select 
DM.DocNo
,DD.StockCode as [Stock#]
,DD.StockDescription as [Machine Type]
,isnull(DD.QTY,0) as [QTY]
,isnull(DM.Currency,'') + ' ' + dbo.fnFormatNumber(isnull(DD.CostPriceEx,0)) as [Unit Cost]
,((isnull(DD.CostPriceEx,0))* DM.ROE) as [Unit Cost (R)]
,isnull(DM.Currency,'') + ' ' + dbo.fnFormatNumber((isnull(DD.QTY,0)*isnull(DD.CostPriceEx,0))) as [Total Cost]
,(((isnull(DD.QTY,0)*isnull(DD.CostPriceEx,0)))* DM.ROE) as [Total Cost (R)]
,Convert(VARCHAR(10),ISNULL(DM.DateCompleted,' '),103) as [Date]
,Convert(VARCHAR(10),DM.CreditorOther7,103) as [Loading]
,Convert(VARCHAR(10),DM.CreditorOther8,103) as [Reveived]
,isnull(DM.CreditorOther4,'') as [WayBill No]
,isnull(DM.CreditorOther5,'') as [Order No]
,isnull(DM.CreditorOther6,'') as [Cost]
from CREDITOR_DETAIL DD 
Left Join CREDITOR_MASTER  as DM on DM.DocID=DD.DocID
where Dm.DocType ='Purchase Order'

)
GO