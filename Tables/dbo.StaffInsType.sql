CREATE TABLE [dbo].[StaffInsType] (
  [insTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [Other] [varchar](2000) NULL,
  [BrokerTel] [varchar](50) NULL,
  [StaffID] [int] NULL,
  [TypeID] [int] NULL,
  [MembershipNo] [varchar](50) NULL,
  [Provider] [varchar](50) NULL,
  [Contact] [varchar](50) NULL,
  [Tel] [varchar](50) NULL,
  [Broker] [varchar](50) NULL,
  [RaNo] [varchar](50) NULL,
  CONSTRAINT [PK_StaffInsType] PRIMARY KEY CLUSTERED ([insTypeID])
)
ON [PRIMARY]
GO