CREATE TABLE [dbo].[Messaging_Archive] (
  [MessagingID] [bigint] IDENTITY,
  [SendEmail] [bit] NULL,
  [SendSMS] [bit] NULL,
  [SendTo] [varchar](4000) COLLATE Latin1_General_BIN NULL,
  [SentFrom] [varchar](4000) COLLATE Latin1_General_BIN NULL,
  [CCTo] [varchar](4000) COLLATE Latin1_General_BIN NULL,
  [MessageSubject] [varchar](8000) COLLATE Latin1_General_BIN NULL,
  [MessageBody] [nvarchar](max) COLLATE Latin1_General_BIN NULL,
  [DateCreated] [datetime] NULL,
  [IsSent] [bit] NULL,
  [FailedToSend] [bit] NULL,
  [LastAttemptDate] [datetime] NULL,
  [SendViaService] [bit] NULL,
  [CreatedByUserID] [int] NULL,
  [EmailID] [varchar](max) COLLATE Latin1_General_BIN NULL,
  [AttachDocument] [bit] NULL,
  [AttachmentFiles] [varchar](max) COLLATE Latin1_General_BIN NULL,
  [FromDocID] [bigint] NULL,
  [FromDocType] [varchar](500) COLLATE Latin1_General_BIN NULL,
  [BCCTo] [varchar](500) COLLATE Latin1_General_BIN NULL,
  [SendWhatsApp] [bit] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO