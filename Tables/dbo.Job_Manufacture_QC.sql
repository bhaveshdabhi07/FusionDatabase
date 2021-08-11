CREATE TABLE [dbo].[Job_Manufacture_QC] (
  [ManufQCID] [int] IDENTITY,
  [JobID] [int] NULL,
  [OutputID] [int] NULL,
  [TestName] [varchar](100) NULL,
  [MinVal] [varchar](100) NULL,
  [TypVal] [varchar](100) NULL,
  [MaxVal] [varchar](100) NULL,
  [UOM] [varchar](50) NULL,
  [Results] [varchar](500) NULL,
  CONSTRAINT [PK_Job_Manufacture_QC] PRIMARY KEY CLUSTERED ([ManufQCID])
)
ON [PRIMARY]
GO