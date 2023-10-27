SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
-- =============================================
-- Author:		Mrugendra Bhure
-- Create date: 2023-09-25
-- Description:	Generate a new Doc No for given 
                -- document type
-- =============================================
CREATE FUNCTION [dbo].[GetNewDebtorDocNo]
(
	-- Add the parameters for the function here
	@DocId bigint	
)
RETURNS bigint
AS
BEGIN
	declare @DivID bigint 
	declare @DocType varchar(100)
	declare @StartingDocNo bigint
	declare @SeparateDocNo bit
	declare @UsesSeperateDocNumbers bit
	declare @LastDocNo bigint
	declare @OldDocNo bigint

	SELECT Top 1 @DivID  = DivisionID, @DocType = DocType FROM DEBTOR_MASTER where DocID = @DocId
	
	if(@DivID=0  Or isnull(@DocType,'')='')
	begin
		RETURN NULL;
	end
	
	SELECT Top 1 @StartingDocNo = StartingNumber from AccDocumentNumberSetup where StartingNumber is not null and  DocumentType = @DocType AND DivisionID in (0,@DivID) ORDER BY DivisionID Desc
	
	SELECT Top 1 @SeparateDocNo = isnull(SeperateDocNo,0) FROM AccDocumentSetup where DivisionID = @DivID
	if(@SeparateDocNo = 1) 
	begin
		set @UsesSeperateDocNumbers = 1

		select @LastDocNo = Max(DocNo) FROM DEBTOR_MASTER 
         where (DocType = @DocType OR DocType LIKE CONCAT('%Deleted', @DocType) AND DocID <> @DocId AND DivisionID = @DivID)
        
        select top 1 @OldDocNo = DocNo FROM DEBTOR_MASTER 
			 where (DocType = @DocType OR DocType LIKE CONCAT('%Deleted', @DocType) AND DocID = @DocID AND DivisionID = @DivID)  Order BY Docno DESC
	end
	else
	begin
		set @UsesSeperateDocNumbers = 0

		SELECT @LastDocNo = Max(DocNo) FROM DEBTOR_MASTER
			 where (DocType = @DocType OR DocType LIKE CONCAT('%Deleted', @DocType)) AND DocID <> @DocID 
				 AND DivisionID NOT IN (SELECT DivisionID FROM AccDocumentSetup where isnull(SeperateDocNo,0) = 1)
        
        SELECT TOP 1 @OldDocNo = DocNo FROM DEBTOR_MASTER 
          where (DocType = @DocType OR DocType LIKE COnCAT('%Deleted', @DocType)) AND DocID = @DocID 
			 AND DivisionID NOT IN (SELECT DivisionID FROM AccDocumentSetup where isnull(SeperateDocNo,0) = 1) Order BY Docno DESC

	end

	set @LastDocNo = @LastDocNo + 1

    If @LastDocNo < @StartingDocNo 
	begin
        set @LastDocNo = @StartingDocNo
    End    
    
    return @LastDocNo
END
GO