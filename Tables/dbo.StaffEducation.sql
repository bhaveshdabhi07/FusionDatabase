CREATE TABLE [dbo].[StaffEducation] (
  [StaffEducationId] [int] IDENTITY,
  [StaffDetailsId] [int] NULL,
  [Type] [varchar](500) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Qualification] [nvarchar](max) NULL,
  [NameOfInstitutions] [nvarchar](max) NULL,
  [FilePath] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffEducation] PRIMARY KEY CLUSTERED ([StaffEducationId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO