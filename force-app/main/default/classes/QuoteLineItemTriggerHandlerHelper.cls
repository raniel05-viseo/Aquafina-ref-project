public with sharing class QuoteLineItemTriggerHandlerHelper {
    public static void checkDuplicateProduct(List<QuoteLineItem> qliList){
        Set<String> productQuoteCombination = new Set<String>();
        Map<Id, Product2> productMap = new Map<Id, Product2>([SELECT Id, Name FROM Product2]);
        Set<Id> addedProductIds = new Set<Id>();
        Set<Id> addedQuoteIds = new Set<Id>();
        for(QuoteLineItem qli: qliList){
            addedProductIds.add(qli.Product2Id);
            addedQuoteIds.add(qli.QuoteId);
        }
        for(QuoteLineItem qli: [SELECT Id, Product2Id, QuoteId, ProductQuoteCombination__c FROM QuoteLineItem WHERE Product2Id IN: addedProductIds AND QuoteId IN: addedQuoteIds]){
            productQuoteCombination.add(qli.ProductQuoteCombination__c);
        }

        for(QuoteLineItem qli: qliList){
            if(productQuoteCombination.contains(qli.ProductQuoteCombination__c)){
                qli.addError('Duplicate Product: ' + productMap.get(qli.Product2Id).Name );
            }
        }
    }

    public static void checkFrozenQuote(List<QuoteLineItem> qliList){
        Set<Id> quoteList = new Set<Id>();
        String userId = UserInfo.getUserId();
        String userRoleId = UserInfo.getUserRoleId();

        for(QuoteLineItem qli: qliList){
            quoteList.add(qli.QuoteId);
        }

        Map<Id, Quote> quoteMap = new Map<Id, Quote>([SELECT Id, Status, Opportunity.OwnerId, Opportunity.Owner.ManagerId, Opportunity.Owner.Manager.UserRole.ParentRoleId FROM Quote WHERE Id IN: quoteList AND Status = 'In Review']);
        for(QuoteLineItem qli: qliList){
            Quote qt = quoteMap.get(qli.QuoteId);


            if(qt != null && 
                (qt.Opportunity.Owner.ManagerId != userId || 
                qt.Opportunity.Owner.Manager.UserRole.ParentRoleId != userRoleId)){
                qli.addError('Deal is Frozen');
            }
        }
    }
}