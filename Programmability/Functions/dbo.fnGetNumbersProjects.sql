SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE function [dbo].[fnGetNumbersProjects](@s varchar(200))
returns varchar(200)
as
begin
declare @i int
declare @out varchar(200)
declare @cur varchar(1)

  set @i = 1
  set @out = ''

  while (@i<=len(@s))
  begin
    set @cur = substring(@s, @i, 1)
    if (@cur > '0') and (@cur <= '9') set @out = @out + @cur
    set @i = @i + 1
  end

  return @out
end
GO