CREATE TABLE [dbo].[ReportScheduleEntity] (
  [ReportEEID] [bigint] IDENTITY,
  [EntityID] [bigint] NULL,
  [ReportID] [bigint] NULL,
  CONSTRAINT [PK_ReportScheduleEntity] PRIMARY KEY CLUSTERED ([ReportEEID])
)
ON [PRIMARY]
GO