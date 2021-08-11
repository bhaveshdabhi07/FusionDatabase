CREATE TABLE [dbo].[GraphSetup] (
  [graphSetupID] [int] IDENTITY,
  [gType] [int] NULL,
  [graph] [varchar](50) NULL,
  [form] [varchar](50) NULL,
  [UserID] [int] NULL,
  [UserIDs] [varchar](200) NULL,
  [NoBack] [int] NULL,
  [NoForward] [int] NULL,
  [TypeBack] [varchar](50) NULL,
  [TypeForward] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([graphSetupID])
)
ON [PRIMARY]
GO