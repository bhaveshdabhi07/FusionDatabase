CREATE TABLE [dbo].[PerformanceMgmtHelp] (
  [ID] [int] IDENTITY,
  [Name] [varchar](max) NOT NULL,
  [Active] [bit] NOT NULL CONSTRAINT [DF_PerformanceMgmtHelp_Active] DEFAULT (1),
  [PageHeading] [varchar](max) NULL,
  [Contents] [text] NULL,
  CONSTRAINT [PK_PerformanceMgmtHelp] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO