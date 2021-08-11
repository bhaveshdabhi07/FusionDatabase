CREATE TABLE [dbo].[SnifferErrorLog] (
  [logID] [int] IDENTITY,
  [emailID] [int] NULL,
  [email] [varchar](500) NULL,
  [Error] [varchar](2000) NULL,
  [DateTimeLogged] [datetime] NULL,
  CONSTRAINT [PK_SnifferErrorLog] PRIMARY KEY NONCLUSTERED ([logID])
)
ON [PRIMARY]
GO