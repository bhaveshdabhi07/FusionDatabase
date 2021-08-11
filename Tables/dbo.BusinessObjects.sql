CREATE TABLE [dbo].[BusinessObjects] (
  [Object] [varchar](20) NOT NULL,
  [ParentObject] [varchar](20) NULL,
  [SQLTemplate] [varchar](500) NULL,
  [KeyFieldList] [varchar](100) NULL,
  [DisplayInterface] [varchar](50) NULL,
  [CUIDFieldName] [varchar](50) NULL,
  [CUIDCodeFieldName] [varchar](50) NULL,
  [QuickFindSQL] [varchar](8000) NULL,
  [QuickFindPrompt] [varchar](500) NULL,
  [QuickFindIDbased] [bit] NULL,
  CONSTRAINT [PK_BusinessObjects] PRIMARY KEY CLUSTERED ([Object])
)
ON [PRIMARY]
GO