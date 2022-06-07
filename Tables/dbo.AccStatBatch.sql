CREATE TABLE [dbo].[AccStatBatch] (
  [AccStatBatchID] [int] IDENTITY,
  [ReportCategoryID] [int] NULL,
  [Month] [datetime] NULL,
  [StatBatchStatusID] [int] NULL,
  [StatBatchType] [nvarchar](50) NULL,
  [CreatedDate] [datetime] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_AccStatBatch] PRIMARY KEY CLUSTERED ([AccStatBatchID])
)
ON [PRIMARY]
GO