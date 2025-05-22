CREATE TABLE [dbo].[AccPrintoutColumn] (
  [PrintoutColumnID] [int] IDENTITY,
  [DocType] [varchar](100) NULL,
  [ColumnName] [varchar](100) NULL,
  [NewColumnName] [varchar](100) NULL,
  [ColumnWidth] [float] NULL,
  [Position] [int] NULL,
  [Alignment] [nvarchar](50) NULL,
  [WidthPerc] [float] NULL,
  [HeaderAlignment] [varchar](50) NULL,
  CONSTRAINT [PK_AccPrintOutColumn] PRIMARY KEY CLUSTERED ([PrintoutColumnID])
)
ON [PRIMARY]
GO