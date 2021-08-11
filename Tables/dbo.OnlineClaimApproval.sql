CREATE TABLE [dbo].[OnlineClaimApproval] (
  [ClaimOnlineApprovalID] [bigint] IDENTITY,
  [UserID] [bigint] NULL,
  [ForUserID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([ClaimOnlineApprovalID])
)
ON [PRIMARY]
GO