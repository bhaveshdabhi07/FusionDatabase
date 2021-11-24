CREATE TABLE [dbo].[Education] (
  [EducationId] [int] IDENTITY,
  [StaffID] [int] NULL,
  [Type] [varchar](500) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Qualification] [nvarchar](max) NULL,
  [NameOfInstitutions] [nvarchar](max) NULL,
  CONSTRAINT [PK_Education] PRIMARY KEY CLUSTERED ([EducationId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO