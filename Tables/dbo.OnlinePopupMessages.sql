CREATE TABLE [dbo].[OnlinePopupMessages] (
  [MessageID] [int] IDENTITY,
  [Module] [varchar](50) NULL,
  [Page] [varchar](50) NULL,
  [Message] [varchar](500) NULL,
  [Label] [varchar](50) NULL,
  [Description] [varchar](500) NULL,
  [UserModuleID] [int] NULL,
  CONSTRAINT [PK_PopupMessages] PRIMARY KEY CLUSTERED ([MessageID])
)
ON [PRIMARY]
GO