CREATE TABLE [dbo].[MemberDependent] (
  [DependentID] [int] IDENTITY,
  [MemberID] [int] NULL,
  [FirstName] [varchar](5000) NULL,
  [Surname] [varchar](5000) NULL,
  [BirthDate] [datetime] NULL,
  [Relation] [varchar](5000) NULL,
  [DateJoined] [datetime] NULL,
  [DateTerminated] [datetime] NULL,
  [IDNumber] [varchar](5000) NULL,
  CONSTRAINT [PK_MemberDependent] PRIMARY KEY CLUSTERED ([DependentID])
)
ON [PRIMARY]
GO