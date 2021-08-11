CREATE TABLE [dbo].[UserTargetTemp] (
  [LineID] [int] IDENTITY,
  [CalcScore] [float] NULL,
  [UserID] [int] NULL,
  [User] [varchar](100) NULL,
  [Activity] [varchar](500) NULL,
  [PeriodType] [varchar](50) NULL,
  [Target] [float] NULL,
  [Actual] [float] NULL,
  [Variance] [float] NULL,
  [weight] [float] NULL
)
ON [PRIMARY]
GO