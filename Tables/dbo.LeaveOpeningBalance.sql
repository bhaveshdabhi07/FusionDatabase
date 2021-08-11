CREATE TABLE [dbo].[LeaveOpeningBalance] (
  [LeaveOpeningBalanceID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [LeaveTypeID] [int] NULL,
  [OpeningBalance] [float] NULL,
  CONSTRAINT [PK_LeaveOpeningBalance] PRIMARY KEY CLUSTERED ([LeaveOpeningBalanceID])
)
ON [PRIMARY]
GO