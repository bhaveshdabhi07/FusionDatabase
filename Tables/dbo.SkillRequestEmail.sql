CREATE TABLE [dbo].[SkillRequestEmail] (
  [SkillRequestEmailID] [int] IDENTITY,
  [RequestID] [int] NULL,
  [IsSent] [int] NULL,
  CONSTRAINT [PK_SkillRequestEmail] PRIMARY KEY CLUSTERED ([SkillRequestEmailID])
)
ON [PRIMARY]
GO