CREATE TABLE [dbo].[MobileAPP_PushMessages] (
  [MessageID] [bigint] IDENTITY,
  [Title] [varchar](150) NULL,
  [Body] [nvarchar](max) NULL,
  [CreateDateTime] [datetime] NULL,
  [ByUserID] [int] NULL,
  [ForUserID] [int] NULL,
  [SendDateTime] [datetime] NULL,
  [IsForJobsApp] [bit] NOT NULL,
  [IsRepeatMessage] [bit] NULL,
  [Interval] [varchar](50) NULL,
  [StartTime] [time] NULL,
  [NextDate] [datetime] NULL,
  [IsMailMessage] [bit] NULL,
  [TemplateID] [int] NULL,
  [CCMailIDs] [varchar](max) NULL,
  [FromUserID] [int] NULL,
  CONSTRAINT [PK_MobileAPP_PushMessages] PRIMARY KEY CLUSTERED ([MessageID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO