CREATE TABLE [dbo].[AccPrintoutPrefix] (
  [PrintoutPrefixID] [int] IDENTITY,
  [DocType] [varchar](100) NULL,
  [DocPrefix] [varchar](10) NULL,
  CONSTRAINT [PK_AccPrintoutPrefix] PRIMARY KEY CLUSTERED ([PrintoutPrefixID])
)
ON [PRIMARY]
GO