CREATE TABLE [dbo].[OnboardJobRecommend] (
  [OnboardJobRecommendID] [int] IDENTITY,
  [StaffDetailID] [int] NULL,
  [OnboardJobPostionID] [int] NULL,
  [Comments] [nvarchar](max) NULL,
  CONSTRAINT [PK_OnboardJobRecommend] PRIMARY KEY CLUSTERED ([OnboardJobRecommendID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO