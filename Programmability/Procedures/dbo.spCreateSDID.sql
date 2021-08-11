SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[spCreateSDID] @DocumentID int, @DocumentClassID varchar(6), @BranchID varchar(6), @SubDocID int, @SDID INT OUTPUT
AS
	SET TRANSACTION ISOLATION LEVEL SERIALIZABLE
	BEGIN TRANSACTION SDID

	If not Exists(Select LastSubDocID FROM Document Where ((DocumentID = @DocumentID) AND (DocumentClassID = @DocumentClassID) 
		AND (BranchID = @BranchID) AND (SubDocID = @SubDocID))) 
	BEGIN
		SET @SDID = -1
	END
	ELSE
	BEGIN
		/* Create Sub Document Identifier */
		UPDATE Document SET LastSubDocID = LastSubDocID + 1 
			Where ((DocumentID = @DocumentID) AND (DocumentClassID = @DocumentClassID) AND (BranchID = @BranchID) AND (SubDocID = @SubDocID))
		/* Read Sub Document Identifier */
		Select @SDID = LastSubDocID FROM Document
			Where ((DocumentID = @DocumentID) AND (DocumentClassID = @DocumentClassID) AND (BranchID = @BranchID) AND (SubDocID = @SubDocID))
	END

	COMMIT TRANSACTION SDID
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED
GO