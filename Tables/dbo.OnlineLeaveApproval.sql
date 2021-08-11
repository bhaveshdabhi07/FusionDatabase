CREATE TABLE [dbo].[OnlineLeaveApproval] (
  [LeaveOnlineApprovalID] [bigint] IDENTITY,
  [UserID] [bigint] NULL,
  [ForUserID] [bigint] NULL,
  CONSTRAINT [PK_OnlineLeaveApproval] PRIMARY KEY CLUSTERED ([LeaveOnlineApprovalID])
)
ON [PRIMARY]
GO