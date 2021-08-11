CREATE TABLE [dbo].[QuestionareTemplates] (
  [QuestionareID] [int] IDENTITY,
  [Templatename] [varchar](50) NULL,
  CONSTRAINT [PK_QuestionareTemplates] PRIMARY KEY CLUSTERED ([QuestionareID])
)
ON [PRIMARY]
GO