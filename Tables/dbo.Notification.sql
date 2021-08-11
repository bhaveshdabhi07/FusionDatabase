CREATE TABLE [dbo].[Notification] (
  [NotificationID] [int] IDENTITY,
  [CreatedBy] [int] NULL,
  [Description] [nvarchar](4000) NULL,
  [Contacts] [nvarchar](500) NULL,
  [ProjectID] [int] NULL,
  [IsSent] [bit] NULL,
  [DateCreated] [datetime] NULL,
  [sent] [bit] NULL,
  CONSTRAINT [PK_Notification] PRIMARY KEY CLUSTERED ([NotificationID])
)
ON [PRIMARY]
GO