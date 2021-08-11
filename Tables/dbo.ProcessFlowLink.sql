CREATE TABLE [dbo].[ProcessFlowLink] (
  [LinkID] [bigint] IDENTITY,
  [creatingID] [bigint] NULL,
  [creatingType] [varchar](50) NULL,
  [createdID] [bigint] NULL,
  [createdType] [varchar](50) NULL,
  CONSTRAINT [PK_ProcessFlowLink] PRIMARY KEY CLUSTERED ([LinkID])
)
ON [PRIMARY]
GO