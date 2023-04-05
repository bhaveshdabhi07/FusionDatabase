CREATE TABLE [dbo].[FleetInsuranceClaim] (
  [FleetInsuranceClaimID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [FleetClaimTypeID] [int] NULL,
  [ClaimDate] [datetime] NULL,
  [FleetClaimStatusID] [int] NULL,
  [RepairCost] [decimal](18, 2) NULL,
  [ExcessAmount] [decimal](18, 2) NULL,
  [ClaimDescription] [nvarchar](max) NULL,
  CONSTRAINT [PK_FleetInsuranceClaim] PRIMARY KEY CLUSTERED ([FleetInsuranceClaimID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetInsuranceClaim]
  ADD CONSTRAINT [FK_FleetInsuranceClaim_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO