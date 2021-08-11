CREATE TABLE [dbo].[MatrixScore] (
  [MatrixID] [int] IDENTITY,
  [GroupID] [int] NULL,
  [SubgroupID] [int] NULL,
  [Value] [varchar](500) NULL,
  CONSTRAINT [PK_MatrixScore] PRIMARY KEY CLUSTERED ([MatrixID])
)
ON [PRIMARY]
GO