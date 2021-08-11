CREATE TABLE [dbo].[Risk_AssessmentNo] (
  [ID] [int] IDENTITY,
  [RiskAssessmentID] [int] NULL,
  [AssessmentTypeID] [int] NULL,
  [Prefix] [varchar](50) NULL,
  [Date] [datetime] NULL,
  [Number] [int] NULL,
  [isOld] [bit] NULL,
  [NewDate] [nvarchar](50) NULL,
  CONSTRAINT [PK_Risk_AssessmentNo] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO