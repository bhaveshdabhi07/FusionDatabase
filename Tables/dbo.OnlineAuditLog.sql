CREATE TABLE [dbo].[OnlineAuditLog] (
  [ID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [UserModuleID] [int] NOT NULL,
  [RecordID] [bigint] NOT NULL,
  [LabelID] [int] NOT NULL,
  [OldValue] [varchar](5000) NULL,
  [NewValue] [varchar](5000) NULL,
  [DateModified] [datetime] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[OnlineAuditLog]
  ADD FOREIGN KEY ([LabelID]) REFERENCES [dbo].[OnlineLabelSetup] ([LabelID])
GO

ALTER TABLE [dbo].[OnlineAuditLog]
  ADD CONSTRAINT [FK__OnlineAud__UserI__7D128946] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[OnlineAuditLog]
  ADD FOREIGN KEY ([UserModuleID]) REFERENCES [dbo].[UserModule] ([UserModuleId])
GO