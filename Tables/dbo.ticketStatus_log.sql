CREATE TABLE [dbo].[ticketStatus_log] (
  [ID] [int] IDENTITY,
  [entityID] [int] NULL,
  [StatusID] [int] NULL,
  [TicketID] [int] NULL,
  [tStatus] [nvarchar](max) NULL,
  [Date] [datetime] NULL,
  [userID] [int] NULL,
  [CurrentStatus] [nvarchar](max) NULL,
  [DaysInStatus] [int] NULL,
  [AssignedTo] [int] NULL,
  [SendSMS] [bit] NULL,
  [EmailClient] [bit] NULL,
  [EmailSalesRep] [bit] NULL,
  [EmailAssignee] [bit] NULL,
  [Type] [nvarchar](max) NULL,
  CONSTRAINT [PK_ticketStatus_log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_ticketStatus_log_ticketID]
  ON [dbo].[ticketStatus_log] ([TicketID])
  ON [PRIMARY]
GO