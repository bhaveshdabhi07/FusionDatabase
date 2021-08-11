CREATE TABLE [dbo].[ProjectBudget] (
  [BudgetID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [EntityID] [int] NULL,
  [Date] [datetime] NULL,
  [LineID] [int] NULL,
  [BudgetedAmount] [money] NULL,
  [ActualAmount] [money] NULL,
  [BudgetedQTY] [int] NULL,
  [ActualQTY] [int] NULL,
  [BudgetedExpense] [money] NULL,
  [ActualExpense] [money] NULL,
  [BudgetedExpenseQTY] [int] NULL,
  [ActualExpenseQTY] [int] NULL,
  CONSTRAINT [PK_ProjectBudget] PRIMARY KEY CLUSTERED ([BudgetID])
)
ON [PRIMARY]
GO