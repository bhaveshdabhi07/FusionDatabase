CREATE TABLE [dbo].[Review_Calibrator_Score] (
  [ReviewScoreID] [int] IDENTITY,
  [ReviewID] [int] NULL,
  [StaffID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [Score] [decimal](18, 2) NULL,
  [EXCOID] [int] NULL,
  [AreaID] [int] NULL,
  CONSTRAINT [PK_Review_Calibrator_Score] PRIMARY KEY CLUSTERED ([ReviewScoreID])
)
ON [PRIMARY]
GO