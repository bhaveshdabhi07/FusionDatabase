CREATE TABLE [dbo].[JobStatus_Log] (
  [ID] [int] IDENTITY,
  [entityID] [int] NULL,
  [StatusID] [int] NULL,
  [JobID] [int] NULL,
  [jStatus] [varchar](50) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](50) NULL,
  [DaysInStatus] [int] NULL,
  CONSTRAINT [PK_JobStatus_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO