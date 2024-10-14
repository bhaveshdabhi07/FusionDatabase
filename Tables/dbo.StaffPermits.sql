CREATE TABLE [dbo].[StaffPermits] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [PermitTypeID] [int] NOT NULL,
  [PermitValue] [varchar](100) NULL,
  [ExpiryDate] [date] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffPermits]
  ADD CONSTRAINT [FK_StaffPermit_Lookup] FOREIGN KEY ([PermitTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffPermits]
  ADD CONSTRAINT [FK_StaffPermit_Staff] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO