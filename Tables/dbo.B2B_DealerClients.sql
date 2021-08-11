CREATE TABLE [dbo].[B2B_DealerClients] (
  [DealerClientID] [int] IDENTITY NOT FOR REPLICATION,
  [B2BClientID] [int] NULL,
  [Company] [nvarchar](255) NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [Email] [varchar](100) NULL,
  [VATnum] [nvarchar](50) NULL,
  [comptel] [nvarchar](50) NULL,
  [SalesConsID] [int] NULL,
  [Comments] [varchar](8000) NULL,
  CONSTRAINT [PK_DealerClientID] PRIMARY KEY CLUSTERED ([DealerClientID])
)
ON [PRIMARY]
GO