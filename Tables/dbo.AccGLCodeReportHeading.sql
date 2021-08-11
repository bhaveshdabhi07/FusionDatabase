CREATE TABLE [dbo].[AccGLCodeReportHeading] (
  [GLCodeReportHeadingID] [int] IDENTITY,
  [ReportHeading] [varchar](500) NOT NULL,
  [IFRSCode] [varchar](50) NULL,
  [IsIncomeStatement] [bit] NULL,
  [IsReclassifiable] [bit] NULL,
  [IsNonReclassifiable] [bit] NULL,
  [IsContinuingOperations] [bit] NULL,
  [IsDiscontinuedOperations] [bit] NULL,
  [IsBalanceSheet] [bit] NULL,
  [IsCurrent] [bit] NULL,
  [IsNonCurrent] [bit] NULL,
  [IsCashFlow] [bit] NULL,
  [IsOpperatingActivity] [bit] NULL,
  [IsInvestingActivity] [bit] NULL,
  [IsFinancingActivity] [bit] NULL,
  [IsEquity] [bit] NULL,
  CONSTRAINT [PK_AccGLCodeReportHeading] PRIMARY KEY CLUSTERED ([GLCodeReportHeadingID])
)
ON [PRIMARY]
GO