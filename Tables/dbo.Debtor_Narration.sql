CREATE TABLE [dbo].[Debtor_Narration] (
  [ID] [int] IDENTITY NOT FOR REPLICATION,
  [SrcUid] [uniqueidentifier] NULL,
  [NarrationID] [int] NULL,
  [EntityID] [int] NULL,
  [AccountCustomerID] [varchar](10) NULL,
  [InvoiceNum] [varchar](10) NULL,
  [Line] [int] NULL,
  [Notation] [varchar](60) NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  CONSTRAINT [PK_Debtor_Narration] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO