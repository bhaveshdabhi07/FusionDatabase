CREATE TABLE [dbo].[EmailReminderServiceActivityLog] (
  [EmailReminderServiceActivityLogID] [int] IDENTITY,
  [TicketID] [int] NULL,
  [ActivityType] [varchar](500) NULL,
  [ActivityDescription] [varchar](4000) NULL,
  [ActivityDateTime] [datetime] NULL,
  [JobID] [bigint] NULL,
  [LeadID] [bigint] NULL,
  [OpportunityID] [bigint] NULL,
  CONSTRAINT [PK_EmailReminderServiceActivityLog] PRIMARY KEY CLUSTERED ([EmailReminderServiceActivityLogID])
)
ON [PRIMARY]
GO