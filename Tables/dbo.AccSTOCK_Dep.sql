CREATE TABLE [dbo].[AccSTOCK_Dep] (
  [AccSTOCK_DepID] [int] IDENTITY NOT FOR REPLICATION,
  [PriStockID] [int] NULL,
  [DepStockID] [int] NULL,
  [DepSellingQTY] [float] NULL,
  [DepSplitQty] [float] NULL,
  [DepSplitLength] [float] NULL,
  [WastagePerc] [float] NULL,
  [IsActive] [bit] NULL,
  [Strength] [float] NULL,
  [Wastage] [float] NULL,
  [PriceCategoryID] [int] NULL,
  [RoundUp] [bit] NULL,
  [RoundUpByproductStockID] [int] NULL,
  [DepSplitWidth] [float] NULL,
  [ExcludeSubComponents] [bit] NULL,
  [DepSplitHeight] [float] NULL,
  [B2BRank] [int] NULL,
  [IsSalesKit] [bit] NULL,
  PRIMARY KEY CLUSTERED ([AccSTOCK_DepID])
)
ON [PRIMARY]
GO