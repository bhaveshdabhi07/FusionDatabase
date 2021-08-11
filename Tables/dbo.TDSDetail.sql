CREATE TABLE [dbo].[TDSDetail] (
  [TDSDetailID] [int] IDENTITY,
  [StaffNum] [varchar](50) NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [Date] [datetime] NULL,
  [TotalHrs] [decimal] NULL,
  CONSTRAINT [PK_TDSDetails] PRIMARY KEY CLUSTERED ([TDSDetailID])
)
ON [PRIMARY]
GO