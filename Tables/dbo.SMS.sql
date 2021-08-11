CREATE TABLE [dbo].[SMS] (
  [SmsId] [int] IDENTITY,
  [Message] [varchar](500) NOT NULL,
  [Cell] [varchar](50) NOT NULL,
  [Type] [varchar](50) NOT NULL,
  [SendTime] [datetime] NOT NULL,
  [UniqueID] [varchar](100) NOT NULL,
  [Sent] [bit] NOT NULL,
  [EntityContactID] [int] NULL,
  [Company] [varchar](250) NULL,
  [Contact] [varchar](250) NULL,
  CONSTRAINT [PK_SMS] PRIMARY KEY CLUSTERED ([SmsId])
)
ON [PRIMARY]
GO