CREATE TABLE [dbo].[AddPremises] (
  [ID] [int] IDENTITY,
  [FriendlyName] [varchar](200) NULL,
  [GeoLocation] [geography] NULL,
  [UnitNumber] [varchar](20) NULL,
  [FloorNumber] [varchar](20) NULL,
  [MultiDwellingUnitID] [int] NULL,
  [PoleID] [int] NULL,
  [BlockID] [int] NULL,
  [AggregationID] [int] NULL,
  [FibreHoodID] [int] NULL,
  [CityID] [int] NULL,
  [ProvinceID] [int] NULL,
  [CountryID] [int] NULL,
  [AdditionalText1] [varchar](200) NULL,
  [AdditionalText2] [varchar](200) NULL,
  [AdditionalDate1] [datetime] NULL,
  [AdditionalDate2] [datetime] NULL,
  [Additional1ID] [int] NULL,
  [Additional2ID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([AggregationID]) REFERENCES [dbo].[AddAggregation] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([BlockID]) REFERENCES [dbo].[AddBlock] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([CityID]) REFERENCES [dbo].[AddCity] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([CountryID]) REFERENCES [dbo].[AddCountry] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([FibreHoodID]) REFERENCES [dbo].[AddFibreHood] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([MultiDwellingUnitID]) REFERENCES [dbo].[AddMultiDwellingUnit] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([PoleID]) REFERENCES [dbo].[AddPole] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD FOREIGN KEY ([ProvinceID]) REFERENCES [dbo].[AddProvince] ([ID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD CONSTRAINT [FK_AddPremises_Lookup_Additional1] FOREIGN KEY ([Additional1ID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[AddPremises]
  ADD CONSTRAINT [FK_AddPremises_Lookup_Additional2] FOREIGN KEY ([Additional2ID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO