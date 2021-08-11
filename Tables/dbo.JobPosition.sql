CREATE TABLE [dbo].[JobPosition] (
  [JobPositionID] [int] IDENTITY,
  [JobPosition] [varchar](50) NULL,
  CONSTRAINT [PK_JobPosition] PRIMARY KEY CLUSTERED ([JobPositionID])
)
ON [PRIMARY]
GO