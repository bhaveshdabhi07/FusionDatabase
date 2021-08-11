CREATE TABLE [dbo].[DocumentFlowLog] (
  [DocumentFlowLogID] [bigint] IDENTITY,
  [TriggerDocument] [varchar](100) NULL,
  [TriggerDocID] [bigint] NULL,
  [TriggerDocStatus] [varchar](255) NULL,
  [TriggerDate] [datetime] NULL,
  [TriggerUserID] [int] NULL,
  [NewDocument] [varchar](100) NULL,
  [NewDocID] [bigint] NULL,
  CONSTRAINT [PK_DocumentFlowLog] PRIMARY KEY CLUSTERED ([DocumentFlowLogID])
)
ON [PRIMARY]
GO