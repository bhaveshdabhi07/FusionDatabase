CREATE TABLE [dbo].[SalesPipelineDetailAccepted] (
  [PipelineDetailID] [int] IDENTITY NOT FOR REPLICATION,
  [PipelineID] [int] NULL,
  [ProductID] [int] NULL,
  [Amount] [money] NULL,
  [Units] [money] NULL,
  [GroupName] [varchar](100) NULL,
  CONSTRAINT [PK_SalesPipelineDetailAccepted] PRIMARY KEY CLUSTERED ([PipelineDetailID])
)
ON [PRIMARY]
GO