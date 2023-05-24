CREATE TABLE [dbo].[tmp_devart_Messaging_Archive] (
  [MessagingID] [bigint] NOT NULL,
  [SendEmail] [bit] NULL,
  [SendSMS] [bit] NULL,
  [SendTo] [varchar](4000) NULL,
  [SentFrom] [varchar](4000) NULL,
  [CCTo] [varchar](4000) NULL,
  [MessageSubject] [varchar](8000) NULL,
  [MessageBody] [nvarchar](max) NULL,
  [DateCreated] [datetime] NULL,
  [IsSent] [bit] NULL,
  [FailedToSend] [bit] NULL,
  [LastAttemptDate] [datetime] NULL,
  [SendViaService] [bit] NULL,
  [CreatedByUserID] [int] NULL,
  [EmailID] [varchar](max) NULL,
  [AttachDocument] [bit] NULL,
  [AttachmentFiles] [varchar](max) NULL,
  [FromDocID] [bigint] NULL,
  [FromDocType] [varchar](500) NULL,
  [BCCTo] [varchar](500) NULL,
  [SendWhatsApp] [bit] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO