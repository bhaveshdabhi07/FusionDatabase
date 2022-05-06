CREATE TABLE [dbo].[AccAssetReportCategory_Log] (
  [AssRepCatLogID] [bigint] IDENTITY,
  [AssetID] [bigint] NOT NULL,
  [ChangedBy] [int] NULL,
  [ChangedFrom] [int] NULL,
  [ChangedTo] [int] NULL,
  [DateChanged] [datetime] NULL,
  [EffectiveDate] [datetime] NULL,
  CONSTRAINT [PK_AccAssetReportCategory_Log] PRIMARY KEY CLUSTERED ([AssRepCatLogID])
)
ON [PRIMARY]
GO