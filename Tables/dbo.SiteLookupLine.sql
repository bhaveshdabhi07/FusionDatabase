CREATE TABLE [dbo].[SiteLookupLine] (
  [SiteLookupLineID] [int] IDENTITY,
  [SiteID] [int] NULL,
  [LineID] [int] NULL,
  CONSTRAINT [PK_SiteLineID] PRIMARY KEY CLUSTERED ([SiteLookupLineID])
)
ON [PRIMARY]
GO