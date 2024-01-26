CREATE TABLE [dbo].[DataImportErrorLog] (
  [LogID] [bigint] IDENTITY,
  [ImportType] [nvarchar](255) NULL,
  [ErrorProcedure] [nvarchar](255) NULL,
  [ErrorMessage] [nvarchar](max) NULL,
  [ErrorLine] [int] NULL,
  [ErrorNumber] [int] NULL,
  [LogDate] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([LogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO