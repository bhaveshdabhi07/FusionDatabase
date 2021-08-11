SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create view [dbo].[vwRptSMSSubscribers] as 
select 
case isnull(sendsms,0) 
  when 0 then 'Not subscribed'
  else case len(isnull(dbo.fnGetNumbers(cell),0))
         when 0 then 'No Number'         
         when 10 then 'Valid'
         else 'Invalid'
       end
end as [text], 
count(*) as value, 0 as colour
from entitycontact
group by 
case isnull(sendsms,0) 
  when 0 then 'Not subscribed'
  else case len(isnull(dbo.fnGetNumbers(cell),0))
         when 0 then 'No Number'          
         when 10 then 'Valid'
         else 'Invalid'
       end
end 

GO