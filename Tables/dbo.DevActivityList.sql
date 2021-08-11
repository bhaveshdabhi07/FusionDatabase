CREATE TABLE [dbo].[DevActivityList] (
  [DevActivListID] [int] IDENTITY,
  [DeveloperID] [int] NULL,
  [ClientActivityListID] [int] NULL,
  PRIMARY KEY CLUSTERED ([DevActivListID])
)
ON [PRIMARY]
GO