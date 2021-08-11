CREATE TABLE [dbo].[ContractsDoc] (
  [ContractDocID] [int] IDENTITY,
  [Contract] [varchar](5000) NULL,
  [Document] [varchar](5000) NULL,
  [RequiredNo] [int] NULL,
  [Provided] [int] NULL,
  [Company] [varchar](500) NULL,
  CONSTRAINT [PK_ContractsDoc] PRIMARY KEY CLUSTERED ([ContractDocID])
)
ON [PRIMARY]
GO