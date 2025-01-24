SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[spDynamicReport] (@FromDate date, @ContanerIds varchar(max), @DocIds varchar(MAX), @userId int)
as
select top 2000 Convert(varchar(8000),DD.LineID)	as [Field1],
*
From DEBTOR_DETAIL DD
GO