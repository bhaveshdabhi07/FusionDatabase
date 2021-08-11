CREATE TABLE [dbo].[AccEntityDiscount] (
  [EntityDiscountID] [bigint] IDENTITY,
  [DiscountDescription] [varchar](100) NULL,
  [DiscountType] [int] NULL,
  [DiscountPercent] [float] NULL,
  [DiscountFixed] [float] NULL,
  [BreakPointType] [int] NULL,
  [MinQty] [float] NULL,
  [MinAmt] [float] NULL,
  [EntityID] [int] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [AddHandlingFee] [bit] NULL,
  [HandlingFeePercent] [float] NULL,
  CONSTRAINT [PK_AccEntityDiscount] PRIMARY KEY CLUSTERED ([EntityDiscountID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccEntityDiscount_EntityID]
  ON [dbo].[AccEntityDiscount] ([EntityID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccEntityDiscount]
  ADD CONSTRAINT [FK_AccEntityDiscount_AccEntityDiscount_EntityID] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO