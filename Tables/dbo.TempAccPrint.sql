CREATE TABLE [dbo].[TempAccPrint] (
  [AccPrintID] [int] IDENTITY,
  [DocID] [int] NULL,
  [LineID] [int] NULL,
  [imgPath] [varchar](8000) NULL,
  [AppID] [int] NULL,
  CONSTRAINT [PK_TempAccPrint] PRIMARY KEY CLUSTERED ([AccPrintID])
)
ON [PRIMARY]
GO