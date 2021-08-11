CREATE TABLE [dbo].[Tank] (
  [TankID] [int] IDENTITY,
  [SiteID] [int] NULL,
  [LineID] [int] NULL,
  [Name] [nvarchar](max) NULL,
  CONSTRAINT [PK_Tank] PRIMARY KEY CLUSTERED ([TankID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO