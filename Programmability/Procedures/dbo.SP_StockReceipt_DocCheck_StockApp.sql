SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_StockReceipt_DocCheck_StockApp]
(
@PrevDocID bigint,
@RefNo varchar(255)
)
AS


--Created by			: Johan Beukes
--Created date			: 2025/10/17 16:47
--Last modified			: 
--Last modified Date	: 

/*
DECLARE @PrevDocID as  bigint
DECLARE @RefNo as varchar(255)
*/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @GRNDocID as bigint

BEGIN
	--If there were no validation errors, then find an existing GRN or create a new one...
	SET @GRNDocID = (SELECT Top 1 DocID FROM CREDITOR_MASTER where DocStatus <> 'Completed' AND DocType = 'Goods Received Note' /*AND convert(varchar,DateCompleted,111)  = CONVERT(Varchar,getdate(),111)*/ AND ISNULL(PreviousDocID,0) = @PrevDocID)
	IF isnull(@GRNDocID,0) = 0
	BEGIN
		--Create new GRN if existing one not found
		INSERT INTO CREDITOR_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, Memo, PreviousDocID,
		SalesRepID,ClientPO, LastUpdated, ProjectID, DivisionID, Currency,ROE, TaxTypeID,Tax,
		DocNo, DeliveryDate,LastModifiedby,CEDocID)
		SELECT
		CreatedBy, GETDATE(), convert(varchar,GETDATE(),111), EntityID, 'Goods Received Note', 'Completed' as [DocStatus], Memo, DocID,
		SalesRepID,@RefNo, Getdate(), ProjectID, DivisionID, Currency,ROE, TaxTypeID,Tax,
		null as [DocNo], DeliveryDate,LastModifiedby,CEDocID
		FROM CREDITOR_MASTER WHERE DocID = @PrevDocID

		SET @GRNDocID = (SELECT Top 1 Max(DocID) FROM CREDITOR_MASTER where DocType = 'Goods Received Note' AND convert(varchar,DateCompleted,111)  = CONVERT(Varchar,getdate(),111) AND ISNULL(PreviousDocID,0) = @PrevDocID)

		EXEC [SP_SetDocNo] @GRNDocID, 'Goods Received Note'
	END
END

SELECT ISNULL(@GRNDocID,0)

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO