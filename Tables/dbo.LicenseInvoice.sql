CREATE TABLE [dbo].[LicenseInvoice] (
  [DocID] [int] NOT NULL,
  [SLAID] [int] NULL,
  CONSTRAINT [PK_LicenseInvoice] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO