CREATE TABLE [dbo].[DocumentUploadedProcessFlowConfig] (
  [DUProcessFlowID] [int] IDENTITY,
  [Status] [int] NULL,
  [InterviewBoardID] [int] NULL,
  [InterviewStatusID] [int] NULL,
  CONSTRAINT [PK_DocumentUploadedProcessFlowConfig] PRIMARY KEY CLUSTERED ([DUProcessFlowID])
)
ON [PRIMARY]
GO