SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_POD_MASTER_LIST]
(
	@StartDate datetime = NULL,
	@EndDate datetime = NULL
)

AS

--Created By	:	Freddy Schlechter
--Created Date	:	2022-04-14

IF (@StartDate IS NULL)
BEGIN
	Set @StartDate = DATEADD(month, -3, GetDate())
	Set @EndDate = DateAdd(month, 1, GetDate())
END


Select 
	DM.DocID,
	E.Company,
	DM.EntityID,
	DM.DateCompleted as DocDate,
	DM.DueDate as [DeliveryDate],
	DM.DocNo,
	DD.QTY,
	DM.PODSignature1
From DEBTOR_MASTER DM
Left Join (Select SUM(QTY) as QTY, DocID From DEBTOR_DETAIL Group By DocID) DD
ON DM.DocID = DD.DocID
Left Join Entity E
ON DM.EntityID = E.EntityID
Where DM.DocType = 'Dispatch Note' ANd DM.DocStatus = 'Completed'
AND (@StartDate IS NULL OR DM.DateCompleted BETWEEN @StartDate AND @EndDate)
GO