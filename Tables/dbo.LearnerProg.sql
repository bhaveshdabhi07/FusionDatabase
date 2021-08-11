CREATE TABLE [dbo].[LearnerProg] (
  [LearnerProgID] [int] IDENTITY,
  [UnitStandardType] [varchar](250) NULL,
  [NQFLevel] [varchar](50) NULL,
  [Credits] [varchar](50) NULL,
  [RegStatus] [varchar](50) NULL,
  [RegStartDate] [datetime] NULL,
  [RegEndDate] [datetime] NULL,
  [SAQADecNo] [varchar](50) NULL,
  [USType] [varchar](50) NULL,
  [LastDateEnrol] [datetime] NULL,
  [LastDateAchieve] [datetime] NULL,
  [SAQAUSID] [varchar](50) NULL,
  [USTitle] [varchar](300) NULL,
  [SGBName] [varchar](100) NULL,
  [NSB] [varchar](100) NULL,
  [ProviderName] [varchar](250) NULL,
  [Field] [varchar](250) NULL,
  [SubField] [varchar](250) NULL,
  [ABETField] [varchar](250) NULL,
  CONSTRAINT [PK_LearnerProg] PRIMARY KEY CLUSTERED ([LearnerProgID])
)
ON [PRIMARY]
GO