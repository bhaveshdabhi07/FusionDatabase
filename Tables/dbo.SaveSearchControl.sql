CREATE TABLE [dbo].[SaveSearchControl] (
  [SaveSearchControlID] [int] IDENTITY,
  [SaveSearchFormID] [int] NULL,
  [ControlName] [varchar](50) NULL,
  [Value] [varchar](5000) NULL,
  [ExtraValue] [varchar](5000) NULL,
  [ExtraValueType] [varchar](50) NULL,
  [Type] [varchar](50) NULL,
  [DateSaved] [datetime] NULL,
  CONSTRAINT [PK_SaveSearchControl] PRIMARY KEY CLUSTERED ([SaveSearchControlID])
)
ON [PRIMARY]
GO