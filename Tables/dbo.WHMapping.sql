CREATE TABLE [dbo].[WHMapping] (
  [WHMappingID] [int] IDENTITY NOT FOR REPLICATION,
  [CrmWH] [varchar](50) NULL,
  [SysproWH] [varchar](50) NULL,
  CONSTRAINT [PK_WHMappingID] PRIMARY KEY CLUSTERED ([WHMappingID])
)
ON [PRIMARY]
GO