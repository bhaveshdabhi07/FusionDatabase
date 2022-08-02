SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SetDocNo] 
(@DocID bigint, @DocType varchar(50))
AS

/***************************************************************************
2016/02/01 - HAL 
***************************************************************************/

--Created by		:	Hal Fynn
--Created date		:	2016/02/01
--Last modified by	:	Dylan Auton
--Last modified		:	2022/08/02 09:37

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @DivID as Integer
DECLARE @UseSeperateDocNos as bit
DECLARE @StartingDocNo as bigint
DECLARE @LastDocNo as bigint

SET @DivID = (
				SELECT DivisionID FROM DEBTOR_MASTER where DocID = @DocID and DocType = @DocType 
				UNION ALL 
				SELECT DivisionID FROM CREDITOR_MASTER where DocID = @DocID and DocType = @DocType  
				UNION ALL 
				SELECT DivisionID FROM EXPENDITURE_MASTER where DocID = @DocID and DocType = @DocType 
				UNION ALL 
				SELECT DivisionID FROM LIABILITY_MASTER where DocID = @DocID and DocType = @DocType 
			)

SET @StartingDocNo = (SELECT Top 1 StartingNumber from AccDocumentNumberSetup where StartingNumber is not null and DocumentType = @DocType AND DivisionID in (0,@DivID) ORDER BY DivisionID Desc)

SET @UseSeperateDocNos = (SELECT Top 1 isnull(SeperateDocNo,0) FROM AccDocumentSetup where DivisionID = @DivID)

IF @UseSeperateDocNos = 1 
BEGIN 
	SET @LastDocNo = (
						SELECT Max(DocNo) FROM (SELECT DOCID, DocType, DocNo, DivisionID FROM DEBTOR_MASTER 
						UNION ALL 
						SELECT DocID, DocType, DocNo, DivisionID FROM CREDITOR_MASTER 
						UNION ALL 
						SELECT DocID, DocType, DocNo, DivisionID FROM EXPENDITURE_MASTER  
						UNION ALL 
						SELECT DocID, DocType, DocNo, DivisionID FROM LIABILITY_MASTER  
					) A where DocType = @DocType AND DocID <> @DocID AND DivisionID = @DivID)
END

IF @UseSeperateDocNos = 0 or @UseSeperateDocNos is null
BEGIN 
	SET @LastDocNo =  (
						SELECT Max(DocNo) FROM (SELECT DOCID, DocType, DocNo, DivisionID FROM DEBTOR_MASTER 
						UNION ALL 
						SELECT DocID, DocType, DocNo, DivisionID FROM CREDITOR_MASTER  
						UNION ALL 
						SELECT DocID, DocType, DocNo, DivisionID FROM EXPENDITURE_MASTER  
						UNION ALL 
						SELECT DocID, DocType, DocNo, DivisionID FROM LIABILITY_MASTER  
					) A where DocType = @DocType AND DocID <> @DocID AND DivisionID NOT IN (SELECT DivisionID FROM AccDocumentSetup where isnull(SeperateDocNo,0) = 1))
END


SET @LastDocNo = ( isnull(@LastDocNo,0)  + 1)
SET @StartingDocNo = (isnull(@StartingDocNo,0))


UPDATE DEBTOR_MASTER
SET DocNo =  CASE WHEN @LastDocNo < @StartingDocNo THEN @StartingDocNo ELSE  @LastDocNo END 
WHERE DocID = @DocID AND DocType = @DocType AND isnull(DocNo,0) = 0

UPDATE CREDITOR_MASTER
SET DocNo =  CASE WHEN @LastDocNo < @StartingDocNo THEN @StartingDocNo ELSE  @LastDocNo END 
WHERE DocID = @DocID AND DocType = @DocType AND isnull(DocNo,0) = 0

UPDATE EXPENDITURE_MASTER
SET DocNo =  CASE WHEN @LastDocNo < @StartingDocNo THEN @StartingDocNo ELSE  @LastDocNo END 
WHERE DocID = @DocID AND DocType = @DocType AND isnull(DocNo,0) = 0   

UPDATE LIABILITY_MASTER
SET DocNo =  CASE WHEN @LastDocNo < @StartingDocNo THEN @StartingDocNo ELSE  @LastDocNo END 
WHERE DocID = @DocID AND DocType = @DocType AND isnull(DocNo,0) = 0   

SET ANSI_WARNINGS ON
SET NOCOUNT OFF

GO