SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_Acc_DocTracking_With_Totals]
(
	@DocID bigint,
	@Start int = 0,
	@Length int = 10,
	@Source varchar(2) = 'DM'
)

AS

--DECLARE @DocID bigint = 41785
--DECLARE @Start int = 0
--DECLARE @Length int = 10

IF (ISNULL(@Length,0) = 0)
BEGIN
	Set @Length = 1000
END

DECLARE @DocTracking as table
(
	DocID bigint,
	DocType varchar(max),
	DocNo bigint,
	DocStatus varchar(max),
	ClientPO varchar(max),
	TotalEx float,
	TotalIncl float
)

Insert Into @DocTracking (DocId, DocType, DocNo, DocStatus, ClientPO)
Exec SP_Acc_Document_Tracking @DocID, @Source


DECLARE @MinID bigint = (Select MIN(DocID) as DocID From @DocTracking)
DECLARE @MaxID bigint = (Select MAX(DocID) as DocID From @DocTracking)

WHILE (@MaxID >= @MinID)
BEGIN

	Update D
	Set TotalEx = ISNULL(ROUND(DD.TotalExcl,2),0),
	TotalIncl = ISNULL(ROUND(DD.TotalIncl,2),0)
	From @DocTracking D
	Left Join (Select
					DD.DocID,
					SUM(((ISNULL(DD.PriceEx,0) * ISNULL(DD.QTY,0)) / ISNULL(DM.ROE,1)) - ((ISNULL(DD.PriceEx,0) * ISNULL(DD.Qty,0) * ((isnull(DD.discperc,0))/100)) / isnull(DM.ROE,1))) as [TotalExcl],
					SUM((((ISNULL(DD.PriceEx,0) * ISNULL(DD.QTY,0)) / ISNULL(DM.ROE,1)) - ((ISNULL(DD.PriceEx,0) * ISNULL(DD.Qty,0) * ((isnull(DD.discperc,0))/100)) / isnull(DM.ROE,1))) * (ISNULL(DD.Tax,0) /100.00 + 1)) as [TotalIncl]
				From Debtor_Detail DD
				Left Join Debtor_Master DM
				On DD.DocID = DM.DocID
				Where DM.DocID = @MinID
				AND DD.DocID IS NOT NULL
				Group By DD.DocID) DD
	ON D.DocID = DD.DocID
	Where D.DocID = @MinID

	SET @MinID = (Select MIN(DocID) from @DocTracking Where DocID > @MinID)
END

Select 
* 
From @DocTracking
Order By DocID
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY  

Select 
COUNT(*) as [CNT] 
From @DocTracking
GO