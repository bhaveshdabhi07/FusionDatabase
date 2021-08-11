CREATE TABLE [dbo].[AccSecurity] (
  [SecurityID] [int] IDENTITY NOT FOR REPLICATION,
  [DocType] [varchar](100) NULL,
  [MaxValue] [money] NULL,
  [UserList] [varchar](2000) NULL,
  [MinValue] [money] NULL,
  CONSTRAINT [PK__AccSecur__9F8B095040110E2A] PRIMARY KEY CLUSTERED ([SecurityID])
)
ON [PRIMARY]
GO