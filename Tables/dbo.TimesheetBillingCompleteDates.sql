CREATE TABLE [dbo].[TimesheetBillingCompleteDates] (
  [TimesheetBillingCompleteDateRangeID] [bigint] IDENTITY,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  CONSTRAINT [PK_TimesheetBillingCompleteDates] PRIMARY KEY CLUSTERED ([TimesheetBillingCompleteDateRangeID])
)
ON [PRIMARY]
GO