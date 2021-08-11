CREATE TABLE [dbo].[PerformanceBonusMatrix] (
  [PerformanceBonusMatrixID] [int] IDENTITY,
  [Name] [varchar](1000) NULL,
  [FinPercOfTarget] [float] NULL,
  [FinPercOfTFCE] [float] NULL,
  [IndScore] [int] NULL,
  [IndPercOfTFCE] [float] NULL,
  [Role] [int] NULL,
  [Category] [int] NULL,
  [ReportCategory] [int] NULL,
  CONSTRAINT [PK_PerformanceBonusMatrix] PRIMARY KEY CLUSTERED ([PerformanceBonusMatrixID])
)
ON [PRIMARY]
GO