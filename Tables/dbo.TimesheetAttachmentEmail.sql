CREATE TABLE [dbo].[TimesheetAttachmentEmail] (
  [TimesheetAttachmentEmailID] [int] IDENTITY,
  [TimesheetID] [int] NULL,
  [IsSent] [bit] NULL,
  [UserID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([TimesheetAttachmentEmailID])
)
ON [PRIMARY]
GO