CREATE TABLE [dbo].[ContractReqDocs] (
  [DocRequiredID] [bigint] IDENTITY,
  [ProjectID] [int] NULL,
  [DocumentTypeID] [int] NULL,
  [EntityID] [int] NULL,
  CONSTRAINT [PK_ContractReqDocs] PRIMARY KEY CLUSTERED ([DocRequiredID])
)
ON [PRIMARY]
GO