CREATE TABLE [dbo].[SiteNote] (
  [SiteNoteID] [int] IDENTITY,
  [SiteID] [int] NULL,
  [TankID] [int] NULL,
  [Header] [nvarchar](max) NULL,
  [Description] [nvarchar](max) NULL,
  [CreatedBy] [int] NULL,
  [DateAdded] [datetime] NULL,
  CONSTRAINT [PK_SiteNote] PRIMARY KEY CLUSTERED ([SiteNoteID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO