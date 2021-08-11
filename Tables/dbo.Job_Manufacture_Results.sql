CREATE TABLE [dbo].[Job_Manufacture_Results] (
  [ResultID] [bigint] IDENTITY,
  [JobID] [bigint] NULL,
  [ResultTypeID] [int] NULL,
  [Results] [varchar](4000) NULL,
  [BatchNo] [varchar](50) NULL,
  [OutputID] [bigint] NULL,
  [Descr] [varchar](4000) NULL,
  CONSTRAINT [PK_Job_Manufacture_Results] PRIMARY KEY CLUSTERED ([ResultID])
)
ON [PRIMARY]
GO