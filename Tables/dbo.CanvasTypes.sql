CREATE TABLE [dbo].[CanvasTypes] (
  [canvasTypeID] [int] IDENTITY,
  [canvasID] [int] NULL,
  [ContactTypeID] [int] NULL,
  CONSTRAINT [PK_CanvasTypes] PRIMARY KEY CLUSTERED ([canvasTypeID])
)
ON [PRIMARY]
GO