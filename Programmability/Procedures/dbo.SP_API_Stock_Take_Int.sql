SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_Stock_Take_Int]
(
	@DateFrom datetime = NULL,
	@DateTo datetime = NULL,
	@DocID bigint = NULL,
	@Exported bit = NULL,
	@ExportedDocNo varchar(100) = NULL
)
AS

--Created By	:	Freddy
--Created Date	:	2022-06-23

--DECLARE @DateFrom datetime = '2022-01-01'
--DECLARE @DateTo datetime = '2022-06-24'
--DECLARE @DocID bigint = NULL
--DECLARE @Exported bit = 0
--DECLARE @ExportedDocNo varchar(100) = NULL

Select 
	SM.DocID,
	SM.DivisionID,
	L.Value as [Division],
	SM.DateCreated,
	SM.DateCompleted,
	SM.DateCounted,
	SM.Exported,
	SM.ExportedDocNo
From AccStockTakeMaster SM
Left Join Lookup L
ON SM.DivisionID = L.LookupID
Where ((@DateFrom IS NULL OR @DateTo IS NULL) OR SM.DateCounted BETWEEN @DateFrom ANd @DateTo)
AND (ISNULL(@Exported,0) = 0 OR SM.Exported = @Exported)
AND (ISNULL(@ExportedDocNo,'') = '' OR SM.ExportedDocNo = @ExportedDocNo)
AND (ISNULL(@DocID,0) = 0 OR SM.DocID = @DocID)
AND SM.DocStatus = 'Completed'
GO