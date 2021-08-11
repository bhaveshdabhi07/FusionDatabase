CREATE TABLE [dbo].[StaffCommission] (
  [StaffCommID] [bigint] IDENTITY,
  [CommDescription] [varchar](250) NULL,
  [CommType] [int] NULL,
  [CommPercent] [int] NULL,
  [CommFixed] [float] NULL,
  [BreakPointType] [int] NULL,
  [MinQty] [float] NULL,
  [MinAmt] [float] NULL,
  [StaffID] [int] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [BasedOn] [int] NULL,
  CONSTRAINT [PK_AccStaffDiscount] PRIMARY KEY CLUSTERED ([StaffCommID])
)
ON [PRIMARY]
GO