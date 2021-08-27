CREATE TABLE [dbo].[JobAddress] (
  [JobAddressID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [AddressType] [nvarchar](50) NULL,
  [Address1] [nvarchar](255) NULL,
  [Address2] [nvarchar](255) NULL,
  [Address3] [nvarchar](255) NULL,
  [City] [nvarchar](255) NULL,
  [Region] [nvarchar](255) NULL,
  [Code] [nvarchar](50) NULL,
  [Country] [nvarchar](255) NULL,
  [State] [nvarchar](50) NULL,
  [TempID] [int] NULL,
  [EntityID] [int] NULL,
  [isJobtLocation] [bit] NULL,
  [Address4] [varchar](255) NULL,
  [Address5] [varchar](255) NULL,
  CONSTRAINT [PK_JobAddress] PRIMARY KEY CLUSTERED ([JobAddressID])
)
ON [PRIMARY]
GO

CREATE INDEX [FK_JobAddress_ProjectID]
  ON [dbo].[JobAddress] ([ProjectID])
  ON [PRIMARY]
GO