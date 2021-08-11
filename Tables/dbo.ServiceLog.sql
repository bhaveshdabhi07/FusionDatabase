CREATE TABLE [dbo].[ServiceLog] (
  [logID] [int] IDENTITY,
  [ActionType] [varchar](150) NULL,
  [ActionPK] [int] NULL,
  [EventDesc] [varchar](8000) NULL,
  [ActionDate] [datetime] NULL,
  CONSTRAINT [PK_ServiceLog] PRIMARY KEY CLUSTERED ([logID])
)
ON [PRIMARY]
GO