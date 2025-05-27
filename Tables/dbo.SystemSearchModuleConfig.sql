CREATE TABLE [dbo].[SystemSearchModuleConfig] (
  [ID] [int] IDENTITY,
  [Module] [varchar](100) NULL,
  [IsHidden] [bit] NULL,
  [Position] [int] NULL,
  [IsDefault] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_SystemSearchModuleConfig] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO