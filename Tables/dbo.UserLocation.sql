CREATE TABLE [dbo].[UserLocation] (
  [UserLocationID] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [LocationID] [int] NOT NULL,
  CONSTRAINT [PK_UserLocation] PRIMARY KEY CLUSTERED ([UserLocationID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserLocation]
  ADD CONSTRAINT [FK_UserLocation_Lookup] FOREIGN KEY ([LocationID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[UserLocation]
  ADD CONSTRAINT [FK_UserLocation_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO