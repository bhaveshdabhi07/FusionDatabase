CREATE TABLE [dbo].[ActivityAssignee] (
  [ActivityAssigneeID] [int] IDENTITY,
  [ActivityID] [int] NULL,
  [AssigneeID] [int] NULL,
  CONSTRAINT [PK_ActivityAssignee] PRIMARY KEY CLUSTERED ([ActivityAssigneeID])
)
ON [PRIMARY]
GO