CREATE TABLE [dbo].[ProjectDates] (
  [ProjDateID] [int] IDENTITY NOT FOR REPLICATION,
  [ProjectID] [int] NULL,
  [ProjDate] [datetime] NULL,
  [Descr] [varchar](50) NULL,
  [isStartEndDate] [bit] NULL
)
ON [PRIMARY]
GO