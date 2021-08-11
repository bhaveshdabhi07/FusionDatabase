CREATE TABLE [dbo].[DocumentFlowCondition] (
  [DocumentFlowConditionID] [int] IDENTITY,
  [DocumentFlowID] [int] NULL,
  [FieldName] [varchar](50) NULL,
  [Criteria] [varchar](5) NULL,
  [Condition] [varchar](255) NULL,
  [Operrand] [varchar](5) NULL,
  CONSTRAINT [PK_DocumentFlowCondition] PRIMARY KEY CLUSTERED ([DocumentFlowConditionID])
)
ON [PRIMARY]
GO