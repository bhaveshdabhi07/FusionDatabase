CREATE TABLE [dbo].[DirectoryBrand] (
  [DirectoryBrandID] [int] IDENTITY,
  [DirectoryID] [int] NULL,
  [Brand] [varchar](50) NULL,
  [Products] [varchar](900) NULL,
  CONSTRAINT [PK_DirectoryBrand] PRIMARY KEY CLUSTERED ([DirectoryBrandID])
)
ON [PRIMARY]
GO