CREATE TABLE [dbo].[Opportunities] (
  [OpportunityID] [int] IDENTITY,
  [entityID] [int] NULL,
  [DivisionID] [int] NULL,
  [SalesConsID] [int] NULL,
  [StatusID] [int] NULL,
  [Product] [varchar](150) NULL,
  [Settlement] [money] NULL,
  [TotalCost] [money] NULL,
  [GrossProfit] [money] NULL,
  [Qty] [int] NULL,
  [CostPrice] [money] NULL,
  [SellingPrice] [money] NULL,
  [NextDate] [datetime] NULL,
  [SaleDate] [datetime] NULL,
  [SalesPresalesID] [int] NULL,
  [SaleLeadID] [int] NULL,
  [SalesTeleID] [int] NULL,
  [Notes] [varchar](8000) NULL,
  [FollowUpID] [int] NULL,
  [ProbabilityID] [int] NULL,
  [Probability] [varchar](10) NULL,
  [CreatedDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [Email] [nvarchar](500) NULL,
  CONSTRAINT [PK_Opportunities] PRIMARY KEY CLUSTERED ([OpportunityID])
)
ON [PRIMARY]
GO