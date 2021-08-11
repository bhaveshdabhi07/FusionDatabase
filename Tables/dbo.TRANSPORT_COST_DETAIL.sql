CREATE TABLE [dbo].[TRANSPORT_COST_DETAIL] (
  [TransportCostDetailID] [bigint] IDENTITY,
  [DocType] [varchar](1000) NULL,
  [DocID] [bigint] NULL,
  [LineID] [bigint] NULL,
  [TransportCostID] [bigint] NULL,
  [TotalTransportCost] [money] NULL,
  CONSTRAINT [PK_TRANSPORT_COST_DETAIL] PRIMARY KEY CLUSTERED ([TransportCostDetailID])
)
ON [PRIMARY]
GO