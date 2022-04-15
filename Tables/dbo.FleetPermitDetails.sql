CREATE TABLE [dbo].[FleetPermitDetails] (
  [PermitID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [Country] [varchar](5000) NULL,
  [ExpiryDate] [datetime] NULL,
  CONSTRAINT [PK_FleetPermitDetails] PRIMARY KEY CLUSTERED ([PermitID])
)
ON [PRIMARY]
GO