CREATE TABLE [dbo].[DirectoryTemp_Print] (
  [ID] [int] IDENTITY,
  [DirectoryData] [varchar](8000) NULL,
  [DirectoryID] [int] NULL,
  CONSTRAINT [PK_DirectoryTemp_Print] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO