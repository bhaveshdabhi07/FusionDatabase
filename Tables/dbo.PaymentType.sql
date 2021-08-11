CREATE TABLE [dbo].[PaymentType] (
  [PaymentTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [Type] [varchar](50) NULL,
  [Number] [int] NULL,
  [HostID] [int] NULL,
  CONSTRAINT [PK_PaymentType] PRIMARY KEY CLUSTERED ([PaymentTypeID])
)
ON [PRIMARY]
GO