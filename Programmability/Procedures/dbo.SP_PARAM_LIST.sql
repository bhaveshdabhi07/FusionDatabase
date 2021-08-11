SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_PARAM_LIST]
(
	@SPName nvarchar(max) null
)
as
Begin
	select
   'Name' = name,
   'Content'   = type_name(user_type_id)
   --'Length'   = max_length,
   --'Prec'   = case when type_name(system_type_id) = 'uniqueidentifier' 
   --           then precision
   --           else OdbcPrec(system_type_id, max_length, precision) end,
   --'Scale'   = OdbcScale(system_type_id, scale),
   --'Param_order'  = parameter_id,
   --'Collation'   = convert(sysname, 
   --                case when system_type_id in (35, 99, 167, 175, 231, 239)
   --                then ServerProperty('collation') end)

  from sys.parameters where object_id = object_id(@SPName)
End
GO