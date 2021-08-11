CREATE TABLE [dbo].[SalesCommission] (
  [SalesCommissionID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [UnitFrom] [float] NOT NULL,
  [UnitTo] [float] NOT NULL,
  [ValidFrom] [datetime] NOT NULL,
  [ValidTo] [datetime] NOT NULL,
  [Commission] [float] NOT NULL,
  [StockID] [int] NOT NULL,
  CONSTRAINT [PK_SalesCommission] PRIMARY KEY CLUSTERED ([SalesCommissionID])
)
ON [PRIMARY]
GO