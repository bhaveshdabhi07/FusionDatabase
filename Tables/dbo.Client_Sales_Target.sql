CREATE TABLE [dbo].[Client_Sales_Target] (
  [ClientTargetID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [FinYear] [int] NULL,
  [Month] [varchar](1000) NULL,
  [Target] [float] NULL,
  CONSTRAINT [PK_Client_Sales_Target] PRIMARY KEY CLUSTERED ([ClientTargetID])
)
ON [PRIMARY]
GO