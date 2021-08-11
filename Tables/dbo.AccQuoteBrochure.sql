CREATE TABLE [dbo].[AccQuoteBrochure] (
  [AccQuoteBronchureID] [int] IDENTITY,
  [DocID] [int] NULL,
  [Path] [varchar](100) NULL,
  [EntityID] [int] NULL,
  [ContactID] [int] NULL,
  CONSTRAINT [PK_AccQuoteBrochure] PRIMARY KEY CLUSTERED ([AccQuoteBronchureID])
)
ON [PRIMARY]
GO