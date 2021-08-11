CREATE TABLE [dbo].[AssessmentEmailLog] (
  [LogID] [int] IDENTITY,
  [LogDate] [datetime] NULL,
  [userID] [int] NULL,
  [EmailType] [varchar](200) NULL,
  [AssessmentID] [varchar](200) NULL,
  [EntityID] [int] NULL,
  [OrderID] [int] NULL,
  [FromCompany] [varchar](200) NULL,
  [RiskAssessmentID] [int] NULL,
  [MailSent] [varchar](200) NULL,
  [AssessmentTypeID] [int] NULL,
  [Type] [varchar](200) NULL,
  [CurrentStatus] [varchar](200) NULL,
  [InitialStatus] [varchar](200) NULL,
  [AssignedTo] [varchar](200) NULL,
  CONSTRAINT [PK_AssessmentEmailLog] PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
GO