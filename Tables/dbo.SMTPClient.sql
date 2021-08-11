CREATE TABLE [dbo].[SMTPClient] (
  [SMTPClientID] [int] IDENTITY,
  [SMTPClientName] [varchar](50) NULL,
  [SMTPClientHost] [varchar](50) NULL,
  [SMTPClientPort] [varchar](50) NULL,
  [SMTPClientTimeout] [varchar](50) NULL,
  [EnableSsl] [bit] NULL,
  [Username] [varchar](50) NULL,
  [Password] [varchar](50) NULL,
  [ConstraintsID] [int] NULL,
  CONSTRAINT [PK_SMTPClient] PRIMARY KEY CLUSTERED ([SMTPClientID])
)
ON [PRIMARY]
GO