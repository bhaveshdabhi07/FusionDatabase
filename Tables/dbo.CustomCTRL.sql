CREATE TABLE [dbo].[CustomCTRL] (
  [CustomCtrlID] [bigint] IDENTITY NOT FOR REPLICATION,
  [CtrlFormName] [varchar](100) NULL,
  [CtrlName] [varchar](100) NULL,
  [CtrlType] [varchar](50) NULL,
  [CtrlCaption] [varchar](255) NULL,
  [CtrlTabOrderIndex] [int] NULL,
  [IsRequired] [bit] NULL,
  [DependantOnControl] [varchar](100) NULL,
  [DependantOnContents] [varchar](50) NULL,
  [IsHidden] [bit] NULL,
  [ProfileID] [int] NULL CONSTRAINT [DF_CustomCTRL_ProfileID] DEFAULT (0),
  [OriginalLocationX] [int] NULL,
  [OriginalLocationY] [int] NULL,
  [NewLocationX] [int] NULL,
  [NewLocationY] [int] NULL,
  [OriginalWidth] [int] NULL,
  [OriginalHeight] [int] NULL,
  [NewWidth] [int] NULL,
  [NewHeight] [int] NULL,
  [LogInAuditTrail] [bit] NULL,
  [CtrlFormFriendlyName] [varchar](500) NULL,
  [CtrlFriendlyName] [varchar](500) NULL,
  [BringFront] [bit] NULL DEFAULT (0),
  CONSTRAINT [PK_CustomCTRL] PRIMARY KEY CLUSTERED ([CustomCtrlID])
)
ON [PRIMARY]
GO