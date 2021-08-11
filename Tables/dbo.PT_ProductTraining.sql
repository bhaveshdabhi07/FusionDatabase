CREATE TABLE [dbo].[PT_ProductTraining] (
  [ProductTrainingID] [int] IDENTITY,
  [Name] [varchar](5000) NULL,
  [Completed] [float] NULL,
  [NotCompleted] [float] NULL,
  CONSTRAINT [PK_PT_ProductTraining] PRIMARY KEY CLUSTERED ([ProductTrainingID])
)
ON [PRIMARY]
GO