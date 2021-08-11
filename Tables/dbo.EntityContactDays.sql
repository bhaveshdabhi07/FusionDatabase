CREATE TABLE [dbo].[EntityContactDays] (
  [EntityContactID] [int] NULL,
  [Sunday] [bit] NULL,
  [Monday] [bit] NULL,
  [Tuesday] [bit] NULL,
  [Wednesday] [bit] NULL,
  [Thursday] [bit] NULL,
  [Friday] [bit] NULL,
  [Saturday] [bit] NULL,
  [Interval] [int] NULL,
  [Frequency] [int] NULL,
  [EntityContactDaysID] [int] IDENTITY,
  CONSTRAINT [PK__EntityCo__5F6F8C2D36539195] PRIMARY KEY CLUSTERED ([EntityContactDaysID])
)
ON [PRIMARY]
GO