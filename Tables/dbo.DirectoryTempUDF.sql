CREATE TABLE [dbo].[DirectoryTempUDF] (
  [ID] [int] IDENTITY,
  [Naming] [varchar](8000) NULL,
  CONSTRAINT [PK_DirectoryTempUDF] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO