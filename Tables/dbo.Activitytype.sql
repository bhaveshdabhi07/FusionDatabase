CREATE TABLE [dbo].[Activitytype] (
  [ActivityTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [ActivityType] [varchar](50) NULL,
  [Number] [int] NULL,
  CONSTRAINT [PK_Activitytype] PRIMARY KEY CLUSTERED ([ActivityTypeID])
)
ON [PRIMARY]
GO