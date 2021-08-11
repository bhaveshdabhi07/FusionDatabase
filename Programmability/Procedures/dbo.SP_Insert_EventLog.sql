SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Insert_EventLog] (@Event VARCHAR(MAX), @Descr VARCHAR(MAX))
AS
/***************************************************************************
Created by        :     Ntombi Sikhosana
Created date      :     2019/03/22
Last modified by  :     Ntombi Sikhosana
Last modified     :     2019/03/2 08:40

***************************************************************************/
BEGIN
	DECLARE @date DATETIME = SYSDATETIME()

	INSERT INTO EventLog(LogTime, Event, Descr)
		VALUES (@date, @Event, @Descr);

END
GO