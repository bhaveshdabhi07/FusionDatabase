CREATE TABLE [dbo].[EntityArrangement] (
  [ArrangementID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [ArrangementTypeID] [int] NULL,
  [IsActive] [bit] NULL,
  [OptionID] [int] NULL,
  [Comments] [nvarchar](max) NULL,
  CONSTRAINT [PK_EntityArrangement] PRIMARY KEY CLUSTERED ([ArrangementID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO