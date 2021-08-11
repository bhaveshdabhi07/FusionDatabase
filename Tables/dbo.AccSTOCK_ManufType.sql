CREATE TABLE [dbo].[AccSTOCK_ManufType] (
  [StockManufTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [StockID] [int] NULL,
  [ManufType] [int] NULL,
  [ManufDesc] [varchar](8000) NULL,
  [DurationInMins] [float] NULL,
  [DurationInMinsPerUnit] [float] NULL,
  [IsExternalContractor] [bit] NULL,
  [SupplierID] [int] NULL,
  [ProcessStep] [int] NULL,
  [UseDays] [bit] NULL
)
ON [PRIMARY]
GO