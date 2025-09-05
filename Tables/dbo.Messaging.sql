CREATE TABLE [dbo].[Messaging] (
  [MessagingID] [bigint] IDENTITY,
  [SendEmail] [bit] NULL,
  [SendSMS] [bit] NULL,
  [SendTo] [varchar](4000) NULL,
  [SentFrom] [varchar](4000) NULL,
  [MessageSubject] [varchar](8000) NULL,
  [MessageBody] [nvarchar](max) NULL,
  [DateCreated] [datetime] NULL,
  [IsSent] [bit] NULL CONSTRAINT [DF_Messaging_IsSent] DEFAULT (0),
  [FailedToSend] [bit] NULL CONSTRAINT [DF_Messaging_FailedToSend] DEFAULT (0),
  [LastAttemptDate] [datetime] NULL,
  [SendViaService] [bit] NULL CONSTRAINT [DF_Messaging_SendViaService] DEFAULT (1),
  [CreatedByUserID] [int] NULL,
  [EmailID] [varchar](max) NULL,
  [AttachDocument] [bit] NULL,
  [AttachmentFiles] [varchar](max) NULL,
  [FromDocID] [bigint] NULL,
  [FromDocType] [varchar](500) NULL,
  [CCTo] [varchar](4000) NULL,
  [BCCTo] [varchar](500) NULL,
  [SendWhatsApp] [bit] NULL,
  [SendNotification] [bit] NOT NULL DEFAULT (0),
  PRIMARY KEY CLUSTERED ([MessagingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_Messaging_IsSent]
  ON [dbo].[Messaging] ([IsSent])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Messaging_SendViaService]
  ON [dbo].[Messaging] ([SendViaService])
  ON [PRIMARY]
GO