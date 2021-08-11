CREATE TABLE [dbo].[ProjectBudgetQuotes] (
  [ProjBudgetQuoteID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [DocID] [int] NULL,
  CONSTRAINT [PK_ProjectBudgetQuotes] PRIMARY KEY CLUSTERED ([ProjBudgetQuoteID])
)
ON [PRIMARY]
GO