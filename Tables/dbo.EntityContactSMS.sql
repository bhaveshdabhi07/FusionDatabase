CREATE TABLE [dbo].[EntityContactSMS] (
  [SMSID] [int] IDENTITY,
  [EntityContactID] [int] NULL,
  [Message] [varchar](500) NULL,
  [DateCreated] [datetime] NULL,
  [Sent] [bit] NULL,
  [SentBy] [int] NULL,
  [IsReply] [bit] NULL,
  [ReplyID] [varchar](100) NULL,
  [IsStaff] [bit] NULL,
  [CreditsRemaining] [varchar](50) NULL,
  [isRead] [bit] NULL,
  [SMSType] [varchar](500) NULL,
  [OptionID] [bit] NULL,
  [CusomerID] [varchar](30) NULL,
  [ProblemID] [int] NULL,
  CONSTRAINT [PK_EntityContactSMS] PRIMARY KEY CLUSTERED ([SMSID])
)
ON [PRIMARY]
GO