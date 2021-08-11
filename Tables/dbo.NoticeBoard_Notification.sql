CREATE TABLE [dbo].[NoticeBoard_Notification] (
  [NotificationID] [int] IDENTITY,
  [NoticeID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_NoticeBoard_Notification] PRIMARY KEY CLUSTERED ([NotificationID])
)
ON [PRIMARY]
GO