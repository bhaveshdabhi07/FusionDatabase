CREATE TABLE [dbo].[PreAssessmentComments] (
  [ID] [int] IDENTITY,
  [CreatedByID] [int] NULL,
  [KeyPerformanceID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateModifiedDate] [datetime] NULL,
  [ModifiedByID] [int] NULL,
  [Rating] [varchar](50) NULL,
  [Comments] [varchar](5000) NULL,
  [StaffID] [int] NULL,
  [ReviewerID] [int] NULL,
  [Score] [decimal](18, 2) NULL,
  [Comments2] [varchar](50) NULL,
  [RatingID] [int] NULL,
  [ReviewAreaID] [int] NULL,
  [IsReviewer] [bit] NOT NULL,
  [MeasureUnit] [varchar](255) NULL,
  [IsCollaborator] [bit] NULL,
  [OnboardPositionID] [int] NULL,
  CONSTRAINT [PK__PreAssessmentComments__5F5FC8C9] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO