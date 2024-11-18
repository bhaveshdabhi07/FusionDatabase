CREATE TABLE [dbo].[StaffPermit] (
  [ID] [int] IDENTITY,
  [PermitID] [int] NOT NULL,
  [StaffID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffPermit]
  ADD CONSTRAINT [FK_PermitID_StaffPermit] FOREIGN KEY ([PermitID]) REFERENCES [dbo].[Permit] ([ID])
GO

ALTER TABLE [dbo].[StaffPermit]
  ADD CONSTRAINT [FK_StaffID_StaffPermit] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO