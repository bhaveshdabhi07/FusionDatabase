CREATE TABLE [dbo].[AccommodationReplenish] (
  [IDReplinishment] [int] IDENTITY,
  [AccommodationID] [int] NOT NULL,
  [DateToReplenish] [datetime] NOT NULL,
  CONSTRAINT [PK_AccommodationReplenish] PRIMARY KEY CLUSTERED ([IDReplinishment])
)
ON [PRIMARY]
GO