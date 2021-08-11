CREATE TABLE [dbo].[OnlineTimesheetApproval] (
  [TimesheetOnlineID] [bigint] IDENTITY,
  [UserID] [bigint] NULL,
  [ForuserID] [bigint] NULL,
  CONSTRAINT [PK_OnlineTimesheetApproval] PRIMARY KEY CLUSTERED ([TimesheetOnlineID])
)
ON [PRIMARY]
GO