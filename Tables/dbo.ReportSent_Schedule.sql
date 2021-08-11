CREATE TABLE [dbo].[ReportSent_Schedule] (
  [ReportSentScheduleID] [bigint] IDENTITY,
  [ReportscheduleID] [bigint] NOT NULL,
  [ReportDate] [datetime] NULL,
  [Issent] [bit] NULL,
  [SentDateTime] [datetime] NULL,
  [EID] [bigint] NULL,
  [StaffID] [bigint] NULL,
  [ReportStaffID] [bigint] NULL,
  [ReportEEID] [bigint] NULL,
  [ScheduledID] [bigint] NULL,
  CONSTRAINT [PK_ReportSent_Schedule] PRIMARY KEY CLUSTERED ([ReportSentScheduleID])
)
ON [PRIMARY]
GO