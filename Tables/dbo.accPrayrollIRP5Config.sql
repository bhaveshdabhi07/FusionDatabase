CREATE TABLE [dbo].[accPrayrollIRP5Config] (
  [IRPID] [int] IDENTITY,
  [TagLocation] [varchar](20) NULL,
  [TagRank] [int] NULL,
  [SARSCode] [varchar](10) NULL,
  [SQLScript] [varchar](8000) NULL,
  PRIMARY KEY CLUSTERED ([IRPID])
)
ON [PRIMARY]
GO