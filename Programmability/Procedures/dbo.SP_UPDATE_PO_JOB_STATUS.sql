SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_UPDATE_PO_JOB_STATUS]
@ProjectID int,
@UserID int
AS

DECLARE @StatusID int = (Select CAST(ISNULL(SettingValue,'0') as int) From SystemSetting Where SettingName = 'POAS_JOB_STOCK_AVAILABLE_STATUS')

DECLARE @JobLines as TABLE
(
	ProjectID int,
	StockID int,
	QTY float
)

Insert Into @JobLines 
Select
	JS.ProjectID,
	JS.StockID,
	SUM(ISNULL(JS.Qty,0))
From Job_Stock JS
Where ProjectID = @ProjectID
Group By JS.ProjectID, JS.StockID

DECLARE @StockControlLines AS TABLE
(
	ProjectID int,
	StockID int,
	QTY float
)

Insert Into @StockControlLines
Select
	SC.ProjectID,
	SC.StockID,
	SUM(ISNULL(SC.Qty,0))
From AccStockControl SC
Where SC.DocType = 'Goods Received Note'
AND ProjectID = @ProjectID
Group By SC.ProjectID,SC.StockID

DECLARE @Variant as TABLE
(
	ProjectID int,
	StockID int,
	JobQTY float,
	StockQTY float
)

Insert Into @Variant
Select
	SC.ProjectID,
	SC.StockID,
	ISNULL(JS.QTY,0),
	ISNULL(SC.QTY,0)
From @JobLines JS
Left Join @StockControlLines SC
ON JS.ProjectID = SC.ProjectID AND JS.StockID = SC.StockID AND JS.QTY = SC.QTY

DECLARE @FinishCheck as TABLE
(
	ProjectID int,
	StockReceiptCount float
)

Insert Into @FinishCheck
Select
@ProjectID,
SUM(V.JobQTY) - SUM(V.StockQTY)
From @Variant V


DECLARE @OldStatusID int
DECLARE @EntityID int
DECLARE @StatusName varchar(500)
select @OldStatusID = ProjectStateID, @EntityID = EntityID from Projects where ProjectID = @ProjectID

set @StatusName = (select TOP 1 Value from Lookup where LookupID = @StatusID)

Update P
Set ProjectStateID = @StatusID
From Projects P
Left Join @FinishCheck FS
ON P.ProjectID = FS.ProjectID
Where 
FS.StockReceiptCount = 0
AND P.ProjectID = @ProjectID

IF(@OldStatusID != @StatusID)
BEGIN
	INSERT INTO JobStatus_Log(JobID,entityID,StatusID,UserID,CurrentStatus,Date)
	values(@ProjectID,@EntityID,@StatusID,@UserID,@StatusName,GETDATE())
END

SELECT '' as Result
GO