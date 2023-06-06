SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetRelativeDocNO]
(    
    @MultipleDocType As VARCHAR(max), 
    @DocNo AS BIGINT,
    @ReturnDocType As VARCHAR(max)
) 
RETURNS BIGINT
AS
BEGIN
DECLARE @ReturnDocNo As BIGINT
DECLARE @TempTbl AS TABLE  (SrNo bigint,DocID bigint, PreviousDocID bigint, DocNo BIGINT, DocType VARCHAR(100))
;With p as
(
	select Row_Number() over(order by DocID) as SrNo, DocID, PreviousDocID, DocNo, DocType from debtor_master where DocType in (@MultipleDocType) and DocNo = @DocNo
		Union all
	SELECT p.SrNo + 1, c.DocId, c.PreviousDocID, c.DocNo, c.DocType from debtor_master as c inner join p on c.PreviousDocID = p.docid 
	WHERE p.srno < p.srno+1
) insert into @TempTbl SELECT * FROM p 

;With p as
(
	select Row_Number() over(order by DocID) as SrNo, DocID, PreviousDocID, DocNo, DocType from debtor_master where DocType in (@MultipleDocType) and DocNo = @DocNo
		Union all
	SELECT p.SrNo + 1, c.DocId, c.PreviousDocID, c.DocNo, c.DocType from debtor_master as c inner join p on c.DocId = p.PreviousDocID
	WHERE p.srno < p.srno+1
) insert into @TempTbl SELECT * FROM p 

SELECT @ReturnDocNo = Max(DocNo) FROM @TempTbl WHERE DocType IN (@ReturnDocType)

RETURN @ReturnDocNo
END
GO