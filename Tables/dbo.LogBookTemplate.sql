CREATE TABLE [dbo].[LogBookTemplate] (
  [LogBookTemplateID] [int] IDENTITY,
  [TemplateName] [varchar](255) NULL,
  [ModuleName] [varchar](255) NULL,
  [TypeID] [bigint] NULL,
  [NoOfColumns] [int] NULL,
  [MinimumEntries] [int] NULL,
  CONSTRAINT [PK_LogBookTemplate] PRIMARY KEY CLUSTERED ([LogBookTemplateID])
)
ON [PRIMARY]
GO