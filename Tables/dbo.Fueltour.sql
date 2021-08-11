CREATE TABLE [dbo].[Fueltour] (
  [IDFuelTour] [int] IDENTITY,
  [IDSuplier] [int] NULL,
  [Datefuel] [datetime] NULL,
  [Litres] [int] NULL,
  [cost] [money] NULL,
  [comments] [varchar](1000) NULL,
  [DriverID] [int] NULL,
  [FleetID] [int] NULL
)
ON [PRIMARY]
GO