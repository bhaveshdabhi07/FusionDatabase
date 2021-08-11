SET QUOTED_IDENTIFIER OFF

SET ANSI_NULLS ON
GO
Create Function [dbo].[entityDivisonList](@ID as int) Returns Varchar(8000)
AS
BEGIN
	DECLARE
	@templatename VARCHAR(500) ,
	@NameCollection VARCHAR(8000)
	DECLARE db_cursor CURSOR FOR
		select DISTINCT
			LD.Value [Desc]
		from   EntityDivision ED   WITH(NOLOCK)
		LEFT JOIN (select LookupID,Value From Lookup ) LD ON LD.LookupID = ED.DivisionID
		where  ED.EntityID = @ID
	OPEN db_cursor
		FETCH NEXT FROM db_cursor INTO @templatename
		set @NameCollection = ''
		WHILE @@FETCH_STATUS = 0
			BEGIN
				SET  @NameCollection = @NameCollection + @templatename + char(13)
				FETCH NEXT FROM db_cursor INTO @templatename
			END
	CLOSE db_cursor
	DEALLOCATE db_cursor
	return  @NameCollection
END
GO