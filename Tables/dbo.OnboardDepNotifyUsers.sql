CREATE TABLE [dbo].[OnboardDepNotifyUsers] (
  [NotifyUserID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [DepartmentID] [int] NULL,
  CONSTRAINT [PK_OnboardDepNotifyUsers] PRIMARY KEY CLUSTERED ([NotifyUserID])
)
ON [PRIMARY]
GO