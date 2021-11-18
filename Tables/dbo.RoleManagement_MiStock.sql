CREATE TABLE [dbo].[RoleManagement_MiStock] (
  [ID] [int] IDENTITY,
  [UserLevel] [varchar](250) NULL,
  [SalesOrder] [bit] NULL,
  [Validate] [bit] NULL,
  [PurchaseOrders] [bit] NULL,
  [StockTake] [bit] NULL,
  [CreatedBy] [int] NULL,
  [StockTransfer] [bit] NULL,
  [UserLevelID] [int] NULL,
  CONSTRAINT [PK_RoleManagement_MiStock] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO