CREATE TABLE [dbo].[ReportScheduleStaff] (
  [ReportStaffID] [bigint] IDENTITY,
  [StaffID] [bigint] NULL,
  [ReportID] [bigint] NULL,
  CONSTRAINT [PK_ReportScheduleStaff] PRIMARY KEY CLUSTERED ([ReportStaffID])
)
ON [PRIMARY]
GO