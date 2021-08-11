CREATE TABLE [dbo].[AccBUDGET] (
  [BudgetID] [int] IDENTITY NOT FOR REPLICATION,
  [DivisionID] [int] NULL,
  [DocType] [varchar](50) NULL,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [BudDate] [datetime] NULL,
  [StockID] [int] NULL,
  [Qty] [float] NULL,
  [CostPriceEx] [money] NULL,
  [UnitSellingPriceEx] [money] NULL,
  [TotalSellingPriceEx] [money] NULL,
  [SupplierID] [int] NULL,
  [CEID] [bigint] NULL,
  [JournalID] [int] NULL,
  [IsGLBudget] [bit] NULL,
  [GLReportCategoryID] [int] NULL,
  [GLCode] [int] NULL,
  [Revision] [int] NULL,
  [AccBUDGETRevisionID] [int] NULL,
  CONSTRAINT [PK_AccBUDGET] PRIMARY KEY CLUSTERED ([BudgetID])
)
ON [PRIMARY]
GO