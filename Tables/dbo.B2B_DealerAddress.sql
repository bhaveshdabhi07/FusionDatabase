CREATE TABLE [dbo].[B2B_DealerAddress] (
  [DealerAddressID] [int] IDENTITY NOT FOR REPLICATION,
  [DealerClientID] [int] NULL,
  [Address] [nvarchar](255) NULL,
  [ComplexDetails] [nvarchar](255) NULL,
  [Area] [nvarchar](255) NULL,
  [Province] [nvarchar](255) NULL,
  [Code] [nvarchar](50) NULL,
  [Country] [nvarchar](255) NULL,
  [Direction] [nvarchar](255) NULL,
  CONSTRAINT [PK_DealerAddressID] PRIMARY KEY CLUSTERED ([DealerAddressID])
)
ON [PRIMARY]
GO