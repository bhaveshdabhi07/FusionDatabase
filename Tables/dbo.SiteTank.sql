CREATE TABLE [dbo].[SiteTank] (
  [SiteTankID] [int] IDENTITY,
  [Min] [float] NULL,
  [Max] [float] NULL,
  [TankID] [int] NULL,
  [LineID] [int] NULL,
  [SiteID] [int] NULL,
  [UsageMin] [float] NULL,
  [UsageMax] [float] NULL,
  CONSTRAINT [PK_SiteTank] PRIMARY KEY CLUSTERED ([SiteTankID])
)
ON [PRIMARY]
GO