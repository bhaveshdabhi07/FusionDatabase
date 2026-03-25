CREATE TABLE [dbo].[Lookup] (
  [LookupID] [int] IDENTITY NOT FOR REPLICATION,
  [Class] [nvarchar](50) NULL,
  [Value] [nvarchar](4000) NULL,
  [IsAllDiv] [bit] NULL,
  [TempID] [int] NULL,
  [Colour] [varchar](50) NULL,
  [info] [varchar](4000) NULL,
  [value2] [varchar](4000) NULL,
  [Hierarchy] [int] NULL,
  [IsDefault] [bit] NULL,
  [IsOnlineLookup] [bit] NULL,
  [TimeToExpiry] [int] NULL,
  [ExpiryType] [int] NULL,
  [IsRequired] [bit] NULL,
  [OrAlternative] [bit] NULL,
  [info2] [float] NULL,
  [Order] [int] NULL,
  [Time] [time] NULL,
  [IsVerificationRequired] [bit] NOT NULL CONSTRAINT [DF_Lookup_IsVerificationRequired] DEFAULT (0),
  [IsActive] [bit] NOT NULL DEFAULT (1),
  [IsEditable] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_Lookups] PRIMARY KEY CLUSTERED ([LookupID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_Lookup_Class]
  ON [dbo].[Lookup] ([Class])
  ON [PRIMARY]
GO