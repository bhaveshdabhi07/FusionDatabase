CREATE TABLE [dbo].[Job_Isotope_Mapping] (
  [IsotopeLinkID] [int] IDENTITY,
  [JobID] [int] NULL,
  [DocID] [bigint] NULL,
  [LineID] [bigint] NULL,
  CONSTRAINT [PK_Job_Isotope_Mapping] PRIMARY KEY CLUSTERED ([IsotopeLinkID])
)
ON [PRIMARY]
GO