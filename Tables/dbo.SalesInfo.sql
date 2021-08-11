CREATE TABLE [dbo].[SalesInfo] (
  [SalesInfoID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ProductID] [int] NULL,
  [MonthlyTarget] [decimal] NULL,
  [AnnualTarget] [decimal] NULL,
  [MonthlyUnits] [decimal] NULL,
  [AnnualUnits] [decimal] NULL,
  [DateModified] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([SalesInfoID])
)
ON [PRIMARY]
GO