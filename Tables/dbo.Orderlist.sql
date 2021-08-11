CREATE TABLE [dbo].[Orderlist] (
  [OrderlistID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NULL,
  [Formname] [varchar](50) NULL,
  [Orderlist] [varchar](500) NULL,
  CONSTRAINT [PK_Orderlist] PRIMARY KEY CLUSTERED ([OrderlistID])
)
ON [PRIMARY]
GO