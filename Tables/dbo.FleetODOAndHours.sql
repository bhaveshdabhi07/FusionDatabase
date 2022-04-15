CREATE TABLE [dbo].[FleetODOAndHours] (
  [ODOHourID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [Description] [varchar](max) NULL,
  [Status] [varchar](50) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [CloseReadingNum] [decimal] NULL,
  CONSTRAINT [PK_FleetODOAndHours] PRIMARY KEY CLUSTERED ([ODOHourID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO