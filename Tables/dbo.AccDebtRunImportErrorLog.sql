CREATE TABLE [dbo].[AccDebtRunImportErrorLog] (
  [ErrorID] [int] IDENTITY,
  [ErrorFile] [varchar](8000) NULL,
  [ErrorDateTime] [datetime] NULL,
  [ErrorDescription] [varchar](8000) NULL,
  PRIMARY KEY CLUSTERED ([ErrorID])
)
ON [PRIMARY]
GO