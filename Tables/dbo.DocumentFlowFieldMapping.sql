CREATE TABLE [dbo].[DocumentFlowFieldMapping] (
  [ID] [int] IDENTITY,
  [DocumentFlowID] [int] NOT NULL,
  [TriggerDocFieldName] [varchar](100) NULL,
  [TriggerDocFieldType] [varchar](100) NULL,
  [NewDocFieldName] [varchar](100) NULL,
  [NewDocFieldType] [varchar](100) NULL,
  [NewDocFieldValue] [varchar](500) NULL,
  CONSTRAINT [PK_DoclumentFlowFieldMapping] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[DocumentFlowFieldMapping]
  ADD CONSTRAINT [FK_DoclumentFlow_DoclumentFlowFieldMapping] FOREIGN KEY ([DocumentFlowID]) REFERENCES [dbo].[DocumentFlow] ([DocumentFlowID])
GO