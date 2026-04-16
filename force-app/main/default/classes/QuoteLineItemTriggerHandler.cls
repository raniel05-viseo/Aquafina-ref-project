public with sharing class QuoteLineItemTriggerHandler extends TriggerHandler {
    public QuoteLineItemTriggerHandler() {

    }

    public override void beforeInsert(){
        QuoteLineItemTriggerHandlerHelper.checkDuplicateProduct((List<QuoteLineItem>) Trigger.new);
        QuoteLineItemTriggerHandlerHelper.checkFrozenQuote((List<QuoteLineItem>) Trigger.new);
    }

    public override void beforeUpdate(){
        QuoteLineItemTriggerHandlerHelper.checkFrozenQuote((List<QuoteLineItem>) Trigger.new);
    }

    public override void beforeDelete(){
        QuoteLineItemTriggerHandlerHelper.checkFrozenQuote((List<QuoteLineItem>) Trigger.old);
    }
}