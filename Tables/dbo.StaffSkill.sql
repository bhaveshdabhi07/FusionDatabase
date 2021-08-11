CREATE TABLE [dbo].[StaffSkill] (
  [ID] [int] IDENTITY,
  [StaffDetailID] [int] NOT NULL,
  [SkillTypeID] [int] NOT NULL,
  [Description] [nvarchar](500) NULL,
  [InstitutionID] [int] NULL,
  [RatingID] [int] NULL,
  [QualFilename] [nvarchar](500) NULL,
  [CreatedDate] [datetime] NULL,
  [FromDate] [datetime] NULL,
  [ToDate] [datetime] NULL,
  CONSTRAINT [PK_StaffSkill] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO