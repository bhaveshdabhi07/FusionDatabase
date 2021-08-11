CREATE TABLE [dbo].[CertificationBatch] (
  [BatchID] [int] IDENTITY,
  [CertificationBodyID] [int] NULL,
  [AssessorID] [int] NULL,
  [ModeratorID] [int] NULL,
  [LogNum] [varchar](100) NULL,
  [BatchTypeID] [int] NULL,
  [BatchStatusID] [int] NULL,
  [PastelInvoiceNum] [varchar](50) NULL,
  [BatchNum] [varchar](50) NULL,
  [LogByID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedByID] [int] NULL,
  [DateModified] [datetime] NULL,
  [DivID] [int] NULL,
  [Completed] [bit] NULL,
  [DateStart] [datetime] NULL
)
ON [PRIMARY]
GO