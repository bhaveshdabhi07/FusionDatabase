CREATE TABLE [dbo].[EntityJobRoleShiftRate] (
  [EntityJobRoleShiftRateID] [int] IDENTITY,
  [EntityJobRoleID] [int] NOT NULL,
  [ShiftTypeID] [int] NOT NULL,
  [PayRate] [decimal](18, 2) NULL,
  [ChargeRate] [decimal](18, 2) NULL,
  [DateRangeID] [int] NULL,
  CONSTRAINT [PK_EntiyJobRoleShiftRate] PRIMARY KEY CLUSTERED ([EntityJobRoleShiftRateID])
)
ON [PRIMARY]
GO