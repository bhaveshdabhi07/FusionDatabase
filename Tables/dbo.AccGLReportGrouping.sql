CREATE TABLE [dbo].[AccGLReportGrouping] (
  [GLReportGroupingID] [int] IDENTITY,
  [DivisionID] [int] NULL,
  [GLReportGroupID] [int] NULL,
  [AccGLCodeID] [int] NULL,
  PRIMARY KEY CLUSTERED ([GLReportGroupingID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccGLReportGrouping]
  ADD FOREIGN KEY ([AccGLCodeID]) REFERENCES [dbo].[AccGLCode] ([GLCodeID])
GO

ALTER TABLE [dbo].[AccGLReportGrouping]
  ADD FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AccGLReportGrouping]
  ADD FOREIGN KEY ([GLReportGroupID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO