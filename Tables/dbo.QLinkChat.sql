CREATE TABLE [dbo].[QLinkChat] (
  [ChatID] [int] IDENTITY,
  [ContactID] [int] NULL,
  [UserID] [int] NULL,
  [DocID] [int] NULL,
  [Comment] [nvarchar](max) NULL,
  [Date] [datetime] NULL,
  [PostType] [int] NULL,
  CONSTRAINT [PK_QLinkChat] PRIMARY KEY CLUSTERED ([ChatID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO