SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Job_Detail_Report]
(
	@CreatedStart datetime,
	@CreatedEnd datetime,
	@CompletionStart datetime,
	@CompletionEnd datetime,
	@IncludeTechnicians bit,
	@IncludeStock bit,
	@IncludeMachines bit
)

AS

------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2024-06-18
------------------------------------------

--DECLARE @CreatedStart datetime = '2023-01-01'
--DECLARE @CreatedEnd datetime = '2024-06-18 23:59:59'
--DECLARE @CompletionStart datetime = NULL
--DECLARE @CompletionEnd datetime = '2024-06-18 23:59:59'
--DECLARE @IncludeTechnicians bit = 1
--DECLARE @IncludeStock bit = 1
--DECLARE @IncludeMachines bit = 1

CREATE TABLE #JobDetailReport
(
	ID int IDENTITY(1,1),
	RANK int,
	Header varchar(100),
	[Job No] int,
	Company varchar(max),
	[Job Name] varchar(max),
	[Job Code] varchar(200),
	[Job Type] varchar(200),
	[Job Sub Type] varchar(200),
	[Customer Due Date] datetime,
	[Date Created] datetime,
	[Date Completed] datetime,
	[Job Manager] varchar(300)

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
	ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,'')

	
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

Insert Into #JobDetailReport (Rank,Header,[Job No], Company, [Job Name])
Select
	2,
	'Technicians',
	P.ProjectID,
	S.Firstname,
	S.Surname
From Projects P
Left Join JobTechnician JT
ON P.ProjectID = JT.ProjectID
Left Join Staff S
ON JT.StaffID = S.StaffID
Where (@CreatedStart IS NULL OR P.DateAdded BETWEEN @CreatedStart AND @CreatedEnd)
AND (@CompletionStart IS NULL OR P.DateCompleted BETWEEN @CompletionStart AND @CompletionEnd)
AND P.isJob = 1
AND @IncludeTechnicians = 1
AND JT.JobTechnicianID IS NOT NULL

Insert Into #JobDetailReport (Rank,Header,[Job No], Company, [Job Name], [Job Code])
Select
	3,
	'Job Stock',
	P.ProjectID,
	JS.StockCode,
	JS.StockDescription,
	Convert(varchar,JS.QTY)
From Projects P
Left Join Job_Stock JS
ON P.ProjectID = ISNULL(JS.DocID,JS.ProjectID)
Where (@CreatedStart IS NULL OR P.DateAdded BETWEEN @CreatedStart AND @CreatedEnd)
AND (@CompletionStart IS NULL OR P.DateCompleted BETWEEN @CompletionStart AND @CompletionEnd)
AND P.isJob = 1
AND @IncludeStock = 1
AND JS.LineID IS NOT NULL

Insert Into #JobDetailReport (Rank,Header,[Job No], Company, [Job Name],[Job Code])
Select
	4,
	'Job Machines',
	P.ProjectID,
	MD.MachineNumber,
	MD.MachineDescription,
	MD.Serialno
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


Select * From #JobDetailReport Order By [Job No], [RANK]

Drop Table #JobDetailReport
GO