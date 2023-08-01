CREATE TABLE [dbo].[StaffBiographyComment] (
  [ID] [int] IDENTITY,
  [KeyPerformanceID] [int] NULL,
  [Comments] [varchar](max) NULL,
  [StaffID] [int] NULL,
  [ReviewAreaID] [int] NULL,
  [Rating] [varchar](50) NULL,
  [Score] [decimal](18, 2) NULL,
  [Comments2] [varchar](max) NULL,
  [RatingID] [int] NULL,
  CONSTRAINT [PK_StaffBiographyComment] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO