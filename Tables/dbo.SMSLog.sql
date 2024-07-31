CREATE TABLE [dbo].[SMSLog] (
  [SMSLogID] [int] IDENTITY NOT FOR REPLICATION,
  [SMSMsg] [varchar](8000) NULL,
  [SMSTime] [datetime] NULL,
  [SMSNumber] [varchar](50) NULL,
  [SMSUserID] [int] NULL,
  [Module] [varchar](500) NULL,
  [DocID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_SMSLog] PRIMARY KEY CLUSTERED ([SMSLogID])
)
ON [PRIMARY]
GO