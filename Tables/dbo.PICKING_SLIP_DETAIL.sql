CREATE TABLE [dbo].[PICKING_SLIP_DETAIL] (
  [LineID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [OriginDocType] [varchar](50) NULL,
  [OriginDocID] [bigint] NULL,
  [OriginLineID] [bigint] NULL,
  [QtyPicked] [float] NULL,
  [PickedBy] [int] NULL,
  [CheckedBy] [int] NULL,
  [DatePicked] [datetime] NULL,
  [DateChecked] [datetime] NULL,
  [Cancelled] [bit] NULL,
  [CancelledByUserID] [int] NULL,
  [CancelledDate] [datetime] NULL,
  [CancelledReason] [varchar](500) NULL,
  [IsPrinted] [bit] NULL,
  [QtyDebriefed] [int] NULL,
  [DebriefType] [varchar](50) NULL,
  [StockGroupID] [int] NULL,
  CONSTRAINT [PK_PICKING_SLIP_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_PICKING_SLIP_DETAIL_DocID]
  ON [dbo].[PICKING_SLIP_DETAIL] ([DocID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[PICKING_SLIP_DETAIL]
  ADD CONSTRAINT [FK_PICKING_SLIP_DETAIL_PICKING_SLIP_DETAIL_CheckedBy] FOREIGN KEY ([CheckedBy]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[PICKING_SLIP_DETAIL]
  ADD CONSTRAINT [FK_PICKING_SLIP_DETAIL_PICKING_SLIP_DETAIL_DocID] FOREIGN KEY ([DocID]) REFERENCES [dbo].[PICKING_SLIP_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[PICKING_SLIP_DETAIL]
  ADD CONSTRAINT [FK_PICKING_SLIP_DETAIL_PICKING_SLIP_DETAIL_PickedBy] FOREIGN KEY ([PickedBy]) REFERENCES [dbo].[Staff] ([StaffID])
GO