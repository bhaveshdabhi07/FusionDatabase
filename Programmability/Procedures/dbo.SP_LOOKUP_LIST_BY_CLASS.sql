SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_LOOKUP_LIST_BY_CLASS](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@Class as nvarchar(max)
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2020/08/04
--Modified by : 
--Last modified :
--Comments    : 
Declare @Count int=0

select @Count=COUNT(lkp.LookupID) from Lookup lkp
where Class=@Class

select @Count AS 'RowCount',lkp.LookupID,lkp.Value Name,lkp.info Description,isnull(lkp.IsRequired,'false') IsRequired from Lookup lkp
where Class=@Class
order by lkp.Value
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO