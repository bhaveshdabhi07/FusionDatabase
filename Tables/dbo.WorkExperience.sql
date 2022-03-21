CREATE TABLE [dbo].[WorkExperience] (
  [WorkExperienceID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [Company] [nvarchar](100) NULL,
  [Desgination] [nvarchar](100) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [SectorID] [int] NULL,
  [ExperienceSummary] [nvarchar](max) NULL,
  [Experience] [nvarchar](max) NULL,
  [Outcome] [nvarchar](max) NULL,
  [SkillSummary] [nvarchar](max) NULL,
  CONSTRAINT [PK_WorkExperience] PRIMARY KEY CLUSTERED ([WorkExperienceID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO