CREATE TABLE [dbo].[TimeLeaveIntergration] (
  [TimeLeaveIntegrationID] [int] IDENTITY,
  [LeaveTypeID] [int] NOT NULL,
  [ModuleID] [int] NOT NULL,
  [UserLevelID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_TimeLeaveIntergration] PRIMARY KEY CLUSTERED ([TimeLeaveIntegrationID])
)
ON [PRIMARY]
GO