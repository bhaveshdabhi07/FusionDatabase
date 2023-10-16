CREATE TABLE [dbo].[LinkLookup] (
  [LinkLookupID] [int] IDENTITY NOT FOR REPLICATION,
  [Value] [varchar](500) NULL,
  [class] [varchar](50) NULL,
  [LinkedTo] [int] NULL,
  [Comments] [varchar](200) NULL,
  [LocationID] [int] NULL,
  [InActive] [bit] NULL,
  [IsActive] [bit] NULL,
  [LinkedTo2] [int] NULL,
  [LinkedTo3] [int] NULL,
  [LinkedTo4] [decimal](18, 6) NULL,
  [LinkedTo5] [int] NULL,
  [LinkedTo6] [int] NULL,
  [LinkedTo7] [int] NULL,
  [Colour] [varchar](200) NULL,
  [Value2] [varchar](500) NULL,
  CONSTRAINT [PK_LinkLookup] PRIMARY KEY CLUSTERED ([LinkLookupID])
)
ON [PRIMARY]
GO