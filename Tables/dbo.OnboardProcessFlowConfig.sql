CREATE TABLE [dbo].[OnboardProcessFlowConfig] (
  [OBProcessFlowID] [int] IDENTITY,
  [DepartmentID] [int] NULL,
  [InterviewBoardID] [int] NULL,
  [InterviewStatusID] [int] NULL,
  CONSTRAINT [PK_OnboardProcessFlowConfig] PRIMARY KEY CLUSTERED ([OBProcessFlowID])
)
ON [PRIMARY]
GO