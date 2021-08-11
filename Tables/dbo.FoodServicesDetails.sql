CREATE TABLE [dbo].[FoodServicesDetails] (
  [FoodServicesID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityDivisionID] [int] NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Qty] [float] NULL,
  [UserID] [int] NULL,
  [StockID] [int] NULL,
  [LinkedJobID] [int] NULL,
  [MenuID] [int] NULL,
  [BreakfastQTY] [int] NULL,
  [LunchQTY] [int] NULL,
  [DinnerQTY] [int] NULL,
  [NShiftQTY] [int] NULL,
  [OrderTypeID] [int] NULL,
  [Completed] [bit] NULL,
  CONSTRAINT [PK_FoodServicesDetails] PRIMARY KEY CLUSTERED ([FoodServicesID])
)
ON [PRIMARY]
GO