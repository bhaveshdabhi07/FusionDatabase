SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JobStockRequiredAvailable]
(
	@Technician int,
	@Statuses nvarchar(max) = NULL,
	@Types nvarchar(max) = NULL,
	@StartDate date,
	@EndDate date,
	@Search varchar(max) = NULL
)
AS



/**********************************
--Created By	:	Freddy Schlechter
--Created Date	:	2021-09-22

***********************************/
--Test Params

--DECLARE @Technician int = 1
--DECLARE @StartDate date = '2021-11-02'
--DECLARE @EndDate date = '2021-11-02'
--DECLARE @Search varchar(max) = null
--DECLARE @Statuses nvarchar(max) = NULL
--DECLARE @Types nvarchar(max) = NULL
DECLARE @StaffID int = (Select StaffID From Users where UserID = @Technician)

Select 
	A.JobID,
	A.StockID,
	A.StockCode,
	A.StockDescription,
	A.ContainerID,
	A.Container,
	A.Name,
	A.QTYRequired,
	A.QTYInContainer,
	CASE WHEN A.QTYInContainer > A.QTYRequired THEN 0 WHEN A.QTYInContainer > 0 AND A.QTYInContainer > A.QTYRequired THEN QTYInContainer - QTYRequired  ELSE (-1) * QTYInContainer + QTYRequired END as [Shortfall],
	A.DateStart,
	A.DateEnd,
	A.Comments
From (
Select
	JS.ProjectID as [JobID],
	JS.StockID,
	JS.StockCode,
	JS.StockDescription,
	u.DefaultContainerID as ContainerID,
	LL.Value as [Container],
	ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') as [Name],
	JS.Qty as [QTYRequired],
	ISNULL(UQA.QTY,0) as [QTYInContainer],
	P.DateStart,
	P.DateEnd,
	js.Comments
From Job_Stock JS
Left Join Projects P
ON JS.ProjectID = P.ProjectID
Left Join JobTechnician JT
ON P.ProjectID = JT.ProjectID
Left Join Users u
ON JT.StaffID = u.StaffID
Left Join (Select SUM(QTY * ISNULL(Ratio,1)) as QTY, StockID, ContainerID From AccStockControl where AdjustDate <= @EndDate Group By StockID,ContainerID) UQA
ON JS.StockID = UQA.StockID AND UQA.ContainerID = u.DefaultContainerID
--Left Join (Select SUM(QTY * Ratio) as QTY, StockID, ContainerID From AccStockControl where AdjustDate < @EndDate Group By StockID,ContainerID) QA
--ON UQA.StockID = QA.StockID
Left Join LinkLookup LL
ON LL.LinkLookupID = u.DefaultContainerID
Left Join Staff S
ON JT.StaffID = S.StaffID
Where ISNULL(P.isJob,0) = 1 
AND CAST(P.DateStart as date) >= @StartDate AND CAST(P.DateEnd as date) <= @EndDate 
AND (@Technician IS NULL OR JT.StaffID = @StaffID)
AND (@Statuses IS NULL OR CharIndex(','+convert(varchar,P.ProjectStateID)+',',','+@Statuses+',')>0)
AND (@Types IS NULL OR CharIndex(','+convert(varchar,P.ProjectTypeID)+',',','+@Types+',')>0)
AND (@Search IS NULL OR P.ProjectID LIKE '%' + @Search + '%')
) A
GO