CREATE TABLE [dbo].[TimesheetBillingCompleteClient] (
  [TimesheetBillingCompleteClientID] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [TimesheetBillingCompleteDateRangeID] [int] NULL,
  CONSTRAINT [PK_TimesheetBillingCompleteClient] PRIMARY KEY CLUSTERED ([TimesheetBillingCompleteClientID])
)
ON [PRIMARY]
GO