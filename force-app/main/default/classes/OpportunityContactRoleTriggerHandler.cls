public with sharing class OpportunityContactRoleTriggerHandler extends TriggerHandler{
    public OpportunityContactRoleTriggerHandler() {

    }

    public override void afterUpdate(){
        OpportunityConRoleTriggerHandlerHelper.checkFrozenQuote((Map<Id, OpportunityContactRole>) Trigger.oldMap, (Map<Id, OpportunityContactRole>) Trigger.newMap);
    }
}