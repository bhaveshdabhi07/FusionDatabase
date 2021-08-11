CREATE TABLE [dbo].[Member] (
  [MemberID] [int] IDENTITY,
  [MemberNo] [varchar](1000) NULL,
  [EntityContactID] [int] NULL,
  [NoOfDependents] [int] NULL,
  [MemberOfSickFund] [bit] NULL,
  [MemberOfMedihelp] [bit] NULL,
  [StandardMember] [bit] NULL,
  [DateJoined] [datetime] NULL,
  [DateTerminated] [datetime] NULL,
  [ClaimDate] [datetime] NULL,
  [MedihelpNumber] [varchar](2000) NULL,
  [Comments] [nvarchar](max) NULL,
  [BranchName] [varchar](2000) NULL,
  [BranchNo] [varchar](1000) NULL,
  [AccountName] [varchar](2000) NULL,
  [AccountNumber] [varchar](2000) NULL,
  [AccountType] [int] NULL,
  [AccountBalance] [float] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [EmployerNumber] [varchar](5000) NULL,
  [EmployerName] [varchar](5000) NULL,
  [BankID] [int] NULL,
  CONSTRAINT [PK_Member] PRIMARY KEY CLUSTERED ([MemberID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO