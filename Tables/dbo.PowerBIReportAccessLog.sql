CREATE TABLE [dbo].[PowerBIReportAccessLog] (
  [ID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [PowerBIReportDetailID] [int] NOT NULL,
  [DateTime] [datetime] NOT NULL,
  CONSTRAINT [PK_PowerBIReportAccessLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

CREATE INDEX [NonClusteredIndex-20251125-192754]
  ON [dbo].[PowerBIReportAccessLog] ([DateTime])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[PowerBIReportAccessLog]
  ADD CONSTRAINT [FK_PowerBIReportAccessLog_PowerBIReportDetail] FOREIGN KEY ([PowerBIReportDetailID]) REFERENCES [dbo].[PowerBIReportDetail] ([ID])
GO

ALTER TABLE [dbo].[PowerBIReportAccessLog]
  ADD CONSTRAINT [FK_PowerBIReportAccessLog_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO