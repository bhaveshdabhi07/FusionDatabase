CREATE TABLE [dbo].[Hobby] (
  [HobbyID] [int] IDENTITY,
  [HobbyTypeID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Hobby] [varchar](1000) NULL,
  PRIMARY KEY CLUSTERED ([HobbyID])
)
ON [PRIMARY]
GO