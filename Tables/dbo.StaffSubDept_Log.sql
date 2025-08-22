CREATE TABLE [dbo].[StaffSubDept_Log] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [ChangedToDeptID] [int] NULL,
  [CurrentDeptID] [int] NULL,
  [UserID] [int] NULL,
  [EffectiveDate] [datetime] NULL,
  [DateChanged] [datetime] NULL,
  [DPTIsUpdated] [bit] NULL,
  [ChangedFromDeptID] [int] NULL,
  [Department] [varchar](150) NULL,
  [CurrentDepartment] [varchar](150) NULL,
  [ChangeReason] [varchar](250) NULL,
  CONSTRAINT [PK_StaffSubDept_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffSubDept_Log]
  ADD FOREIGN KEY ([ChangedToDeptID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[StaffSubDept_Log]
  ADD FOREIGN KEY ([ChangedFromDeptID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[StaffSubDept_Log]
  ADD FOREIGN KEY ([CurrentDeptID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[StaffSubDept_Log]
  ADD FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[StaffSubDept_Log]
  ADD FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO