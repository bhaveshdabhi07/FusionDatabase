CREATE TABLE [dbo].[canvasMOComm] (
  [canvasMOCommID] [int] IDENTITY NOT FOR REPLICATION,
  [canvasID] [int] NULL,
  [MOCommID] [int] NULL,
  CONSTRAINT [PK_canvasMOComm] PRIMARY KEY CLUSTERED ([canvasMOCommID])
)
ON [PRIMARY]
GO