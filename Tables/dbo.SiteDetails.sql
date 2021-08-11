CREATE TABLE [dbo].[SiteDetails] (
  [SiteID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [StatusID] [int] NULL,
  [Email] [nvarchar](100) NULL,
  [TelNo] [nvarchar](50) NULL,
  [CellNo] [nvarchar](50) NULL,
  [JobTitle] [int] NULL,
  [SiteName] [nvarchar](50) NULL,
  [Notes] [nvarchar](max) NULL,
  [LastDateRecorded] [datetime] NULL,
  CONSTRAINT [PK_SiteDetails] PRIMARY KEY CLUSTERED ([SiteID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO