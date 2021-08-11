CREATE TYPE [dbo].[StaffSkillType] AS TABLE (
  [ID] [int] NOT NULL,
  [StaffDetailID] [int] NOT NULL,
  [SkillTypeID] [int] NOT NULL,
  [Description] [nvarchar](500) NULL,
  [InstitutionID] [int] NULL,
  [YearID] [int] NULL,
  [ExperienceID] [int] NULL,
  [RatingID] [int] NULL,
  [QualFilename] [nvarchar](500) NULL,
  [CreatedDate] [datetime] NULL
)
GO