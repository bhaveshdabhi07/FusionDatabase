CREATE TABLE [dbo].[Risk_Bill_Item] (
  [BillDetailID] [bigint] IDENTITY,
  [BillTemplateID] [bigint] NULL,
  [StockID] [int] NULL,
  [MinValue] [float] NULL,
  [HasBreakPoint] [bit] NULL,
  [BreakPointValue] [float] NULL,
  [AfterBreakPointRate] [float] NULL,
  [AfterBreakPointPer] [float] NULL,
  [SetValue] [float] NULL,
  [MaxValue] [float] NULL,
  [BreakPointType] [int] NULL,
  CONSTRAINT [PK_Risk_Bill_Item] PRIMARY KEY CLUSTERED ([BillDetailID])
)
ON [PRIMARY]
GO