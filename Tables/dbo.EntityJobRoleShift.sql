CREATE TABLE [dbo].[EntityJobRoleShift] (
  [EntityJobRoleShiftID] [int] IDENTITY,
  [EntityJobRoleID] [int] NOT NULL,
  [ShiftTypeID] [int] NOT NULL,
  CONSTRAINT [PK_EntityJobRoleShift] PRIMARY KEY CLUSTERED ([EntityJobRoleShiftID])
)
ON [PRIMARY]
GO