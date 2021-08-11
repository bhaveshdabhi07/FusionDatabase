CREATE TABLE [dbo].[WidgetDailyRating] (
  [RatingID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [Rating] [int] NULL,
  [RatingDate] [datetime] NULL,
  [Comments] [nvarchar](max) NULL,
  CONSTRAINT [PK_WidgetDailyRating] PRIMARY KEY CLUSTERED ([RatingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO