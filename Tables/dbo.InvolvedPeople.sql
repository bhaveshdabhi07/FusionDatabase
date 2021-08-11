CREATE TABLE [dbo].[InvolvedPeople] (
  [InvolvedID] [int] IDENTITY,
  [Firstname] [varchar](100) NULL,
  [surname] [varchar](100) NULL,
  [IDNumber] [varchar](20) NULL,
  [IsInjured] [bit] NULL,
  [InjTypeID] [int] NULL,
  [IncidentID] [int] NULL,
  CONSTRAINT [PK_InvolvedPeople] PRIMARY KEY CLUSTERED ([InvolvedID])
)
ON [PRIMARY]
GO