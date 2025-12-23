CREATE TABLE [dbo].[OnlineLabelSetup] (
  [LabelID] [int] IDENTITY,
  [LabelName] [varchar](8000) NULL,
  [Description] [varchar](100) NULL,
  [Position] [int] NULL,
  [Page] [varchar](50) NULL,
  [Module] [varchar](50) NULL,
  [isMandaory] [bit] NULL,
  [isRequired] [bit] NULL,
  [IsVisible] [bit] NULL,
  [IsDisabled] [bit] NULL,
  [NoRequiredValidation] [bit] NULL,
  [UserModuleID] [int] NULL,
  [ColumnNo] [int] NULL,
	[LabelUUID] [uniqueidentifier] NULL,
  CONSTRAINT [PK_OnlineLabelSetup] PRIMARY KEY CLUSTERED ([LabelID])
)
ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [IX_OnlineLabelSetup_LabelUUID_NOTNULL] ON [dbo].[OnlineLabelSetup]
(
	[LabelUUID] ASC
)
WHERE ([LabelUUID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO