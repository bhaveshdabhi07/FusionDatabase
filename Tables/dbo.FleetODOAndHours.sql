CREATE TABLE [dbo].[FleetODOAndHours] (
  [ODOHourID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [Description] [nvarchar](max) COLLATE Latin1_General_BIN NULL,
  [ODODescriptionID] [int] NULL,
  [Status] [int] NULL,
  [ReadingDate] [datetime] NULL,
  [CloseReadingNum] [int] NULL,
  CONSTRAINT [PK_FleetODOAndHours] PRIMARY KEY CLUSTERED ([ODOHourID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO