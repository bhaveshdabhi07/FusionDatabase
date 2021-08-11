CREATE TABLE [dbo].[AccommodationFood] (
  [FoodServiceID] [int] IDENTITY,
  [AccomodationID] [int] NULL,
  [LookupID] [int] NULL,
  CONSTRAINT [PK_AccommodationFood] PRIMARY KEY CLUSTERED ([FoodServiceID])
)
ON [PRIMARY]
GO