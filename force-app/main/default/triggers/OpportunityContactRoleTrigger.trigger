trigger OpportunityContactRoleTrigger on OpportunityContactRole (after update) {
    new OpportunityContactRoleTriggerHandler().run();
}