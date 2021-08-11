CREATE TABLE [dbo].[PFLearnerMaterial] (
  [PFLearnerMaterialID] [int] IDENTITY,
  [PFLearnProgramID] [int] NULL,
  [StockID] [int] NULL,
  [Quantity] [int] NULL,
  CONSTRAINT [PK_PFLearnerMaterial] PRIMARY KEY CLUSTERED ([PFLearnerMaterialID])
)
ON [PRIMARY]
GO