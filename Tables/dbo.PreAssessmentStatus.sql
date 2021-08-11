CREATE TABLE [dbo].[PreAssessmentStatus] (
  [ID] [int] IDENTITY,
  [ReviewID] [int] NULL,
  [StaffID] [int] NULL,
  [ReviewerID] [int] NULL,
  [Status] [varchar](50) NULL,
  [DateAdded] [datetime] NULL,
  [Comments] [varchar](100) NULL,
  [OnboardPositionID] [int] NULL,
  CONSTRAINT [PK_PreAssessmentStatus] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO