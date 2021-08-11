CREATE TABLE [dbo].[PayrollSecurityStaff] (
  [PayrollSecurityStaffID] [int] IDENTITY,
  [UserID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_PayrollSecurityStaff] PRIMARY KEY CLUSTERED ([PayrollSecurityStaffID])
)
ON [PRIMARY]
GO