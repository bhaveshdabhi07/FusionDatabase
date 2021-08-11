CREATE TABLE [dbo].[CRMEntityMultiselect] (
  [CRMMultiSelectID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [MultiselectID] [int] NULL,
  [Type] [int] NULL,
  [EntityContactID] [int] NULL,
  CONSTRAINT [PK_CRMEntityMultiselect] PRIMARY KEY CLUSTERED ([CRMMultiSelectID])
)
ON [PRIMARY]
GO