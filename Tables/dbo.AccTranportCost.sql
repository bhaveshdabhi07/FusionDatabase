CREATE TABLE [dbo].[AccTranportCost] (
  [TransportCostID] [bigint] IDENTITY,
  [SupplierID] [int] NULL,
  [XAxisZoneID] [int] NULL,
  [YAxizZoneID] [int] NULL,
  [CostPriceEx] [money] NULL,
  [CostPerKg] [float] NULL,
  [Distance] [float] NULL,
  [Radius] [float] NULL,
  [TransportTypeID] [int] NULL,
  CONSTRAINT [PK_AccTranportCost] PRIMARY KEY CLUSTERED ([TransportCostID])
)
ON [PRIMARY]
GO