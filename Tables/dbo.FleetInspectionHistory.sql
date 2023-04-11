CREATE TABLE [dbo].[FleetInspectionHistory] (
  [FleetInspectionHistoryID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [InspectedByID] [int] NULL,
  [InspectionStatusID] [int] NULL,
  [InspectionDate] [datetime] NULL,
  [CreatedDate] [datetime] NOT NULL,
  CONSTRAINT [PK_FleetInspectionHistory] PRIMARY KEY CLUSTERED ([FleetInspectionHistoryID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetInspectionHistory]
  ADD CONSTRAINT [FK_FleetInspectionHistory_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO