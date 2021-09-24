CREATE TABLE [dbo].[UserSkill] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NOT NULL,
  [SkillTypeID] [int] NOT NULL,
  [Description] [nvarchar](500) NULL,
  [InstitutionID] [int] NULL,
  [RatingID] [int] NULL,
  [QualFilename] [nvarchar](500) NULL,
  [CreatedDate] [datetime] NULL,
  [FromDate] [datetime] NULL,
  [ToDate] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [TotalDays] [int] NULL,
  CONSTRAINT [PK_UserSkill] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO