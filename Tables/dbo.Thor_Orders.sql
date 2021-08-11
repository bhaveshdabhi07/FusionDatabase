CREATE TABLE [dbo].[Thor_Orders] (
  [RecordID] [bigint] IDENTITY,
  [DocNo] [nvarchar](50) NULL,
  [DocType] [varchar](50) NULL,
  [ThorMessage] [varchar](5000) NULL,
  [Datecaptured] [datetime] NULL CONSTRAINT [DF_Thor_Orders_Datecaptured] DEFAULT (getdate())
)
ON [PRIMARY]
GO