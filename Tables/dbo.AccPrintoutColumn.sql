CREATE TABLE [dbo].[AccPrintoutColumn] (
  [PrintoutColumnID] [int] IDENTITY,
  [DocType] [varchar](100) NULL,
  [ColumnName] [varchar](100) NULL,
  [NewColumnName] [varchar](100) NULL,
  [ColumnWidth] [float] NULL,
  [Position] [int] NULL,
  CONSTRAINT [PK_AccPrintOutColumn] PRIMARY KEY CLUSTERED ([PrintoutColumnID])
)
ON [PRIMARY]
GO