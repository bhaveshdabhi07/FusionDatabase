CREATE TABLE [dbo].[ODODescription] (
  [ODODescriptionID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [Description] [nvarchar](max) NULL,
  [ODODescStatusID] [int] NULL,
  [ODODescTypeID] [int] NULL,
  CONSTRAINT [PK_ODODescription] PRIMARY KEY CLUSTERED ([ODODescriptionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO