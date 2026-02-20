CREATE TABLE [dbo].[EntityAddress] (
  [EntityAddressID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [AddressType] [nvarchar](50) NULL,
  [Address1] [nvarchar](255) NULL,
  [Address2] [nvarchar](255) NULL,
  [Address3] [nvarchar](255) NULL,
  [City] [nvarchar](255) NULL,
  [Region] [nvarchar](255) NULL,
  [Code] [nvarchar](50) NULL,
  [Country] [nvarchar](255) NULL,
  [State] [nvarchar](50) NULL,
  [TempID] [int] NULL,
  [IsDefault] [bit] NULL,
  [Address4] [nvarchar](255) NULL,
  [Address5] [nvarchar](255) NULL,
  [ZoneID] [int] NULL,
  [IsAvailableMonday] [bit] NULL,
  [IsAvailableTuesday] [bit] NULL,
  [IsAvailableWednesday] [bit] NULL,
  [IsAvailableThursday] [bit] NULL,
  [IsAvailableFriday] [bit] NULL,
  [IsAvailableSaturday] [bit] NULL,
  [IsAvailableSunday] [bit] NULL,
  [AvailableTimeMonday] [time] NULL,
  [AvailableTimeTuesday] [time] NULL,
  [AvailableTimeWednesday] [time] NULL,
  [AvailableTimeThursday] [time] NULL,
  [AvailableTimeFriday] [time] NULL,
  [AvailableTimeSaturday] [time] NULL,
  [AvailableTimeSunday] [time] NULL,
  [MunicipalityID] [int] NULL,
  [IsAvailableLeadTime] [bit] NULL,
  [AvailableLeadTime] [float] NULL,
  CONSTRAINT [PK_EntityAddress] PRIMARY KEY CLUSTERED ([EntityAddressID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_EntityAddress_AddressType]
  ON [dbo].[EntityAddress] ([AddressType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityAddress_EntityID]
  ON [dbo].[EntityAddress] ([EntityID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityAddress]
  ADD CONSTRAINT [FK_EntityAddress_Lookup1] FOREIGN KEY ([MunicipalityID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EntityAddress]
  ADD CONSTRAINT [FK_EntityAddress_ZoneID] FOREIGN KEY ([ZoneID]) REFERENCES [dbo].[EntityAddressZone] ([EntityAddressZoneID])
GO