CREATE TABLE [dbo].[onlineSkillApproval] (
  [SkillApprovalID] [bigint] IDENTITY,
  [UserID] [bigint] NULL,
  [ForUserID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([SkillApprovalID])
)
ON [PRIMARY]
GO