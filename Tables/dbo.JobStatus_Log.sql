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
  [GeoLocation] [varchar](5000) NULL,
  [Comments] [varchar](max) NULL,
  [ETADate] [datetime] NULL,
  [IPAddress] [varchar](50) NULL,
  CONSTRAINT [PK_JobStatus_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [FK_JobStatus_Log_JobID]
  ON [dbo].[JobStatus_Log] ([JobID])
  ON [PRIMARY]
GO

CREATE INDEX [FK_JobStatus_Log_StatusID]
  ON [dbo].[JobStatus_Log] ([StatusID])
  ON [PRIMARY]
GO