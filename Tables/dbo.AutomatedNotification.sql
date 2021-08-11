CREATE TABLE [dbo].[AutomatedNotification] (
  [AutomatedNotificationID] [bigint] NOT NULL,
  [OriginArea] [varchar](100) NULL,
  [OriginPrimaryKey] [bigint] NULL,
  [OriginUserID] [bigint] NULL,
  [InitialStatusID] [bigint] NULL,
  [NewStatusID] [bigint] NULL,
  [EntityID] [bigint] NULL,
  [EntityContactID] [bigint] NULL,
  [EmailAddresses] [varchar](8000) NULL,
  [Details] [varchar](8000) NULL,
  [AssigneeIDs] [varchar](8000) NULL,
  [DateCreated] [datetime] NULL,
  [IsSent] [bit] NULL,
  [DateSent] [datetime] NULL,
  [Status] [varchar](100) NULL,
  CONSTRAINT [PK_AutomatedNotification] PRIMARY KEY CLUSTERED ([AutomatedNotificationID])
)
ON [PRIMARY]
GO