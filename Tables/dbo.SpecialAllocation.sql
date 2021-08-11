CREATE TABLE [dbo].[SpecialAllocation] (
  [SpecialAllocationID] [int] IDENTITY,
  [LookupID] [int] NULL,
  [Rate] [money] NULL,
  [ContractPricingID] [int] NULL
)
ON [PRIMARY]
GO