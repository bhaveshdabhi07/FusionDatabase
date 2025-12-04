SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_STOCK_TRANSFER_BY_ID](@DocID int,@UserID int,@RoleID int)
AS
SELECT  DocID,DocNo,DocStatus,CreatedBy,FromContainerID,DateCreated,ProcessedBy,
ToContainerID,StockID,DateCompleted,StockCode,StockDescription,Currency,ROE,
Qty,CostPriceEx,DivisionID,ClientPO,Memo,Comments,DivisionName,CreatedName,AuthorisedName,
DivisionName,ClientName,FromContainerName,ToContainerName,CoRegNo,VatRegNo,
Address1,City,State,Code as Zip,Tel as CoTel,Fax as CoFax,Email as CoEmail,Barcode,st.SerialNumber,st.StockBatchID,RequiresScanning,RequiresBatchNo,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND isListStatus = 1 AND StatusID = l.LookupID),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND isListStatus = 1 AND StatusID = l.LookupID),'#000000')) as StatusColor,
st.BatchNumber
from V_STOCK_TRANSFERLIST st
left join (select * from Lookup where Class = 'StockDocStatus') l
ON st.DocStatus = l.Value
WHERE DocID = @DocID 
GO