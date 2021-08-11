CREATE TABLE [dbo].[PFAssignment] (
  [PFAssignmentID] [int] IDENTITY,
  [PFLearnProgramID] [int] NULL,
  [AssName] [varchar](50) NULL,
  [AssType] [varchar](50) NULL,
  [PassMark] [int] NULL,
  CONSTRAINT [PK_PFAssignment] PRIMARY KEY CLUSTERED ([PFAssignmentID])
)
ON [PRIMARY]
GO