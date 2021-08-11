CREATE TABLE [dbo].[ReviewDetails] (
  [ReviewID] [int] IDENTITY,
  [ReviewMainID] [int] NULL,
  [ReviewAreaID] [int] NULL,
  [ReviewQuestion] [varchar](5000) NULL,
  [ReviewDesc] [varchar](5000) NULL,
  [PeriodID] [int] NULL,
  [UOMID] [int] NULL,
  [Weight] [decimal](18, 2) NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [ModifiedBy] [int] NULL,
  [Overallweight] [decimal](18, 2) NULL,
  [MeasureUnit] [varchar](255) NULL,
  CONSTRAINT [PK_ReviewDetails] PRIMARY KEY CLUSTERED ([ReviewID])
)
ON [PRIMARY]
GO