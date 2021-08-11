CREATE TABLE [dbo].[GLBudgetItems] (
  [GLBudgetItemID] [int] IDENTITY,
  [GLBudgetID] [int] NULL,
  [GLDate] [datetime] NULL,
  [GLDescription] [varchar](250) NULL,
  [GLValue] [money] NULL,
  [Rank] [int] NULL,
  PRIMARY KEY CLUSTERED ([GLBudgetItemID])
)
ON [PRIMARY]
GO