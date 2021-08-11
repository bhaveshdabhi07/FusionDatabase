SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE   [dbo].[PickingSlip]
(
@DocID as  bigint
)
as
select * from
(
SELECT  
DD.GroupName as [Group],
DD.StockCode as [Code],
DD.StockDescription as [Description], 
DD.Comments,
(DD.Qty * isnull(DDC.Qty,1)) as [Qty], 
LSB.Value as [UOM],
(SC.[Qty In Container]) as [Qty In Container],
LL.Value as [From],
DefaultBinName as [Bin],
'   ' as [Picked By],
'   ' as [Qty Picked],
'   ' as [Qty Needed],
'   ' as [Signature]
,DD.DocID
,DM.EntityID
,(Select Top 1 isnull(Firstname,'') + ' ' + isnull(Surname,'') from entityContact where entityID=DM.EntityID) as Contact
,Case when isnull(DM.Delivery,0)=1 then
(select isnull(E.company,'') + ' ' +  isnull(Address,'') + ',' + isnull(City,0) + ','+ isnull(Region,'') + ',' + ISNULL(Code,'') + ','+ isnull(Country,'') from DEBTOR_MASTER  D Left Join Entity E on E.entityID=D.Courier where Docid=DD.DocID)
else
(select isnull(Address1,'') + ',' + isnull(Address2,'')+','+ isnull(Address3,'')+','+isnull(City,'')+','+','+isnull(Region,'')+','+isnull(Code,'') from EntityAddress where EntityID=DM.EntityID)
End as [Address],
DM.Memo as [Client Comment]
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT StockID , IsTangible, SoldBy, DefaultBinName FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT DocID, DocType,EntityID,Delivery,Memo FROM DEBTOR_MASTER) DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT Distinct DocID, OriginDocID, OriginDocType, OriginLineID FROM PICKING_SLIP_DETAIL) PSD
ON DM.DocID = PSD.OriginDocID AND DM.DocType = PSD.OriginDocType AND DD.LineID = PSD.OriginLineID
LEFT JOIN Lookup LSB
ON STK.SoldBy = LSB.LookupID
LEFT JOIN LinkLookup LL
ON DD.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL) DDC
ON isnull(DD.ComponentOfLineID,0) = DDC.LineID
LEFT JOIN (SELECT count(lineID) as [NoOfComps], ComponentOfLineID FROM DEBTOR_DETAIL  where isnull(ComponentOfLineID,0) > 0 GROUP BY ComponentOfLineID) DDS
ON DD.LineID = DDS.ComponentOfLineID
LEFT JOIN (SELECT StockID, ContainerID, Sum(Qty * Ratio) as [Qty In Container] FROM AccStockControl GROUP BY StockID, ContainerID) SC
ON DD.Stockid = SC.StockID AND DD.ContainerID = SC.ContainerID 
where  
Isnull(STK.IsTangible,0) = 1
AND isnull(DDS.[NoOfComps],0) = 0 and DD.DociD=@DocID

) A
Left join BarcodeGen B on DocNo=A.DocID
Left Join Entity E on E.EntityID=A.EntityID
order by [From],[Bin], [Code]
GO