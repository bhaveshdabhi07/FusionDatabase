CREATE TABLE [dbo].[OutgoingSMs] (
  [MsgID] [bigint] IDENTITY NOT FOR REPLICATION,
  [MsgText] [varchar](160) NULL,
  [MsgTarget] [varchar](12) NULL,
  [MsgStatus] [int] NOT NULL CONSTRAINT [DF_OutgoingSMs_MsgStatus] DEFAULT (0),
  [SMSDate] [datetime] NULL CONSTRAINT [DF_OutgoingSMs_SMSDate] DEFAULT (getdate()),
  CONSTRAINT [PK_OutgoingSMs] PRIMARY KEY CLUSTERED ([MsgID])
)
ON [PRIMARY]
GO