CREATE TABLE [dbo].[TimesheetEmail] (
  [TimesheetEmailID] [int] IDENTITY,
  [UserID] [int] NULL,
  [TimesheetID] [int] NULL,
  [RejectedComment] [nvarchar](800) NULL,
  [RejectedDate] [datetime] NULL,
  [IsSent] [bit] NULL,
  [RejectedBy] [int] NULL,
  CONSTRAINT [PK_TimesheetEmail] PRIMARY KEY CLUSTERED ([TimesheetEmailID])
)
ON [PRIMARY]
GO