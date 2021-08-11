CREATE TABLE [dbo].[DevActivities] (
  [DevActivID] [int] IDENTITY,
  [DeveloperID] [int] NULL,
  [ClientActivityID] [int] NULL,
  PRIMARY KEY CLUSTERED ([DevActivID])
)
ON [PRIMARY]
GO