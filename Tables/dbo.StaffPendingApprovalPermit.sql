CREATE TABLE [dbo].[StaffPendingApprovalPermit] (
  [ID] [int] IDENTITY,
  [PermitID] [int] NOT NULL,
  [StaffApprovalPendingID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffPendingApprovalPermit]
  ADD CONSTRAINT [FK_PermitID_StaffPendingApprovalPermit] FOREIGN KEY ([PermitID]) REFERENCES [dbo].[Permit] ([ID])
GO

ALTER TABLE [dbo].[StaffPendingApprovalPermit]
  ADD CONSTRAINT [FK_StaffPendingApprovalID_StaffPendingApprovalPermit] FOREIGN KEY ([StaffApprovalPendingID]) REFERENCES [dbo].[Staff_PendingApproval] ([ID])
GO