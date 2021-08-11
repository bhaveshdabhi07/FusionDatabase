CREATE TABLE [dbo].[MobileApp_JobLogs] (
  [JobLogID] [int] IDENTITY,
  [LoggedUserID] [int] NULL,
  [JobStartDateTime] [datetime] NULL,
  [ProjectID] [int] NULL,
  [ProjectName] [varchar](max) NULL,
  [WorkCodeID] [int] NULL,
  [WorkCodeName] [varchar](max) NULL,
  [UserIds] [varchar](max) NULL,
  [TeamListJsonObject] [varchar](max) NULL,
  [IsRunning] [bit] NULL,
  [IsTeamUpdated] [bit] NULL,
  [IsDiscarded] [bit] NULL,
  [Notes] [varchar](max) NULL,
  [JobJsonObject] [varchar](max) NULL,
  [JobEndDate] [datetime] NULL,
  [TimeStamp] [datetime] NOT NULL,
  [BillingStatusID] [int] NULL,
  [BillingStatusName] [varchar](max) NULL,
  CONSTRAINT [PK_MobileApp_JobLogs] PRIMARY KEY CLUSTERED ([JobLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO