CREATE TABLE [dbo].[SourceTransferRequest] (
  [SourceTransferRequestID] [int] IDENTITY,
  [DateRequested] [datetime] NULL,
  [RequiredCompleteDate] [datetime] NULL,
  [SourceSerialNumber] [int] NULL,
  [PigtailSerialNumber] [int] NULL,
  [FromContainer] [int] NULL,
  [SourceType] [varchar](1000) NULL,
  [Activity] [varchar](5000) NULL,
  [DateOfMeasurement] [datetime] NULL,
  [InContainer] [int] NULL,
  [ReceiptOfPigtail] [bit] NULL,
  [PigtailTransferedContainer] [int] NULL,
  [NewSourceTagRequired] [bit] NULL,
  [SourceHolderTested] [bit] NULL,
  [TestedSerialNo] [varchar](1000) NULL,
  [SourceTransferStatus] [int] NULL,
  CONSTRAINT [PK_SourceTransferRequest] PRIMARY KEY CLUSTERED ([SourceTransferRequestID])
)
ON [PRIMARY]
GO