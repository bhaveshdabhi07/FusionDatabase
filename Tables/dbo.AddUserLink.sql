CREATE TABLE [dbo].[AddUserLink] (
  [ID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [AddPremisesID] [int] NULL,
  [AddMultiDwellingUnitID] [int] NULL,
  [AddPoleID] [int] NULL,
  [AddBlockID] [int] NULL,
  [AddCityID] [int] NULL,
  [AddFibreHoodID] [int] NULL,
  [AddAggregationID] [int] NULL,
  [AddProvinceID] [int] NULL,
  [AddCountryID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AddUserLink_userID]
  ON [dbo].[AddUserLink] ([UserID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddAggregation] FOREIGN KEY ([AddAggregationID]) REFERENCES [dbo].[AddAggregation] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddBlock] FOREIGN KEY ([AddBlockID]) REFERENCES [dbo].[AddBlock] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddCity] FOREIGN KEY ([AddCityID]) REFERENCES [dbo].[AddCity] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddCountry] FOREIGN KEY ([AddCountryID]) REFERENCES [dbo].[AddCountry] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddFibreHood] FOREIGN KEY ([AddFibreHoodID]) REFERENCES [dbo].[AddFibreHood] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddMultiDwellingUnit] FOREIGN KEY ([AddMultiDwellingUnitID]) REFERENCES [dbo].[AddMultiDwellingUnit] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddPole] FOREIGN KEY ([AddPoleID]) REFERENCES [dbo].[AddPole] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddPremises] FOREIGN KEY ([AddPremisesID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserAddProvince] FOREIGN KEY ([AddProvinceID]) REFERENCES [dbo].[AddProvince] ([ID])
GO

ALTER TABLE [dbo].[AddUserLink]
  ADD CONSTRAINT [FK_adduserUserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO