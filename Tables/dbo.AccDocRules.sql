CREATE TABLE [dbo].[AccDocRules] (
  [DocRulesID] [int] IDENTITY NOT FOR REPLICATION,
  [RuleName] [varchar](50) NULL,
  [RuleDescription] [varchar](255) NULL,
  [ReduceByPerc] [float] NULL,
  [AdjustStock] [bit] NULL
)
ON [PRIMARY]
GO