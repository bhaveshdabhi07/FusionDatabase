CREATE TABLE [dbo].[TripPettyCash] (
  [TripPettyCashID] [int] IDENTITY,
  [TripID] [int] NULL,
  [PettyCashIssued] [decimal](18, 2) NULL,
  [PettyCashReturned] [decimal](18, 2) NULL,
  [ReconciledAmount] [decimal](18, 2) NULL
)
ON [PRIMARY]
GO