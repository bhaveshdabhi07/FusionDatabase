CREATE TABLE [dbo].[TimesheetBatch] (
  [BatchID] [int] IDENTITY,
  [BatchName] [varchar](5000) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  CONSTRAINT [PK_TimesheetBatch] PRIMARY KEY CLUSTERED ([BatchID])
)
ON [PRIMARY]
GO