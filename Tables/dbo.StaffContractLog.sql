CREATE TABLE [dbo].[StaffContractLog] (
  [StaffContractLogID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [OldOccCat] [int] NULL,
  [OccCat] [int] NULL,
  [OldOccLevel] [int] NULL,
  [OccLevel] [int] NULL,
  [ChangedBy] [int] NULL,
  [DateChanged] [datetime] NULL,
  [OldContractType] [int] NULL,
  [ContractType] [int] NULL,
  CONSTRAINT [PK_StaffContractLog] PRIMARY KEY CLUSTERED ([StaffContractLogID])
)
ON [PRIMARY]
GO