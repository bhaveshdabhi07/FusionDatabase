CREATE TABLE [dbo].[AssessmentLog] (
  [LogID] [int] IDENTITY,
  [LogDate] [datetime] NULL,
  [UserID] [int] NULL,
  [OriginalValue] [varchar](200) NULL,
  [CurrentValue] [varchar](200) NULL,
  [AssessmentID] [int] NULL,
  [EntityID] [int] NULL,
  [OrderID] [int] NULL,
  [RiskAssessmentID] [int] NULL,
  [AssessmentType] [varchar](250) NULL
)
ON [PRIMARY]
GO