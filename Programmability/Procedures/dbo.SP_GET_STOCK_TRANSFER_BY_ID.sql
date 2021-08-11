SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GET_STOCK_TRANSFER_BY_ID](@DocID int)
AS
SELECT  DocID,DocNo,DocStatus,CreatedBy,FromContainerID,DateCreated,ProcessedBy,
ToContainerID,StockID,DateCompleted,StockCode,StockDescription,Currency,ROE,
Qty,CostPriceEx,DivisionID,ClientPO,Memo,Comments,DivisionName,CreatedName,AuthorisedName,
DivisionName,ClientName,FromContainerName,ToContainerName,CoRegNo,VatRegNo
Address,City,State,Code as Zip,Tel as CoTel,Fax as CoFax,Email as CoEmail,Barcode
from V_STOCK_TRANSFERLIST WHERE DocID = @DocID
GO