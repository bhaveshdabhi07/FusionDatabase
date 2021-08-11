SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


Create Procedure [dbo].[SP_ENTITY_UDFFIELD]
(
	@UDFFieldValues UDFFieldValues readonly
)
AS
BEGIN
	--Insert
	insert into CustomFieldValues(EntityID,CustomFieldID,Value,CustomForm,CapturedType)
	select uv.EntityID,uv.CustomFielD,uv.[Value],uv.CustomForm,uv.CapturedType from @UDFFieldValues uv
	left join CustomFieldValues cv on uv.EntityID=cv.EntityID and uv.CustomFielD=cv.CustomFieldID
	where cv.CustomFieldID is null

	--update
	UPDATE CustomFieldValues 
	SET Value = uv.Value
	FROM (select CustomFielD,EntityID,Value from @UDFFieldValues) AS uv
	join CustomFieldValues cv on uv.EntityID=cv.EntityID and uv.CustomFielD=cv.CustomFieldID
END
GO