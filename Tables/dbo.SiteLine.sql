CREATE TABLE [dbo].[SiteLine] (
  [SiteLineID] [int] IDENTITY,
  [SiteID] [int] NULL,
  [LineName] [nvarchar](max) NULL,
  [LineID] [int] NULL,
  CONSTRAINT [PK_SiteLine] PRIMARY KEY CLUSTERED ([SiteLineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO