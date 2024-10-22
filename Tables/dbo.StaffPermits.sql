CREATE TABLE [dbo].[StaffPermits] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [PermitTypeID] [int] NOT NULL,
  [PermitValue] [varchar](100) NULL,
  [ExpiryDate] [date] NULL,
  [StaffDetailID] [int] NULL,
  CONSTRAINT [PK__StaffPer__3214EC27A72E96CC] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffPermits]
  ADD CONSTRAINT [FK_StaffPermit_Lookup] FOREIGN KEY ([PermitTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffPermits]
  ADD CONSTRAINT [FK_StaffPermit_Staff] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[StaffPermits]
  ADD CONSTRAINT [FK_StaffPermits_StaffDetails] FOREIGN KEY ([StaffDetailID]) REFERENCES [dbo].[StaffDetails] ([StaffDetailsID])
GO