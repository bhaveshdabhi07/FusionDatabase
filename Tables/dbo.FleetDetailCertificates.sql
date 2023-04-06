CREATE TABLE [dbo].[FleetDetailCertificates] (
  [FleetDetailCertificateID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [FleetCertificateStatusID] [int] NULL,
  CONSTRAINT [PK_FleetDetailCertificates] PRIMARY KEY CLUSTERED ([FleetDetailCertificateID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetDetailCertificates]
  ADD CONSTRAINT [FK_FleetDetailCertificates_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO