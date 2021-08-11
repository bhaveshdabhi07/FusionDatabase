CREATE TABLE [dbo].[AccResourceMonthlyView] (
  [MonthlyViewID] [int] IDENTITY,
  [TotalBilling] [decimal] NULL,
  [PRDate] [datetime] NULL,
  [ResourceCost] [decimal] NULL,
  [Profit] [decimal] NULL,
  [MarginPerc] [decimal] NULL,
  [ClientID] [int] NULL,
  [ProjectID] [int] NULL,
  [UserID] [int] NULL,
  [TMBilling] [decimal] NULL,
  [TMBillableHrs] [decimal] NULL,
  [FixedBilling] [decimal] NULL,
  [FBillableHrs] [decimal] NULL,
  [HrsNotBillable] [decimal] NULL,
  [TMNonBillableHrs] [decimal] NULL,
  [TMTimeoffHrs] [decimal] NULL,
  [FTimeoffHrs] [decimal] NULL,
  PRIMARY KEY CLUSTERED ([MonthlyViewID])
)
ON [PRIMARY]
GO