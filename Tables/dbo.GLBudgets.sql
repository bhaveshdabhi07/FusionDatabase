CREATE TABLE [dbo].[GLBudgets] (
  [GLBudgetID] [int] IDENTITY,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Period] [varchar](50) NULL,
  [IncExp] [varchar](50) NULL,
  [UsePeriod] [int] NULL,
  PRIMARY KEY CLUSTERED ([GLBudgetID])
)
ON [PRIMARY]
GO