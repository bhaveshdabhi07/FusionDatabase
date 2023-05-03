CREATE TABLE [dbo].[StaffNextOfKin] (
  [StaffNextOfKinID] [int] IDENTITY,
  [StaffDetailsID] [int] NULL,
  [Type] [varchar](100) NULL,
  [FirstName] [varchar](1000) NULL,
  [Surname] [varchar](1000) NULL,
  [Cell] [varchar](50) NULL,
  [Tel] [varchar](50) NULL,
  [Email] [varchar](100) NULL,
  [Relationship] [varchar](1000) NULL,
  [Address1] [varchar](5000) NULL,
  [Address2] [varchar](5000) NULL,
  [Address3] [varchar](5000) NULL,
  [Code] [varchar](50) NULL,
  [City] [varchar](500) NULL,
  [Province] [varchar](500) NULL,
  [Country] [varchar](500) NULL,
  CONSTRAINT [PK_StaffNextOfKin] PRIMARY KEY CLUSTERED ([StaffNextOfKinID])
)
ON [PRIMARY]
GO