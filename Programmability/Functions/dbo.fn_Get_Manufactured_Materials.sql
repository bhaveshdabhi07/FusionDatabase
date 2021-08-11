SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




-- =============================================
-- Author:		Hal Fynn
-- Create date: 2018/02/27 08:23
-- Modified date: 2018/04/30 13:50
-- =============================================
CREATE FUNCTION [dbo].[fn_Get_Manufactured_Materials]
(
	@DocID bigint,
	@LineID bigint
)
RETURNS 
@Components TABLE 
(
	DocID bigint,
	LineID Bigint,
	RootLineID bigint
)
AS
BEGIN
	-- Fill the table variable with the rows for your result set
	DECLARE @CurrentLineID as bigint	
	INSERT INTO @Components(DocID,LineID,RootLineID)
	SELECT @DocID,@LineID,@LineID

	SET @CurrentLineID = (SELECT MIN(LineID) FROM AccMANUFACTURE_MATERIALS WHERE (DocID =  @DocID  OR @DocID = 0) AND isnull(ComponentOfLineID,0) in (SELECT LineID FROM @Components))
	WHILE isnull(@CurrentLineID ,0) > 0 
	BEGIN                    
		SET @LineID = (SELECT Top 1 isnull(ComponentOfLineID,0) FROM AccMANUFACTURE_MATERIALS WHERE LineID =@CurrentLineID )
	
		INSERT INTO @Components(LineID, DocID, RootLineID)
		SELECT @CurrentLineID, @DocID, @LineID 
		
		UPDATE @Components
		SET RootLineID = c2.RootLineID 
		FROM @Components  C
		LEFT JOIN  (SELECT * FROM @Components) C2
		ON C.RootLineID = C2.LineID 
		WHERE C.LineID = @CurrentLineID
		AND C2.RootLineID <> 0
		
		SET @CurrentLineID = (SELECT MIN(LineID) FROM AccMANUFACTURE_MATERIALS WHERE (DocID =  @DocID OR @DocID = 0) AND LineID > @CurrentLineID  AND isnull(ComponentOfLineID,0) in (SELECT LineID FROM @Components))
	END	
	
	
	RETURN 
END
GO