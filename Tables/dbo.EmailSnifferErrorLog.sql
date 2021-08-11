CREATE TABLE [dbo].[EmailSnifferErrorLog] (
  [ErrorLogID] [int] IDENTITY,
  [EmailID] [varchar](500) NULL,
  [ErrorText] [varchar](8000) NULL,
  [DateLogged] [datetime] NULL,
  [Event] [varchar](1000) NULL
)
ON [PRIMARY]
GO