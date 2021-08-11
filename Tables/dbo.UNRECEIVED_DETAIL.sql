CREATE TABLE [dbo].[UNRECEIVED_DETAIL] (
  [LineID] [int] IDENTITY,
  [OriginDocType] [varchar](50) NULL,
  [OriginDocID] [int] NULL,
  [OriginLineID] [int] NULL,
  [Cancelled] [bit] NULL,
  [CancelledByUserID] [int] NULL,
  [CancelledDate] [datetime] NULL,
  [CancelledReason] [varchar](500) NULL,
  CONSTRAINT [PK_UNRECEIVED_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO