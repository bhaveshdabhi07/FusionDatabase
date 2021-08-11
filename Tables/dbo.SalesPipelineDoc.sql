CREATE TABLE [dbo].[SalesPipelineDoc] (
  [PipelineDocID] [int] IDENTITY NOT FOR REPLICATION,
  [PipelineID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Name] [nvarchar](50) NULL,
  [Path] [nvarchar](50) NULL,
  [DocTypeID] [int] NULL,
  CONSTRAINT [PK_SalesPipelineDoc] PRIMARY KEY CLUSTERED ([PipelineDocID])
)
ON [PRIMARY]
GO