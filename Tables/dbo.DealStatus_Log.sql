CREATE TABLE [dbo].[DealStatus_Log] (
  [ID] [int] IDENTITY,
  [BuyerID] [int] NULL,
  [SellerID] [int] NULL,
  [DealID] [int] NULL,
  [StatusID] [int] NULL,
  [jStatus] [varchar](200) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](200) NULL,
  [DaysInStatus] [int] NULL,
  [PreviousCon] [int] NULL,
  [CurrentCon] [int] NULL
)
ON [PRIMARY]
GO