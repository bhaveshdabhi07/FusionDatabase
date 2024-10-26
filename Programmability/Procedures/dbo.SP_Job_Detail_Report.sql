SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Job_Detail_Report]
(
	@CreatedStart datetime = null,
	@CreatedEnd datetime = null,
	@CompletionStart datetime = null,
	@CompletionEnd datetime = null,
	@IncludeTechnicians bit = 0,
	@IncludeStock bit = 0,
	@IncludeMachines bit = 0
)

AS

------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2024-06-18
--Last modified by   : Bhavesh Dabhi       
--Last modified      : 09/07/2024  
--Comments		:	Added Job Description and Job Completion Notes in th reports
------------------------------------------

--DECLARE @CreatedStart datetime = '2023-01-01'
--DECLARE @CreatedEnd datetime = '2024-06-18 23:59:59'
--DECLARE @CompletionStart datetime = NULL
--DECLARE @CompletionEnd datetime = '2024-06-18 23:59:59'
--DECLARE @IncludeTechnicians bit = 1
--DECLARE @IncludeStock bit = 1
--DECLARE @IncludeMachines bit = 1

IF(@CreatedEnd IS NOT NULL)
BEGIN
	set @CreatedEnd = CONVERT(DATETIME, CONVERT(CHAR(8), @CreatedEnd, 112) + ' 23:59:59')
END

IF(@CompletionEnd IS NOT NULL)
BEGIN
	set @CompletionEnd = CONVERT(DATETIME, CONVERT(CHAR(8), @CompletionEnd, 112) + ' 23:59:59')
END

CREATE TABLE #JobDetailReport
(
	ID int IDENTITY(1,1),
	RANK int,
	Header varchar(100),
	[JobNo] int,
	Company varchar(max),
	[JobName] varchar(max),
	[JobCode] varchar(200),
	[JobType] varchar(200),
	[JobSubType] varchar(200),
	[CustomerDueDate] datetime,
	[DateCreated] datetime,
	[DateCompleted] datetime,
	[JobManager] varchar(300),
	[JobDescription] varchar(2000),
	[JobCompletionNotes] varchar(2000)
)	

Insert Into #JobDetailReport
Select 
	1,
	'Job',
	P.ProjectID,
	E.Company,
	P.ProjectName,
	ISNULL(P.ProjectNum,P.JobCode),
	JT.Value,
	JST.Value,
	P.CustomerDueDate,
	P.DateAdded,
	P.DateCompleted,
	ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,''),
	P.ProjectNotes,
	P.CompletionNotes
From Projects P
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join Lookup PS
ON P.ProjectStateID = PS.LookupID
Left Join Lookup JT
ON P.ProjectTypeID = JT.LookupID
Left Join LinkLookup JST
ON P.ProjectSubTypeID = JST.LinkLookupID
Left Join Lookup DIV
ON P.DivID = DIV.LookupID
Left Join Staff S
ON P.ProjectManagerID = S.StaffID

Where (@CreatedStart IS NULL OR P.DateAdded BETWEEN @CreatedStart AND @CreatedEnd)
AND (@CompletionStart IS NULL OR P.DateCompleted BETWEEN @CompletionStart AND @CompletionEnd)
AND P.isJob = 1

Insert Into #JobDetailReport (Rank,Header,[JobNo], Company, [JobName])
Select
	2,
	'Technicians',
	P.ProjectID,
	'Name : ' + S.Firstname,
	'Surname: ' + S.Surname
From Projects P
Left Join JobTechnician JT
ON P.ProjectID = JT.ProjectID AND JT.IsTechnician='true'
Left Join Staff S
ON JT.StaffID = S.StaffID
Where (@CreatedStart IS NULL OR P.DateAdded BETWEEN @CreatedStart AND @CreatedEnd)
AND (@CompletionStart IS NULL OR P.DateCompleted BETWEEN @CompletionStart AND @CompletionEnd)
AND P.isJob = 1
AND @IncludeTechnicians = 1
AND JT.JobTechnicianID IS NOT NULL

Insert Into #JobDetailReport (Rank,Header,[JobNo], Company, [JobName], [JobCode])
Select
	3,
	'Job Stock',
	P.ProjectID,
	'Stock Code : ' + JS.StockCode,
	'Stock Description : ' + JS.StockDescription,
	'QTY : ' + Convert(varchar,JS.QTY)
From Projects P
Left Join Job_Stock JS
ON P.ProjectID = ISNULL(JS.DocID,JS.ProjectID)
Where (@CreatedStart IS NULL OR P.DateAdded BETWEEN @CreatedStart AND @CreatedEnd)
AND (@CompletionStart IS NULL OR P.DateCompleted BETWEEN @CompletionStart AND @CompletionEnd)
AND P.isJob = 1
AND @IncludeStock = 1
AND JS.LineID IS NOT NULL

Insert Into #JobDetailReport (Rank,Header,[JobNo], Company, [JobName],[JobCode])
Select
	4,
	'Job Machines',
	P.ProjectID,
	'Machine Number : ' + MD.MachineNumber,
	'Machine Description : ' + MD.MachineDescription,
	'Machine Serial No : ' + MD.Serialno
From Projects P
Left Join JobMachine JM
ON P.ProjectID = JM.JOBID
Left Join MachineDetails MD
ON JM.MachineID = MD.MachineConfigID
Where (@CreatedStart IS NULL OR P.DateAdded BETWEEN @CreatedStart AND @CreatedEnd)
AND (@CompletionStart IS NULL OR P.DateCompleted BETWEEN @CompletionStart AND @CompletionEnd)
AND P.isJob = 1
AND @IncludeMachines = 1
AND JM.JobMachineID IS NOT NULL


Select * From #JobDetailReport Order By [JobNo], [RANK]

Drop Table #JobDetailReport
GO