CREATE TABLE [dbo].[AccAssetRevalue] (
  [RevalueAssetID] [int] IDENTITY,
  [AssetID] [int] NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [NewValue] [money] NULL,
  [NewLifespan] [int] NULL,
  [EffectiveDate] [datetime] NULL
)
ON [PRIMARY]
GO