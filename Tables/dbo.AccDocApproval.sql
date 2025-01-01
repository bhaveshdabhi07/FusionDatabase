CREATE TABLE [dbo].[AccDocApproval] (
  [ID] [int] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NOT NULL,
  [DocType] [varchar](20) NOT NULL,
  [IsAppr1] [bit] NULL,
  [Appr1] [int] NULL,
  [IsAppr2] [bit] NULL,
  [Appr2] [int] NULL,
  [IsAppr3] [bit] NULL,
  [Appr3] [int] NULL,
  CONSTRAINT [PK__AccDoc__9F8B095040110E2A] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO