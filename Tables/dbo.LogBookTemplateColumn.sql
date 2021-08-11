CREATE TABLE [dbo].[LogBookTemplateColumn] (
  [LogBookTemplateColumnID] [int] IDENTITY,
  [LogBookTemplateID] [int] NULL,
  [ColumnNumber] [int] NULL,
  [ColumnType] [varchar](255) NULL,
  [ColumnList] [varchar](8000) NULL,
  CONSTRAINT [PK_LogBookTemplateColumn] PRIMARY KEY CLUSTERED ([LogBookTemplateColumnID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[LogBookTemplateColumn]
  ADD CONSTRAINT [FK_LogBookTemplateColumn_LogBookTemplateID] FOREIGN KEY ([LogBookTemplateID]) REFERENCES [dbo].[LogBookTemplate] ([LogBookTemplateID])
GO