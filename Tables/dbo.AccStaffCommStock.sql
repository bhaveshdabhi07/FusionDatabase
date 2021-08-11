CREATE TABLE [dbo].[AccStaffCommStock] (
  [StaffCommStockID] [bigint] IDENTITY,
  [StaffCommID] [bigint] NULL,
  [StockID] [int] NULL,
  CONSTRAINT [PK_AccStaffCommStock] PRIMARY KEY CLUSTERED ([StaffCommStockID])
)
ON [PRIMARY]
GO