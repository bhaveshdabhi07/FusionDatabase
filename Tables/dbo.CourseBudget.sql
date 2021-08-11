CREATE TABLE [dbo].[CourseBudget] (
  [BudgetID] [int] IDENTITY,
  [Items] [varchar](100) NULL,
  [IndicativePrice] [money] NULL,
  [Aproved] [bit] NULL,
  [ActualPrice] [money] NULL,
  [DatePurchased] [datetime] NULL,
  [CourseID] [int] NULL
)
ON [PRIMARY]
GO