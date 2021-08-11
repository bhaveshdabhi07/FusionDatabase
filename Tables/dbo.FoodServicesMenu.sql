CREATE TABLE [dbo].[FoodServicesMenu] (
  [MenuID] [int] IDENTITY,
  [MenuName] [varchar](200) NULL,
  [MenuDescription] [varchar](200) NULL,
  [FoodServicesID] [int] NULL,
  [IsDefault] [bit] NULL,
  CONSTRAINT [PK_FoodServicesMenu] PRIMARY KEY CLUSTERED ([MenuID])
)
ON [PRIMARY]
GO