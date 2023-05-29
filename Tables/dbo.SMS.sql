CREATE TABLE [dbo].[SMS] (
  [SmsId] [int] IDENTITY,
  [Message] [varchar](500) NULL,
  [Cell] [varchar](50) NULL,
  [Type] [varchar](50) NULL,
  [SendTime] [datetime] NOT NULL,
  [UniqueID] [varchar](100) NULL,
  [Sent] [bit] NOT NULL,
  [EntityContactID] [int] NULL,
  [Company] [varchar](250) NULL,
  [Contact] [varchar](250) NULL,
  CONSTRAINT [PK_SMS] PRIMARY KEY CLUSTERED ([SmsId])
)
ON [PRIMARY]
GO