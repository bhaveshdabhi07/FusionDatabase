CREATE TYPE [dbo].[TransportCost] AS TABLE (
  [TransportCostID] [bigint] NULL,
  [TransportTypeID] [int] NULL,
  [XAxisZoneID] [int] NULL,
  [YAxizZoneID] [int] NULL,
  [CostPriceEx] [money] NULL
)
GO