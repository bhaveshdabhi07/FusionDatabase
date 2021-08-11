CREATE TABLE [dbo].[InternalChat] (
  [ChatID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [LinkToSection] [varchar](500) NULL,
  [DocID] [bigint] NULL,
  [ChatTo] [int] NULL,
  [ChatBy] [int] NULL,
  [ChatDate] [datetime] NULL,
  [ChatDescription] [nvarchar](max) NULL,
  [ReplyChatID] [int] NULL,
  CONSTRAINT [PK_InternalChat] PRIMARY KEY CLUSTERED ([ChatID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO