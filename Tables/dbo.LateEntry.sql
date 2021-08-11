CREATE TABLE [dbo].[LateEntry] (
  [LateEntryID] [int] IDENTITY NOT FOR REPLICATION,
  [EmployeeID] [int] NULL,
  [Date] [smalldatetime] NULL,
  [Reported] [varchar](10) NULL,
  [Reason] [varchar](2000) NULL,
  CONSTRAINT [PK_LateEntry] PRIMARY KEY CLUSTERED ([LateEntryID])
)
ON [PRIMARY]
GO