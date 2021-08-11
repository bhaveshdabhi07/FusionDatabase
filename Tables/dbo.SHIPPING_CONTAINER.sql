CREATE TABLE [dbo].[SHIPPING_CONTAINER] (
  [ShippingContainerID] [bigint] IDENTITY,
  [ContainerNo] [varchar](255) NULL,
  [TransporterID] [int] NULL,
  [TransporterRefNumber] [varchar](255) NULL,
  [ShippingManifestID] [bigint] NULL,
  [IndentNumber] [varchar](255) NULL,
  [SealNumber] [varchar](255) NULL,
  [ProcedureID] [int] NULL,
  CONSTRAINT [PK_SHIPPING_CONTAINER] PRIMARY KEY CLUSTERED ([ShippingContainerID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[SHIPPING_CONTAINER]
  ADD CONSTRAINT [FK_SHIPPING_CONTAINER_SHIPPING_MANIFEST] FOREIGN KEY ([ShippingManifestID]) REFERENCES [dbo].[SHIPPING_MANIFEST] ([ShippingManifestID])
GO