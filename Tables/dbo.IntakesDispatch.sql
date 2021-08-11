CREATE TABLE [dbo].[IntakesDispatch] (
  [IntakeDispatchID] [int] IDENTITY,
  [Transfers] [bit] NULL,
  [Manufacturing] [bit] NULL,
  [TotalUnits] [float] NULL,
  [CompFrom] [varchar](50) NULL,
  [CompTo] [varchar](50) NULL,
  [DocID] [int] NULL,
  [DocType] [varchar](50) NULL,
  [DocNo] [varchar](50) NULL,
  [DateCreated] [datetime] NULL,
  [UserID] [int] NULL,
  [Status] [varchar](50) NULL,
  [Supplier] [varchar](50) NULL,
  [Client] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([IntakeDispatchID])
)
ON [PRIMARY]
GO