CREATE TABLE [dbo].[ProcessFlowEventLog] (
  [EventID] [int] IDENTITY,
  [Action] [varchar](150) NULL,
  [ActionDate] [datetime] NULL,
  [EventDesc] [varchar](8000) NULL,
  CONSTRAINT [PK_ProcessFlowEventLog] PRIMARY KEY CLUSTERED ([EventID])
)
ON [PRIMARY]
GO