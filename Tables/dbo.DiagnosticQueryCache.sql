CREATE TABLE [dbo].[DiagnosticQueryCache] (
  [ID] [int] IDENTITY,
  [Query] [varchar](max) NOT NULL CONSTRAINT [DF_DiagnosticQueryCache_Query] DEFAULT ('')
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO