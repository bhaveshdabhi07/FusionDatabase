CREATE TABLE [dbo].[ProjectAsset] (
  [ProjectAssetID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [AssetID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [ContainerID] [int] NULL,
  [Notes] [varchar](6000) NULL,
  [DivID] [int] NULL,
  [EntityContactID] [int] NULL,
  [EntityID] [int] NULL,
  CONSTRAINT [PK_ProjectAsset] PRIMARY KEY CLUSTERED ([ProjectAssetID])
)
ON [PRIMARY]
GO