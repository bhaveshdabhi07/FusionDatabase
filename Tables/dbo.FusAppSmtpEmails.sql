CREATE TABLE [dbo].[FusAppSmtpEmails] (
  [emailID] [int] IDENTITY,
  [email] [nvarchar](200) NULL,
  [SmtpServer] [nvarchar](200) NULL,
  [SmtpServerPort] [nvarchar](50) NULL,
  [SmtpUseSSL] [bit] NULL,
  [SmtpAuthenticate] [bit] NULL,
  [SmtpUsername] [nvarchar](200) NULL,
  [SmtpPassword] [nvarchar](200) NULL
)
ON [PRIMARY]
GO