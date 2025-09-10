CREATE TABLE [dbo].[SystemNotification] (
  [ID] [int] IDENTITY,
  [ForUserID] [int] NULL,
  [TypeID] [int] NULL,
  [CreatedDate] [datetime] NOT NULL DEFAULT (getdate()),
  [NotificationSubject] [varchar](50) NULL,
  [NotificationBody] [varchar](8000) NULL,
  [Dismissed] [bit] NOT NULL DEFAULT (0),
  [DismissedDate] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[SystemNotification]
  ADD CONSTRAINT [FK_SystemNotification_type] FOREIGN KEY ([TypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[SystemNotification]
  ADD CONSTRAINT [FK_SystemNotification_user] FOREIGN KEY ([ForUserID]) REFERENCES [dbo].[Users] ([UserID])
GO