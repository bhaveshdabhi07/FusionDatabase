SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create view [dbo].[vwRptMailSubscribers] as 
select
case isnull(sendemail,0) 
  when 0 then 'Not Subscribed'
  else case isnull(len(replace(email, ' ', '')), 0)
         when 0 then 'No Address'
         else case dbo.fnValidEmail(email)
                when 0 then 'Invalid'
                else 'Valid'
              end
       end
end as [text],
count(*) as value, 0 as colour
from entitycontact
group by
case isnull(sendemail,0) 
  when 0 then 'Not Subscribed'
  else case isnull(len(replace(email, ' ', '')), 0)
         when 0 then 'No Address'
         else case dbo.fnValidEmail(email)
                when 0 then 'Invalid'
                else 'Valid'
              end
       end
end

GO