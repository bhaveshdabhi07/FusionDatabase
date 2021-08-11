CREATE TABLE [dbo].[ListViewMappingPrevious] (
  [ListViewMappingPreviousID] [int] IDENTITY,
  [FormName] [varchar](50) NULL,
  [LvwName] [varchar](50) NULL,
  [UserID] [int] NULL,
  [OrderedColumns] [varchar](8000) NULL,
  CONSTRAINT [PK_ListViewMappingPrevious] PRIMARY KEY CLUSTERED ([ListViewMappingPreviousID])
)
ON [PRIMARY]
GO