CREATE TABLE [dbo].[TransmittalReportHistory] (
  [transmittalID] [int] IDENTITY,
  [TransmittalReportName] [varchar](500) NULL,
  CONSTRAINT [PK_TransmittalReportHistory] PRIMARY KEY CLUSTERED ([transmittalID])
)
ON [PRIMARY]
GO