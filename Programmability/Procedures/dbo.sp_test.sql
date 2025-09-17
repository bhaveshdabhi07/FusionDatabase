SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[sp_test]
as
begin

    insert into entity(Company) 
        values ('BBD1') -- put values here (from parameters?)

    insert into EntityContact(EntityID, FirstName, Surname, Email)
        values (SCOPE_IDENTITY(), 'Ntombi', 'Sikhosana', 'sikh.kayise@gmail.com')  -- put other values here (from parameters?)

insert into LeadDetails(EntityContactID, Notes)
values (SCOPE_IDENTITY(), 'These are notes to test')  -- put other values here (from parameters?)

end
GO