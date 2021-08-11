CREATE TYPE [dbo].[TimesheetData] AS TABLE (
  [UniqueGroupID] [bigint] NULL,
  [CapturedDate] [datetime] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [Day] [varchar](1) NULL,
  [HoursDone] [decimal] NULL,
  [EntityID] [int] NULL,
  [DeveloperID] [int] NULL,
  [TimesheetDate] [datetime] NULL,
  [NeedInvoice] [int] NULL
)
GO