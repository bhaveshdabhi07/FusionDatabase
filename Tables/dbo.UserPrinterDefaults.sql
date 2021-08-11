CREATE TABLE [dbo].[UserPrinterDefaults] (
  [UserPrinterDefaultID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [DocumentType] [varchar](1000) NOT NULL,
  [DefaultPrinterName] [varchar](4000) NOT NULL,
  CONSTRAINT [PK_UserPrinterDefaults] PRIMARY KEY CLUSTERED ([UserPrinterDefaultID])
)
ON [PRIMARY]
GO