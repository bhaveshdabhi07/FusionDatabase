CREATE TABLE [dbo].[AccPrintoutColumnSpecial] (
  [PrintoutColumnID] [int] IDENTITY,
  [DocType] [varchar](100) NULL,
  [ColumnName] [varchar](100) NULL,
  [NewColumnName] [varchar](100) NULL,
  [PrintOutSpecialID] [int] NULL,
  [ColumnWidth] [float] NULL,
  [Alignment] [nvarchar](50) NULL,
  CONSTRAINT [PK_AccPrintOutColumnSpecial] PRIMARY KEY CLUSTERED ([PrintoutColumnID])
)
ON [PRIMARY]
GO