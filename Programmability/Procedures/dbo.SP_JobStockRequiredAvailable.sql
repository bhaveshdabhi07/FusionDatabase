SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JobStockRequiredAvailable]
(
	@UserID int,
	@StartDate date,
	@EndDate date
)
AS

/**********************************
--Created By	:	Freddy Schlechter
--Created Date	:	2021-09-22

***********************************/
/*Test Params
DECLARE @UserID int = 1
DECLARE @StartDate date = '2021-09-22'
DECLARE @EndDate date = '2021-09-22'
*/

DECLARE @StaffID int = (Select StaffID From Users where UserID = @UserID)
DECLARE @UserContainerID int = (Select DefaultContainerID From Users Where UserID = @UserID)

Select
	JS.ProjectID as [JobID],
	JS.StockID,
	JS.StockCode,
	JS.StockDescription,
	LL.Value as [Container],
	JS.Qty as [QTYRequired],
	ISNULL(UQA.QTY,0) as [QTYInContainer]
From Job_Stock JS
Left Join Projects P
ON JS.ProjectID = P.ProjectID
Left Join JobTechnician JT
ON P.ProjectID = JT.ProjectID
Left Join (Select SUM(QTY * ISNULL(Ratio,1)) as QTY, StockID, ContainerID From AccStockControl where ContainerID = @UserContainerID AND AdjustDate <= @EndDate Group By StockID,ContainerID) UQA
ON JS.StockID = UQA.StockID AND UQA.ContainerID = @UserContainerID
--Left Join (Select SUM(QTY * Ratio) as QTY, StockID, ContainerID From AccStockControl where AdjustDate < @EndDate Group By StockID,ContainerID) QA
--ON UQA.StockID = QA.StockID
Left Join LinkLookup LL
ON LL.LinkLookupID = @UserContainerID
Where CAST(P.DateStart as date) >= CAST(@StartDate as date) AND CAST(P.DateEnd as date) <= CAST(@EndDate as date)
AND JT.StaffID = @StaffID
GO