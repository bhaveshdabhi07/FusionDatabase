CREATE TABLE [dbo].[Qualification] (
  [QualificationID] [int] IDENTITY,
  [Field] [varchar](250) NULL,
  [subfield] [varchar](250) NULL,
  [ABETBand] [varchar](250) NULL,
  [MinCredit] [varchar](50) NULL,
  [NQFLevel] [varchar](50) NULL,
  [RegStatus] [varchar](50) NULL,
  [SAQADecNo] [varchar](50) NULL,
  [RegStartDate] [datetime] NULL,
  [RegEndDate] [datetime] NULL,
  [SAQAQualID] [varchar](50) NULL,
  [QualTitle] [varchar](300) NULL,
  [Originator] [varchar](250) NULL,
  [QualAssETQA] [varchar](250) NULL,
  [QualType] [varchar](250) NULL,
  CONSTRAINT [PK_Qualification] PRIMARY KEY CLUSTERED ([QualificationID])
)
ON [PRIMARY]
GO