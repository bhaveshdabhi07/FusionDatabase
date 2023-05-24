CREATE TABLE [dbo].[tmp_devart_FleetODOAndHours] (
  [ODOHourID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [Description] [varchar](max) NULL,
  [Status] [int] NULL,
  [ReadingDate] [datetime] NULL,
  [CloseReadingNum] [int] NULL,
  CONSTRAINT [tmp_devart_PK_FleetODOAndHours] PRIMARY KEY CLUSTERED ([ODOHourID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO