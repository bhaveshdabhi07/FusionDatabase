CREATE TABLE [dbo].[AddAppointmentLink] (
  [ID] [int] IDENTITY,
  [AppointmentID] [int] NOT NULL,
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

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddAggregation] FOREIGN KEY ([AddAggregationID]) REFERENCES [dbo].[AddAggregation] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddBlock] FOREIGN KEY ([AddBlockID]) REFERENCES [dbo].[AddBlock] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddCity] FOREIGN KEY ([AddCityID]) REFERENCES [dbo].[AddCity] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddCountry] FOREIGN KEY ([AddCountryID]) REFERENCES [dbo].[AddCountry] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddFibreHood] FOREIGN KEY ([AddFibreHoodID]) REFERENCES [dbo].[AddFibreHood] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddMultiDwellingUnit] FOREIGN KEY ([AddMultiDwellingUnitID]) REFERENCES [dbo].[AddMultiDwellingUnit] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddPole] FOREIGN KEY ([AddPoleID]) REFERENCES [dbo].[AddPole] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddPremises] FOREIGN KEY ([AddPremisesID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentAddProvince] FOREIGN KEY ([AddProvinceID]) REFERENCES [dbo].[AddProvince] ([ID])
GO

ALTER TABLE [dbo].[AddAppointmentLink]
  ADD CONSTRAINT [FK_addAppointmentID] FOREIGN KEY ([AppointmentID]) REFERENCES [dbo].[Appointment] ([AppointmentID])
GO