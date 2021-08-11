CREATE TABLE [dbo].[OnlineSMTPDetails] (
  [SMTPCat] [varchar](50) NULL,
  [UserID] [int] NULL,
  [SMTPServer] [varchar](100) NULL,
  [SMTPPort] [varchar](50) NULL,
  [SMTPUseSSL] [bit] NULL,
  [SMTPTimeout] [varchar](50) NULL,
  [SMTPUseAuthentication] [bit] NULL,
  [SMTPUsername] [varchar](100) NULL,
  [SMTPFromEmail] [varchar](100) NULL
)
ON [PRIMARY]
GO