CREATE TABLE [dbo].[Asterisk] (
  [AsteriskID] [int] IDENTITY,
  [Server] [varchar](50) NULL,
  [Port] [int] NULL,
  [Uid] [varchar](50) NULL,
  [Pwd] [varchar](50) NULL,
  [DialOutPrefix] [int] NULL,
  [ConnectTimeoutMS] [int] NULL,
  [MySQLConnectionString] [varchar](500) NULL,
  [MySQLGetCallSQL] [varchar](1000) NULL
)
ON [PRIMARY]
GO