CREATE TABLE [dbo].[AddBookingLink] (
  [ID] [int] IDENTITY,
  [StaffCalendarID] [int] NOT NULL,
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

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddAggregation] FOREIGN KEY ([AddAggregationID]) REFERENCES [dbo].[AddAggregation] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddBlock] FOREIGN KEY ([AddBlockID]) REFERENCES [dbo].[AddBlock] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddCity] FOREIGN KEY ([AddCityID]) REFERENCES [dbo].[AddCity] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddCountry] FOREIGN KEY ([AddCountryID]) REFERENCES [dbo].[AddCountry] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddFibreHood] FOREIGN KEY ([AddFibreHoodID]) REFERENCES [dbo].[AddFibreHood] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddMultiDwellingUnit] FOREIGN KEY ([AddMultiDwellingUnitID]) REFERENCES [dbo].[AddMultiDwellingUnit] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddPole] FOREIGN KEY ([AddPoleID]) REFERENCES [dbo].[AddPole] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddPremises] FOREIGN KEY ([AddPremisesID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingAddProvince] FOREIGN KEY ([AddProvinceID]) REFERENCES [dbo].[AddProvince] ([ID])
GO

ALTER TABLE [dbo].[AddBookingLink]
  ADD CONSTRAINT [FK_addbookingID] FOREIGN KEY ([StaffCalendarID]) REFERENCES [dbo].[StaffCalendar] ([StaffCalendarID])
GO