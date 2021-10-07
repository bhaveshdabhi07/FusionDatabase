CREATE TABLE [dbo].[StaffOnboardPositions] (
  [OnboardPositionID] [int] IDENTITY,
  [PositionName] [varchar](5000) NULL,
  [Description] [nvarchar](max) NULL,
  [LogoFileName] [varchar](5000) NULL,
  [ReviewTemplateID] [int] NULL,
  [IsActive] [bit] NULL,
  [DepartmentID] [int] NULL,
  [InterviewTemplateID] [int] NULL,
  [JobCode] [varchar](5000) NULL,
  CONSTRAINT [PK_StaffOnboardPositions] PRIMARY KEY CLUSTERED ([OnboardPositionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO