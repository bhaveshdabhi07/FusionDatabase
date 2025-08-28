CREATE TABLE [dbo].[AccSecurity] (
  [SecurityID] [int] IDENTITY NOT FOR REPLICATION,
  [DocType] [varchar](100) NULL,
  [MaxValue] [money] NULL,
  [UserList] [varchar](2000) NULL,
  [MinValue] [money] NULL,
  [Approver1ID] [int] NULL,
  [Approver1Status] [varchar](50) NULL,
  [Approver2ID] [int] NULL,
  [Approver2Status] [varchar](50) NULL,
  [Approver3ID] [int] NULL,
  [Approver3Status] [varchar](50) NULL,
  [FlowStartStatus] [varchar](50) NULL,
  [LookupID] [int] NULL,
  CONSTRAINT [PK__AccSecur__9F8B095040110E2A] PRIMARY KEY CLUSTERED ([SecurityID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccSecurity]
  ADD CONSTRAINT [FK_AccSecurity_Lookup] FOREIGN KEY ([LookupID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccSecurity]
  ADD CONSTRAINT [FK_Approver1_User] FOREIGN KEY ([Approver1ID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccSecurity]
  ADD CONSTRAINT [FK_Approver2_User] FOREIGN KEY ([Approver2ID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccSecurity]
  ADD CONSTRAINT [FK_Approver3_User] FOREIGN KEY ([Approver3ID]) REFERENCES [dbo].[Users] ([UserID])
GO