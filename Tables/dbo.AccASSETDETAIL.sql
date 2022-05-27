CREATE TABLE [dbo].[AccASSETDETAIL] (
  [AssetDetailID] [int] IDENTITY NOT FOR REPLICATION,
  [AssetID] [int] NULL,
  [SchedDate] [datetime] NULL,
  [Units] [int] NULL,
  [DepRate] [float] NULL,
  [DepExpense] [money] NULL,
  [CurrentReading] [float] NULL,
  [ChangeSinceLastReading] [float] NULL,
  [NoDepreciation] [bit] NULL,
  [ReportCategoryID] [int] NULL,
  CONSTRAINT [PK_AccASSETDETAIL] PRIMARY KEY CLUSTERED ([AssetDetailID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccASSETDETAIL]
  ADD CONSTRAINT [FK_AccASSETDETAIL_AssetID] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO