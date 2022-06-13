CREATE TABLE [dbo].[TripLoaders] (
  [TripLoaderID] [int] IDENTITY,
  [TripID] [int] NULL,
  [LoaderID] [int] NULL,
  CONSTRAINT [PK_TripLoaders] PRIMARY KEY CLUSTERED ([TripLoaderID])
)
ON [PRIMARY]
GO