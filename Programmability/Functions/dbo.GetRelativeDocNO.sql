SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetRelativeDocNO]
(    
    @MultipleDocType As VARCHAR(max), 
    @DocId AS BIGINT,
    @DocNo AS BIGINT,
    @ReturnDocType As VARCHAR(max)
) 
RETURNS BIGINT
AS
BEGIN
DECLARE @ReturnDocNo As BIGINT
;With p as
(
	select Row_Number() over(order by DocID) as SrNo, DocID, PreviousDocID, DocNo, DocType from debtor_master where DocType in (@MultipleDocType) and DocNo = @DocNo AND DocID = @DocId
		Union all
	SELECT p.SrNo + 1, c.DocId, c.PreviousDocID, c.DocNo, c.DocType from debtor_master as c inner join p 
	on p.PreviousDocID = c.docid OR p.Docid = c.PreviousDocID
	WHERE p.srno < 5
) SELECT @ReturnDocNo = Max(DocNo) FROM p WHERE DocType IN (@ReturnDocType)

RETURN @ReturnDocNo
END
GO