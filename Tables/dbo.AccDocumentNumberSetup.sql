CREATE TABLE [dbo].[AccDocumentNumberSetup] (
  [DocumentNumberSetupID] [int] IDENTITY,
  [DivisionID] [int] NULL,
  [DocumentType] [varchar](100) NULL,
  [StartingNumber] [int] NULL,
  CONSTRAINT [PK_AccDocumentNumberSetup] PRIMARY KEY CLUSTERED ([DocumentNumberSetupID])
)
ON [PRIMARY]
GO