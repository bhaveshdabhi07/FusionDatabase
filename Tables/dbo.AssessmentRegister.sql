CREATE TABLE [dbo].[AssessmentRegister] (
  [AssessmentRegisterID] [bigint] IDENTITY,
  [AssessmentRegisterTypeID] [int] NULL,
  [RegisterDescription] [varchar](500) NULL,
  [Price] [varchar](100) NULL,
  [Model] [varchar](500) NULL,
  [Description] [varchar](500) NULL,
  [DateCreated] [datetime] NULL,
  [DateLastModified] [datetime] NULL,
  [CreatedByID] [int] NULL,
  [ModifiedByID] [int] NULL,
  [Deleted] [bit] NULL,
  CONSTRAINT [PK_AssessmentRegister] PRIMARY KEY CLUSTERED ([AssessmentRegisterID])
)
ON [PRIMARY]
GO