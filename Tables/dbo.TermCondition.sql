CREATE TABLE [dbo].[TermCondition] (
  [TermConditionID] [int] IDENTITY,
  [Type] [nvarchar](max) NULL,
  [DescHTML] [nvarchar](max) NULL,
  [BGImage] [varchar](5000) NULL,
  [BGColor] [varchar](50) NULL,
  [TextBGColor] [varchar](50) NULL,
  [TextBGTransparency] [float] NULL,
  [HeaderTextColor] [varchar](50) NULL,
  [BodyTextColor] [varchar](50) NULL,
  [Content2] [nvarchar](max) NULL,
  [IsHtmlOnly] [bit] NULL,
  CONSTRAINT [PK_TermCondition] PRIMARY KEY CLUSTERED ([TermConditionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO