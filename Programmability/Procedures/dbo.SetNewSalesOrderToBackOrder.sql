SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SetNewSalesOrderToBackOrder]
AS
	DECLARE @LineId VARCHAR(50) 
	DECLARE @DocID VARCHAR(50)
	declare @DocType varchar(50)
	declare @PSMDocID varchar(50)
	DECLARE db_cursor CURSOR FOR SELECT DD.LineId, DD.DocID, DM.DocType FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT DocID,DocType, DocStatus FROM DEBTOR_MASTER) DM
				   ON DD.DocID = DM.DocID
	LEFT JOIN (SELECT StockID,StockCode,StockDescription,SoldBy,StockType,SubTypeID,IsTangible,IsHidden, Weight,IsSplittable, Length,Width,height FROM AccStock) STK
	               ON DD.StockID = STK.StockID
	
	LEFT JOIN (SELECT DISTINCT LineID, DocID ,OriginDocType ,OriginDocID,OriginLineID ,Cancelled FROM PICKING_SLIP_DETAIL) PSD
	               ON DM.DocType = PSD.OriginDocType
	               AND DD.DocID = PSD.OriginDocID
	               AND DD.LineID = PSD.OriginLineID
	LEFT JOIN (SELECT DISTINCT DocID,DocStatus FROM PICKING_SLIP_MASTER) PSM
	               ON PSD.DocID = PSM.DocID
	WHERE DM.DocType = 'Sales Order'
	AND ISNULL(DD.ComponentOfLineID, 0) = 0
	AND ISNULL(STK.IsTangible, 0) = 1
	AND ISNULL(STK.IsHidden, 0) = 0
	AND DM.DocStatus NOT IN ('Rejected', 'Open')
	AND (PSM.Docstatus = 'New' OR PSM.Docstatus is null)
	
	OPEN db_cursor  
	FETCH NEXT FROM db_cursor INTO @LineId, @DocID, @DocType
	WHILE @@FETCH_STATUS = 0  
	BEGIN  
		
		INSERT INTO dbo.PICKING_SLIP_MASTER (DocStatus, DateCreated, CreatedBy)
		VALUES ('Back Order', getdate(), 1)
		
		SET @PSMDocID = scope_identity()
		INSERT INTO dbo.PICKING_SLIP_DETAIL (DocID, OriginDocType, OriginDocID, OriginLineID, QtyPicked, PickedBy, CheckedBy)
									 VALUES (@PSMDocID, @DocType, @DocID, @LineId, 0, NULL, NULL)
	
		UPDATE DEBTOR_MASTER  SET DocStatus = 'On Hold' WHERE DocID = @DocID
	    FETCH NEXT FROM db_cursor INTO @LineId, @DocID, @DocType
	    
	END 
	CLOSE db_cursor  
	DEALLOCATE db_cursor
GO