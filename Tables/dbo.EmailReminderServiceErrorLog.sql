CREATE TABLE [dbo].[EmailReminderServiceErrorLog] (
  [logID] [int] IDENTITY,
  [AreaID] [int] NULL,
  [AreaType] [varchar](500) NULL,
  [Error] [varchar](2000) NULL,
  [DateTimeLogged] [datetime] NULL,
  CONSTRAINT [PK_EmailReminderServiceErrorLog] PRIMARY KEY CLUSTERED ([logID])
)
ON [PRIMARY]
GO