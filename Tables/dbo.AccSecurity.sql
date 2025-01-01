CREATE TABLE [dbo].[AccSecurity] (
  [SecurityID] [int] IDENTITY NOT FOR REPLICATION,
  [DocType] [varchar](100) NULL,
  [MaxValue] [money] NULL,
  [UserList] [varchar](2000) NULL,
  [MinValue] [money] NULL,
  [Appr1] [int] NULL,
  [Appr1Status] [varchar](50) NULL,
  [Appr2] [int] NULL,
  [Appr2Status] [varchar](50) NULL,
  [Appr3] [int] NULL,
  CONSTRAINT [PK__AccSecur__9F8B095040110E2A] PRIMARY KEY CLUSTERED ([SecurityID])
)
ON [PRIMARY]
GO