CREATE TABLE [dbo].[ProcessFlowEmailReminders] (
  [ID] [int] IDENTITY,
  [Area] [varchar](50) NULL,
  [AreaID] [int] NULL,
  [StatusID] [int] NULL,
  [LastEmailDateTime] [datetime] NULL,
  [TicketSeverityID] [int] NULL,
  CONSTRAINT [PK_ProcessFlowEmailReminders] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO