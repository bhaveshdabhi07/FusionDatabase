CREATE TABLE [dbo].[LookupDivision] (
  [LookupDivisionID] [bigint] IDENTITY,
  [LookupID] [int] NOT NULL,
  [DivisionID] [int] NOT NULL,
  CONSTRAINT [PK_LookupDivision] PRIMARY KEY CLUSTERED ([LookupDivisionID])
)
ON [PRIMARY]
GO