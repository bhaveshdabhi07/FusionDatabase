CREATE TABLE [dbo].[StaffDetailsPermit] (
  [ID] [int] IDENTITY,
  [PermitID] [int] NOT NULL,
  [StaffID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffDetailsPermit]
  ADD CONSTRAINT [FK_PermitID_StaffDetailsPermit] FOREIGN KEY ([PermitID]) REFERENCES [dbo].[Permit] ([ID])
GO

ALTER TABLE [dbo].[StaffDetailsPermit]
  ADD CONSTRAINT [FK_StaffDetailsID_StaffDetailsPermit] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[StaffDetails] ([StaffDetailsID])
GO