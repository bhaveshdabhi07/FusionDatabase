CREATE TABLE [dbo].[AccStaffCommStockSubType] (
  [StaffCommSubTypeID] [bigint] IDENTITY,
  [StaffCommID] [bigint] NULL,
  [StockSubTypeID] [int] NULL,
  CONSTRAINT [PK_AccStaffCommStockSubType] PRIMARY KEY CLUSTERED ([StaffCommSubTypeID])
)
ON [PRIMARY]
GO