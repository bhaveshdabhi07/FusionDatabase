CREATE TABLE [dbo].[LeavePayout] (
  [LeavePayoutID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [NoOfDaysPaidOut] [float] NULL,
  [PayoutDate] [datetime] NULL,
  [PayoutReason] [varchar](1000) NULL,
  [PayoutAmount] [money] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [LastEditedBy] [int] NULL,
  [LastEditedDate] [datetime] NULL,
  [LeaveTypeID] [bigint] NULL,
  [PayrollItemID] [bigint] NULL,
  [EarningID] [bigint] NULL,
  [DeductionID] [bigint] NULL,
  CONSTRAINT [PK_LeavePayout] PRIMARY KEY CLUSTERED ([LeavePayoutID])
)
ON [PRIMARY]
GO