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
  CONSTRAINT [PK_OnlineLabelSetup] PRIMARY KEY CLUSTERED ([LabelID])
)
ON [PRIMARY]
GO