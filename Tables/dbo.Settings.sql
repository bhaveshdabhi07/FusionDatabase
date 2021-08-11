CREATE TABLE [dbo].[Settings] (
  [SettingID] [int] IDENTITY NOT FOR REPLICATION,
  [HasCompanies] [tinyint] NULL,
  [ESallowTray] [bit] NOT NULL,
  [ESallowMenu] [bit] NOT NULL,
  [TIclose2tray] [bit] NOT NULL,
  [TImin2tray] [bit] NOT NULL,
  [TIshow] [bit] NOT NULL,
  CONSTRAINT [PK_Settings] PRIMARY KEY CLUSTERED ([SettingID])
)
ON [PRIMARY]
GO