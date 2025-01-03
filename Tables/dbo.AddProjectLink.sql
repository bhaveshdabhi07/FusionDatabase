CREATE TABLE [dbo].[AddProjectLink] (
  [ID] [int] IDENTITY,
  [ProjectID] [int] NOT NULL,
  [AddPremisesID] [int] NULL,
  [AddMultiDwellingUnitID] [int] NULL,
  [AddPoleID] [int] NULL,
  [AddBlockID] [int] NULL,
  [AddCityID] [int] NULL,
  [AddFibreHoodID] [int] NULL,
  [AddAggregationID] [int] NULL,
  [AddProvinceID] [int] NULL,
  [AddCountryID] [int] NULL,
  [IsComplete] [bit] NULL DEFAULT (0),
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AddProjectLink_ProjectID]
  ON [dbo].[AddProjectLink] ([ProjectID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddAggregation] FOREIGN KEY ([AddAggregationID]) REFERENCES [dbo].[AddAggregation] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddBlock] FOREIGN KEY ([AddBlockID]) REFERENCES [dbo].[AddBlock] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddCity] FOREIGN KEY ([AddCityID]) REFERENCES [dbo].[AddCity] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddCountry] FOREIGN KEY ([AddCountryID]) REFERENCES [dbo].[AddCountry] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddFibreHood] FOREIGN KEY ([AddFibreHoodID]) REFERENCES [dbo].[AddFibreHood] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddMultiDwellingUnit] FOREIGN KEY ([AddMultiDwellingUnitID]) REFERENCES [dbo].[AddMultiDwellingUnit] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddPole] FOREIGN KEY ([AddPoleID]) REFERENCES [dbo].[AddPole] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddPremises] FOREIGN KEY ([AddPremisesID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectAddProvince] FOREIGN KEY ([AddProvinceID]) REFERENCES [dbo].[AddProvince] ([ID])
GO

ALTER TABLE [dbo].[AddProjectLink]
  ADD CONSTRAINT [FK_addprojectProjectID] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO