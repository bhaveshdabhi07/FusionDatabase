CREATE TABLE [dbo].[SnifferEmails] (
  [emailID] [int] IDENTITY,
  [email] [nvarchar](200) NULL,
  [IMAPServer] [nvarchar](200) NULL,
  [IMAPServerPort] [nvarchar](50) NULL,
  [IMAPUseSSL] [bit] NULL,
  [IMAPAuthenticate] [bit] NULL,
  [IMAPUsername] [nvarchar](200) NULL,
  [IMAPPassword] [nvarchar](200) NULL,
  CONSTRAINT [PK_SnifferEmails] PRIMARY KEY CLUSTERED ([emailID])
)
ON [PRIMARY]
GO