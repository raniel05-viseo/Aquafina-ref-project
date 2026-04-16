public with sharing class OpportunityConRoleTriggerHandlerHelper {

    public static void checkFrozenQuote(Map<Id, OpportunityContactRole> oldOcrMap, Map<Id, OpportunityContactRole> newOcrMap){
        Set<Id> notAllowedOppList = new Set<Id>();
        String userId = UserInfo.getUserId();
        String userRoleId = UserInfo.getUserRoleId();
        List<Quote> qtList = [SELECT Id, Status, OpportunityId, Opportunity.OwnerId, 
        Opportunity.Owner.ManagerId, Opportunity.Owner.Manager.UserRole.ParentRoleId 
        FROM Quote 
        WHERE Status = 'In Review' AND (Opportunity.Owner.ManagerId =:userId OR Opportunity.Owner.Manager.UserRole.ParentRoleId =: userRoleId)];

        for(Quote q : qtList){
            notAllowedOppList.add(q.OpportunityId);
        }

        for(OpportunityContactRole ocr: newOcrMap.values()){

            if(notAllowedOppList.contains(ocr.OpportunityId)){
                ocr.addError('Deal is Frozen. Cannot modify Primary Contact');
            }
        }

        
    }
}