CREATE TABLE [dbo].[TaskHours] (
  [TaskHoursID] [int] IDENTITY,
  [Task] [char](10) NULL,
  [JobID] [int] NULL,
  [Jobname] [varchar](50) NULL,
  [userid] [int] NULL,
  [entityid] [int] NULL,
  [taskid] [int] NULL,
  [hours] [varchar](50) NULL,
  [username] [varchar](50) NULL,
  [company] [varchar](50) NULL,
  [TaskTypeID] [int] NULL,
  [JobNum] [varchar](50) NULL,
  [CRMjobnum] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([TaskHoursID])
)
ON [PRIMARY]
GO