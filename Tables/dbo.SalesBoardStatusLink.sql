CREATE TABLE [dbo].[SalesBoardStatusLink] (
  [LinkID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [SalesBoardID] [int] NULL,
  [Type] [varchar](10) NULL,
  CONSTRAINT [PK_SalesBoardStatusLink] PRIMARY KEY CLUSTERED ([LinkID])
)
ON [PRIMARY]
GO