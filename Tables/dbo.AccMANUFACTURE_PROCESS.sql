CREATE TABLE [dbo].[AccMANUFACTURE_PROCESS] (
  [StockManufTypeID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NULL,
  [ManufType] [int] NULL,
  [ManufDesc] [varchar](8000) NULL,
  [DurationInMins] [float] NULL,
  [DurationInMinsPerUnit] [float] NULL,
  [MachineAreaID] [int] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [OutputID] [int] NULL,
  [MaterialLineID] [bigint] NULL,
  [ProcessRanking] [int] NULL,
  [ProcessStep] [int] NULL,
  [IsExternalContractor] [bit] NULL,
  [SupplierID] [int] NULL,
  [isComplete] [bit] NULL,
  [StatusID] [int] NULL,
  [DateCompleted] [datetime] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_PROCESS] PRIMARY KEY CLUSTERED ([StockManufTypeID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccMANUFACTURE_PROCESS]
  ADD CONSTRAINT [FK_AccMANUFACTURE_PROCESS_AccMANUFACTURE] FOREIGN KEY ([DocID]) REFERENCES [dbo].[AccMANUFACTURE] ([DocID])
GO

ALTER TABLE [dbo].[AccMANUFACTURE_PROCESS]
  ADD CONSTRAINT [FK_AccMANUFACTURE_PROCESS_AccMANUFACTURE_MATERIALS] FOREIGN KEY ([MaterialLineID]) REFERENCES [dbo].[AccMANUFACTURE_MATERIALS] ([LineID])
GO