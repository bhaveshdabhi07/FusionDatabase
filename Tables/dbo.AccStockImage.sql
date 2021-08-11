CREATE TABLE [dbo].[AccStockImage] (
  [AccStockImageID] [int] IDENTITY,
  [AccStockID] [int] NULL,
  [ImagePath] [nvarchar](max) NULL,
  [IsExplosionDiagram] [bit] NULL,
  [ImageCategoryID] [int] NULL,
  CONSTRAINT [PK_AccStockImage] PRIMARY KEY CLUSTERED ([AccStockImageID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO