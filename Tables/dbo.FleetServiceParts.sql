CREATE TABLE [dbo].[FleetServiceParts] (
  [FleetServicePartID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [StockID] [bigint] NULL,
  [Qty] [float] NULL,
  CONSTRAINT [PK_FleetServiceParts] PRIMARY KEY CLUSTERED ([FleetServicePartID])
)
ON [PRIMARY]
GO