CREATE TABLE [dbo].[LookupDivision] (
  [LookupDivisionID] [bigint] IDENTITY,
  [LookupID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_LookupDivision] PRIMARY KEY CLUSTERED ([LookupDivisionID])
)
ON [PRIMARY]
GO