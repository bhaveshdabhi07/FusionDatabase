CREATE TABLE [dbo].[RosterStaffAllocationConfig] (
  [ID] [int] IDENTITY,
  [RosterConfigID] [int] NOT NULL,
  [StaffID] [int] NOT NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  CONSTRAINT [PK_RosterStaffAllocationConfig] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[RosterStaffAllocationConfig]
  ADD CONSTRAINT [FK_RosterStaffAllocationConfig_RosterConfig] FOREIGN KEY ([RosterConfigID]) REFERENCES [dbo].[RosterConfig] ([ID])
GO

ALTER TABLE [dbo].[RosterStaffAllocationConfig]
  ADD CONSTRAINT [FK_RosterStaffAllocationConfig_Staff] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO