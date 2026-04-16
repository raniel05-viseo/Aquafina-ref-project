@IsTest
public with sharing class OpportunityContactRoleTriggerHandlerTest {
    static testMethod void testAfterUpdate() {
        // Create test Account, Opportunity, Contact
        Account acc = new Account(Name='Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name='Test Opp',
            StageName='Prospecting',
            CloseDate=System.today().addDays(30));
        insert opp;

        Contact con1 = new Contact(FirstName='Test', LastName='Contact', AccountId=acc.Id);
        insert con1;

        
        Contact con2 = new Contact(FirstName='Test', LastName='Contacts', AccountId=acc.Id);
        insert con2;

        Product2 prod = new Product2(Name='Test Product', IsActive=true);
        insert prod;

        // Get standard pricebook
        Id standardPricebookId = Test.getStandardPricebookId();

        // Create standard price book entry first
        PricebookEntry spbe = new PricebookEntry(
            Pricebook2Id=standardPricebookId,
            Product2Id=prod.Id,
            UnitPrice=100,
            IsActive=true);
        insert spbe;

        // Create custom pricebook
        Pricebook2 dstPb = new Pricebook2(Name='Distributor', IsActive=true);
        insert dstPb;


        Quote qt = new Quote(Name='Test Quote', OpportunityId=opp.Id, Status='In Review', PriceBook2Id=dstPb.Id);
        insert qt;

        OpportunityContactRole ocr = new OpportunityContactRole(
            OpportunityId=opp.Id,
            ContactId=con1.Id,
            IsPrimary = true,
            Role='Decision Maker');
        insert ocr;

        OpportunityContactRole ocr2 = new OpportunityContactRole(
            OpportunityId=opp.Id,
            ContactId=con2.Id,
            IsPrimary = false,
            Role='Decision Maker');
        insert ocr2;

        Test.startTest();


        Boolean errorOccurred = false;
        try {
            // Update the OpportunityContactRole to trigger afterUpdate
            ocr2.IsPrimary = true;
            update ocr2;
        } catch (DmlException e) {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Deal is Frozen'), 'Expected Deal is Frozen error');
        }

        Test.stopTest();

        OpportunityContactRole ocrAssert = [SELECT Id, IsPrimary FROM OpportunityContactRole WHERE Id =: ocr2.Id];
        System.assertEquals(false, ocrAssert.IsPrimary);
    }
}