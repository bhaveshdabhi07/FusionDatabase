SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Create_Picking_Slip] (@UserID  Bigint, @SalesOrderDocID  Bigint)
AS

--Created by		:	Hal Fynn
--Created date		:	2018/10/24 15:53
--Last modified by	:	Hal Fynn
--Last modified		:	2018/10/31 13:50

DECLARE @CreatedIDs as TABLE ([Id] Bigint)

INSERT INTO  PICKING_SLIP_MASTER (DocStatus, DateCreated, DateCompleted, CreatedBy)
OUTPUT inserted.DocID INTO @CreatedIDs
SELECT 'Picking', getdate(), getdate(), @UserID
WHERE @UserID is not null
AND @SalesOrderDocID not in (SELECT isnull(OriginDocID,0) FROM PICKING_SLIP_DETAIL)


INSERT INTO  PICKING_SLIP_DETAIL (DocID, OriginDocType, OriginDocID, OriginLineID, QtyPicked, PickedBy, CheckedBy, DatePicked, DateChecked)
SELECT ID , 'Sales Order', @SalesOrderDocID,DD.LineID as [OriginLineID], 0 as [QtyPicked], @UserID, null, getdate(), null as [DateChecked]
FROM @CreatedIDs 
CROSS JOIN (SELECT LineID  FROM DEBTOR_DETAIL DD 
			LEFT JOIN (SELECT StockID, isTangible FROM accStock) STK
			ON DD.StockID = STK.StockID 
			WHERE DocID = @SalesOrderDocID 
			AND STK.IsTangible = 1) DD
WHERE @UserID is not null
GO