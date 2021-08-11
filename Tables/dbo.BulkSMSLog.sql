CREATE TABLE [dbo].[BulkSMSLog] (
  [SMSID] [int] IDENTITY,
  [SMSDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [SMSMessage] [text] NULL,
  [FromForm] [varchar](500) NULL,
  [FromID] [int] NULL,
  [isReply] [bit] NULL,
  [CellNumber] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([SMSID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO