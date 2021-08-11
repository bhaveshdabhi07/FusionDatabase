CREATE TABLE [dbo].[FoodServicesMenuTypes] (
  [MenuTypeID] [int] IDENTITY,
  [MenuID] [int] NULL,
  [LookupID] [int] NULL,
  CONSTRAINT [PK_FoodServicesMenuTypes] PRIMARY KEY CLUSTERED ([MenuTypeID])
)
ON [PRIMARY]
GO