CREATE TABLE [dbo].[StaffAsset] (
  [StaffAssetID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [AssetID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Notes] [varchar](1000) NULL,
  [DivID] [int] NULL,
  CONSTRAINT [PK_StaffAssets] PRIMARY KEY CLUSTERED ([StaffAssetID])
)
ON [PRIMARY]
GO