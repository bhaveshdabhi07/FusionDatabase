CREATE TABLE [dbo].[ListViewMapping] (
  [ListViewMappingID] [int] IDENTITY NOT FOR REPLICATION,
  [FormName] [varchar](100) NULL,
  [LvwName] [varchar](100) NULL,
  [UserID] [int] NULL,
  [OrderedColumns] [varchar](8000) NULL,
  CONSTRAINT [PK_ListViewMapping] PRIMARY KEY CLUSTERED ([ListViewMappingID])
)
ON [PRIMARY]
GO