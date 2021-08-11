CREATE TABLE [dbo].[MobileApp_PushDevices] (
  [DeviceID] [int] IDENTITY,
  [UserId] [int] NULL,
  [RegistrationID] [varchar](8000) NULL,
  [ImeiNumber] [nvarchar](50) NULL,
  [IsLogged] [bit] NULL,
  [IsForJobsApp] [bit] NOT NULL,
  [IsIPhone] [bit] NULL,
  CONSTRAINT [PK_MobileAppPushDevices] PRIMARY KEY CLUSTERED ([DeviceID])
)
ON [PRIMARY]
GO