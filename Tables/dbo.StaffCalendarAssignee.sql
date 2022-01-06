CREATE TABLE [dbo].[StaffCalendarAssignee] (
  [StaffCalendarAssigneeID] [int] IDENTITY,
  [StaffCalendarID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_StaffCalendarAssignee] PRIMARY KEY CLUSTERED ([StaffCalendarAssigneeID])
)
ON [PRIMARY]
GO