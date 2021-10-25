CREATE TABLE [dbo].[NoticeBoard] (
  [NoticeID] [int] IDENTITY,
  [StartDate] [datetime] NULL,
  [ExpDate] [datetime] NULL,
  [Summary] [nvarchar](200) NULL,
  [Details] [nvarchar](max) NULL,
  [Path] [nvarchar](500) NULL,
  [AddedBy] [int] NULL,
  [NoticeType] [int] NULL,
  [NoticeStatus] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [MessageType] [varchar](max) NULL,
  [Hyperlink] [varchar](max) NULL,
  [Division] [varchar](50) NULL,
  [IsRepeatMessage] [bit] NULL,
  [Interval] [varchar](50) NULL,
  [StartTime] [time] NULL,
  [NextDate] [datetime] NULL,
  [HeaderTextColor] [varchar](50) NULL,
  [SendEmailNotification] [bit] NULL,
  [TemplateID] [int] NULL,
  CONSTRAINT [PK_NoticeBoard] PRIMARY KEY CLUSTERED ([NoticeID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO