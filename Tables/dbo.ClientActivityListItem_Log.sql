CREATE TABLE [dbo].[ClientActivityListItem_Log] (
  [ID] [int] IDENTITY,
  [ClientActivityListItemID] [int] NULL,
  [Status] [varchar](150) NULL,
  [Date] [datetime] NULL,
  [userID] [int] NULL,
  [CurrentStatus] [varchar](150) NULL,
  [DaysInStatus] [int] NULL,
  [AssignedToID] [int] NULL
)
ON [PRIMARY]
GO