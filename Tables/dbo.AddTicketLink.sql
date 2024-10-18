CREATE TABLE [dbo].[AddTicketLink] (
  [ID] [int] IDENTITY,
  [TicketID] [int] NOT NULL,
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

CREATE INDEX [IX_AddTicketLink_TicketID]
  ON [dbo].[AddTicketLink] ([TicketID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddAggregation] FOREIGN KEY ([AddAggregationID]) REFERENCES [dbo].[AddAggregation] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddBlock] FOREIGN KEY ([AddBlockID]) REFERENCES [dbo].[AddBlock] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddCity] FOREIGN KEY ([AddCityID]) REFERENCES [dbo].[AddCity] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddCountry] FOREIGN KEY ([AddCountryID]) REFERENCES [dbo].[AddCountry] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddFibreHood] FOREIGN KEY ([AddFibreHoodID]) REFERENCES [dbo].[AddFibreHood] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddMultiDwellingUnit] FOREIGN KEY ([AddMultiDwellingUnitID]) REFERENCES [dbo].[AddMultiDwellingUnit] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddPole] FOREIGN KEY ([AddPoleID]) REFERENCES [dbo].[AddPole] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddPremises] FOREIGN KEY ([AddPremisesID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketAddProvince] FOREIGN KEY ([AddProvinceID]) REFERENCES [dbo].[AddProvince] ([ID])
GO

ALTER TABLE [dbo].[AddTicketLink]
  ADD CONSTRAINT [FK_addticketTicketID] FOREIGN KEY ([TicketID]) REFERENCES [dbo].[Tickets] ([ticketID])
GO