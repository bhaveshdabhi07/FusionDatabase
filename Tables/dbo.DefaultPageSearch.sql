CREATE TABLE [dbo].[DefaultPageSearch] (
  [DefaultSearchID] [int] IDENTITY,
  [IsDefault] [bit] NULL,
  [LabelID] [int] NULL,
  [Position] [int] NULL,
  [PageName] [nvarchar](500) NULL,
  [UserLevelID] [int] NULL,
  [IsHidden] [bit] NULL,
  [NewLabelName] [varchar](5000) NULL,
  [IsDisable] [bit] NULL,
  [DefaultValue] [varchar](5000) NULL,
  CONSTRAINT [PK_DefaultPageSearch] PRIMARY KEY CLUSTERED ([DefaultSearchID])
)
ON [PRIMARY]
GO