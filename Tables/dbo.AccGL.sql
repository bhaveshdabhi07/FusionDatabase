CREATE TABLE [dbo].[AccGL] (
  [AccGLID] [bigint] IDENTITY,
  [DateCompleted] [datetime] NULL,
  [DocID] [bigint] NULL,
  [DivisionID] [int] NULL,
  [Doc] [varchar](100) NULL,
  [LineID] [bigint] NULL,
  [GL] [varchar](100) NULL,
  [Type] [varchar](100) NULL,
  [Description] [varchar](300) NULL,
  [Dr] [money] NULL,
  [Cr] [money] NULL,
  [ForeignDr] [money] NULL,
  [ForeignCr] [money] NULL,
  [Currency] [varchar](20) NULL,
  [ROE] [float] NULL,
  [StockID] [int] NULL,
  [Ref] [varchar](500) NULL,
  [JournalID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [Notes] [varchar](8000) NULL,
  [Comments] [varchar](4000) NULL,
  [ProjectID] [bigint] NULL,
  [AssetID] [bigint] NULL,
  [TaxTypeID] [int] NULL,
  [IsOutputTax] [bit] NULL,
  [IsTax] [bit] NULL,
  [Ignore] [bit] NULL CONSTRAINT [DF_AccGL_Ignore] DEFAULT (0),
  [EntityID] [int] NULL,
  [JobDepartmentID] [int] NULL,
  CONSTRAINT [PK_AccGL] PRIMARY KEY CLUSTERED ([AccGLID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccGL_LineID]
  ON [dbo].[AccGL] ([LineID])
  ON [PRIMARY]
GO