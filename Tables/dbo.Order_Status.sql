CREATE TABLE [dbo].[Order_Status] (
  [OrderStatusID] [bigint] IDENTITY,
  [Datecaptured] [datetime] NULL CONSTRAINT [DF_Order_Status_Datecaptured] DEFAULT (getdate()),
  [DocID] [bigint] NULL,
  [OrderNo] [varchar](50) NULL,
  [Feedback] [nvarchar](300) NULL,
  [Status] [varchar](50) NULL
)
ON [PRIMARY]
GO