CREATE TABLE [dbo].[AccDocApproval] (
  [ID] [int] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NOT NULL,
  [DocType] [varchar](20) NOT NULL,
  [Approver1ID] [int] NULL,
  [Approver2ID] [int] NULL,
  [Approver3ID] [int] NULL,
  [DateApproved] [datetime] NULL,
  [Appr1] [bit] NULL,
  [Appr2] [bit] NULL,
  [Appr3] [bit] NULL,
  CONSTRAINT [PK__AccDoc__9F8B095040110E2A] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccDocApproval]
  ADD CONSTRAINT [FK_AccDocApproval1_User] FOREIGN KEY ([Approver1ID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccDocApproval]
  ADD CONSTRAINT [FK_AccDocApproval2_User] FOREIGN KEY ([Approver2ID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccDocApproval]
  ADD CONSTRAINT [FK_AccDocApproval3_User] FOREIGN KEY ([Approver3ID]) REFERENCES [dbo].[Users] ([UserID])
GO