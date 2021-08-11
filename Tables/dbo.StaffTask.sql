CREATE TABLE [dbo].[StaffTask] (
  [StaffID] [int] IDENTITY,
  [TaskID] [int] NULL,
  [StaffTaskID] [int] NOT NULL,
  CONSTRAINT [PK_StaffTask] PRIMARY KEY CLUSTERED ([StaffID])
)
ON [PRIMARY]
GO