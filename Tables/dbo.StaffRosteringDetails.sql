CREATE TABLE [dbo].[StaffRosteringDetails] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [RosterConfigID] [int] NOT NULL,
  [StatusID] [int] NOT NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  CONSTRAINT [PK_StaffRosteringDetails] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffRosteringDetails]
  ADD CONSTRAINT [FK_StaffRosteringDetails_Lookup_Status] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffRosteringDetails]
  ADD CONSTRAINT [FK_StaffRosteringDetails_RosterConfig] FOREIGN KEY ([RosterConfigID]) REFERENCES [dbo].[RosterConfig] ([ID])
GO

ALTER TABLE [dbo].[StaffRosteringDetails]
  ADD CONSTRAINT [FK_StaffRosteringDetails_Staff] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO