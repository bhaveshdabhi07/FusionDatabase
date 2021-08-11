CREATE TABLE [dbo].[Versions] (
  [VersionID] [int] IDENTITY NOT FOR REPLICATION,
  [MachineName] [varchar](50) NULL,
  [Username] [varchar](50) NULL,
  [Major] [int] NULL,
  [Minor] [int] NULL,
  [Revision] [int] NULL,
  [DateUpdated] [smalldatetime] NULL,
  CONSTRAINT [PK_Versions] PRIMARY KEY CLUSTERED ([VersionID])
)
ON [PRIMARY]
GO