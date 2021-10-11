CREATE TABLE [dbo].[DashboardBGImages] (
  [ImageID] [int] IDENTITY,
  [ImageName] [varchar](5000) NULL,
  [UserLevelID] [int] NULL,
  [IsBooking] [bit] NULL,
  [IsOTP] [bit] NULL,
  CONSTRAINT [PK_DashboardBGImages] PRIMARY KEY CLUSTERED ([ImageID])
)
ON [PRIMARY]
GO