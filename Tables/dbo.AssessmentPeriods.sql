CREATE TABLE [dbo].[AssessmentPeriods] (
  [AssPeriodID] [int] IDENTITY,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [PNumber] [int] NOT NULL,
  [IsClosed] [bit] NULL,
  CONSTRAINT [PK_AssessmentPeriods] PRIMARY KEY CLUSTERED ([AssPeriodID])
)
ON [PRIMARY]
GO