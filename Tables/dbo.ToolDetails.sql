CREATE TABLE [dbo].[ToolDetails] (
  [ToolID] [int] IDENTITY,
  [LinkedStockID] [int] NULL,
  [EntityID] [int] NULL,
  [StockID] [int] NULL,
  [ShapeID] [int] NULL,
  [NoOfCavitiesID] [int] NULL,
  [ToolNo] [varchar](50) NULL,
  [ToolNoID] [varchar](50) NULL,
  [ToolOD] [varchar](50) NULL,
  [ToolPCD] [varchar](50) NULL,
  [ToolHoles] [varchar](50) NULL,
  [ToolNotes] [varchar](8000) NULL,
  [ToolSize] [varchar](50) NULL,
  [SetNumber] [varchar](50) NULL,
  [OwnerID] [bigint] NULL,
  [Type] [varchar](50) NULL,
  [Location] [varchar](200) NULL,
  [LastServiceDate] [datetime] NULL,
  [ServiceInterval] [int] NULL,
  CONSTRAINT [PK_ToolDetails] PRIMARY KEY CLUSTERED ([ToolID])
)
ON [PRIMARY]
GO