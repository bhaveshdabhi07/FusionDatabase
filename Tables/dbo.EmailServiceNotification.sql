CREATE TABLE [dbo].[EmailServiceNotification] (
  [NotificationID] [bigint] IDENTITY,
  [Datecreated] [datetime] NOT NULL CONSTRAINT [DF_EmailServiceNotification_Datecreated] DEFAULT (getdate()),
  [Source] [varchar](50) NULL,
  [SourceID] [bigint] NULL,
  [Subject] [varchar](300) NULL,
  [Message] [nvarchar](max) NOT NULL,
  [ToEmail] [nvarchar](max) NULL,
  [FromEmail] [nvarchar](500) NULL,
  [IsSent] [bit] NULL,
  [DateSent] [datetime] NULL,
  [IsEmail] [bit] NULL,
  [BCC] [nvarchar](max) NULL,
  [Attachments] [nvarchar](max) NULL,
  CONSTRAINT [PK_EmailServiceNotification] PRIMARY KEY CLUSTERED ([NotificationID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO