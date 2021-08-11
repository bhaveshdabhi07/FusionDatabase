CREATE TABLE [dbo].[InstallationLocation] (
  [InstallationLocationID] [int] IDENTITY,
  [FriendlyName] [varchar](100) NULL,
  [Location] [varchar](1000) NULL,
  CONSTRAINT [PK_InstallationLocation] PRIMARY KEY CLUSTERED ([InstallationLocationID])
)
ON [PRIMARY]
GO