CREATE TABLE [dbo].[Project_DateAssignee] (
  [ProjectDateAssigneeID] [int] IDENTITY,
  [ProjectDateID] [int] NULL,
  [AssigneeID] [int] NULL,
  CONSTRAINT [PK_Project_DateAssignee] PRIMARY KEY CLUSTERED ([ProjectDateAssigneeID])
)
ON [PRIMARY]
GO