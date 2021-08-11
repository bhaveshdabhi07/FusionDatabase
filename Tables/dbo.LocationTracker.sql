CREATE TABLE [dbo].[LocationTracker] (
  [LocationTrackerId] [int] IDENTITY,
  [User_clockInId] [int] NULL,
  [UUID] [uniqueidentifier] NULL,
  [Event] [varchar](max) NULL,
  [IsMoving] [bit] NULL,
  [TimeStamp] [datetime] NULL,
  [ProviderNetwork] [bit] NULL,
  [ProviderGPS] [bit] NULL,
  [ProviderEnable] [bit] NULL,
  [ProviderStatus] [int] NULL,
  [Odometer] [float] NULL,
  [Latitude] [float] NULL,
  [Longitude] [float] NULL,
  [Accuracy] [float] NULL,
  [Speed] [float] NULL,
  [Heading] [float] NULL,
  [Altitude] [float] NULL,
  [ActivityType] [varchar](50) NULL,
  [ActivityConfidence] [float] NULL,
  [BatteryIsCharge] [bit] NULL,
  [BatteryLevel] [float] NULL,
  CONSTRAINT [PK_LocationTracker] PRIMARY KEY CLUSTERED ([LocationTrackerId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO