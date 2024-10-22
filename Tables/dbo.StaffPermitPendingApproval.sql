CREATE TABLE [dbo].[StaffPermitPendingApproval] (
  [ID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [PermitTypeID] [int] NOT NULL,
  [PermitValue] [varchar](100) NULL,
  [ExpiryDate] [datetime] NULL,
  CONSTRAINT [PK_StaffPermitPendingApproval] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffPermitPendingApproval]
  ADD CONSTRAINT [FK_StaffPermitPendingApproval_Lookup] FOREIGN KEY ([PermitTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffPermitPendingApproval]
  ADD CONSTRAINT [FK_StaffPermitPendingApproval_Staff_PendingApproval] FOREIGN KEY ([StaffApprovalPendingID]) REFERENCES [dbo].[Staff_PendingApproval] ([ID])
GO