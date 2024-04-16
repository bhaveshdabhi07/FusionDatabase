CREATE TABLE [dbo].[Onboarding] (
  [OnboardingID] [int] IDENTITY,
  [StaffDetailID] [int] NULL,
  [InterviewBoardID] [int] NULL,
  [StatusID] [int] NULL,
  [InterviewTypeID] [int] NULL,
  [OnboardNextDate] [datetime] NULL,
  [InterviewerID] [int] NULL,
  [IsConverted] [bit] NULL,
  [DepartmentID] [int] NULL,
  [InterviewLocationID] [int] NULL,
  [InterviewComments] [nvarchar](max) NULL,
  [DivID] [int] NULL,
  [IsIDNumberValid] [bit] NULL,
  [TermsCondition] [bit] NULL,
  [AssignedTo] [int] NULL,
  [IsArchived] [bit] NULL,
  [StartDate] [datetime] NULL,
  [StartLocation] [int] NULL,
  [ReportingTo] [int] NULL,
  [Feedback] [nvarchar](max) NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  CONSTRAINT [PK_Onboarding] PRIMARY KEY CLUSTERED ([OnboardingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO