CREATE TABLE [dbo].[CourseScheduleEnrolement] (
  [CourseScheduleEnrolementID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [LearnerID] [int] NULL,
  [Date] [datetime] NULL,
  [CourseScheduleID] [int] NULL,
  [Notes] [text] NULL,
  [Cancelled] [bit] NULL,
  [Reason] [varchar](50) NULL,
  [DOCID] [int] NULL,
  [Renew] [bit] NULL,
  [BatchID] [int] NULL,
  [Processed] [bit] NULL,
  [ReAssessment] [bit] NULL,
  [ReAssessmentDate] [datetime] NULL,
  [CourseCompanyID] [int] NULL,
  CONSTRAINT [PK_CourseScheduleEnrolement] PRIMARY KEY CLUSTERED ([CourseScheduleEnrolementID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO