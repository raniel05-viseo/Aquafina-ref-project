@IsTest
public with sharing class QuoteLineItemTriggerHandlerTest {
    @IsTest
    static void testBeforeInsertAndUpdate() {
        // Create required test data: Account, Opportunity, Quote, Product2, Pricebook, PricebookEntry
        Account acc = new Account(Name='Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name='Test Opp',
            StageName='Prospecting',
            CloseDate=System.today().addDays(30),
            AccountId=acc.Id);
        insert opp;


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

        // Create custom pricebook entry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id=dstPb.Id,
            Product2Id=prod.Id,
            UnitPrice=100,
            IsActive=true);
        insert pbe;

        Quote qt = new Quote(Name='Test Quote', OpportunityId=opp.Id, Status='Draft', PriceBook2Id=dstPb.Id);
        insert qt;

        // Insert QuoteLineItem (before insert)
        QuoteLineItem qli = new QuoteLineItem();
        qli.Product2Id = prod.Id;
        qli.QuoteId = qt.Id;
        qli.Quantity = 200;
        qli.PricebookEntryId = pbe.Id;
        qli.Discount = 0.1;
        qli.UnitPrice = pbe.UnitPrice * 200;

        insert qli;

        // Verify first insert succeeded
        List<QuoteLineItem> insertedQli = [SELECT Id, Discount FROM QuoteLineItem WHERE Id = :qli.Id];
        System.assertEquals(1, insertedQli.size(), 'First QuoteLineItem should be inserted successfully');

        Test.startTest();
        // Try to insert duplicate product on same quote - should fail
        QuoteLineItem qli2 = new QuoteLineItem();
        qli2.Product2Id = prod.Id;  // Same product
        qli2.QuoteId = qt.Id;       // Same quote
        qli2.Quantity = 15;
        qli2.PricebookEntryId = pbe.Id;
        qli2.Discount = 0.15;

        Boolean errorOccurred = false;
        try {
            insert qli2;
        } catch (DmlException e) {
            errorOccurred = true;
            System.assert(e.getMessage().contains('Duplicate Product'), 'Expected duplicate product error');
        }

        Test.stopTest();

        // Verify duplicate was not inserted
        List<QuoteLineItem> qliItems = [SELECT Id, Discount FROM QuoteLineItem];
        System.assertEquals(1, qliItems.size(), 'Only one QuoteLineItem should exist (duplicate prevented)');
        System.assert(errorOccurred, 'DML exception should have occurred for duplicate product');
        
    }

    @IsTest
    static void testCheckFrozenQuote() {
        // List<Profile> profiles = [SELECT Id FROM Profile WHERE Name = 'Aquafina Sales' LIMIT 1];
        // List<UserRole> userRoleReps = [SELECT Id FROM UserRole WHERE Name = 'Sales Reps - France North' LIMIT 1];
        // List<UserRole> userRoleSOD = [SELECT Id FROM UserRole WHERE Name = 'SOD France' LIMIT 1];

        // if (profiles.isEmtpy()) {
        //     System.assert(false, 'Testing profile is missing');
        // }

        // Id profileId = profiles[0].Id;
        // User dummy = new User(FirstName = 'Sales', LastName = 'RepsFrance',
        //         Alias = 'srespF',
        //         Email = 'Sales.RepsFrance@dummy.com',
        //         EmailEncodingKey = 'UTF-8',
        //         LanguageLocaleKey = 'en_US',
        //         LocaleSidKey = 'en_US',
        //         ProfileId = profileId,
        //         TimeZoneSidKey = 'Europe/London',
        //         Username = 'Sales.SODFrance@dummy.com',
        //         UserRoleId = userRoleReps[0].Id);

        // insert dummy;

        // User dummy2 = new User(FirstName = 'Sales', LastName = 'SODFrance',
        //         Alias = 'srespF',
        //         Email = 'Sales.SODFrance@dummy.com',
        //         EmailEncodingKey = 'UTF-8',
        //         LanguageLocaleKey = 'en_US',
        //         LocaleSidKey = 'en_US',
        //         ProfileId = profileId,
        //         TimeZoneSidKey = 'Europe/London',
        //         Username = 'Sales.SODFrance@dummy.com',
        //         UserRoleId = userRoleSOD[0].Id);

        // insert dummy2;

        // System.runAs(dummy){
            
        // Create required test data: Account, Opportunity, Quote, Product2, Pricebook, PricebookEntry
        Account acc = new Account(Name='Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name='Test Opp',
            StageName='Prospecting',
            CloseDate=System.today().addDays(30),
            AccountId=acc.Id);
        insert opp;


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

        // Create custom pricebook entry
        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id=dstPb.Id,
            Product2Id=prod.Id,
            UnitPrice=100,
            IsActive=true);
        insert pbe;

        Quote qt = new Quote(Name='Test Quote', OpportunityId=opp.Id, Status='Draft', PriceBook2Id=dstPb.Id);
        insert qt;

        // Insert QuoteLineItem (before insert)
        QuoteLineItem qli = new QuoteLineItem();
        qli.Product2Id = prod.Id;
        qli.QuoteId = qt.Id;
        qli.Quantity = 200;
        qli.PricebookEntryId = pbe.Id;
        qli.Discount = 0.1;
        qli.UnitPrice = pbe.UnitPrice * 200;

        insert qli;

        // Verify first insert succeeded
        List<QuoteLineItem> insertedQli = [SELECT Id, Discount FROM QuoteLineItem WHERE Id = :qli.Id];
        System.assertEquals(1, insertedQli.size(), 'First QuoteLineItem should be inserted successfully');

        Test.startTest();
        Quote qt2 = [SELECT Id, Status FROM Quote WHERE Id =: qt.Id LIMIT 1];
        qt2.Status = 'In Review';
        update qt2;

        QuoteLineItem qli2 = [SELECT Id, Quantity FROM QuoteLineItem WHERE Id =: qli.Id LIMIT 1];

        // Try to insert duplicate product on same quote - should fail
        qli2.Quantity = 300;

        Boolean errorOccurred = false;
        try {
            update qli2;
        } catch (DmlException e) {
            errorOccurred = true;
            System.debug(e);
            System.assert(e.getMessage().contains('Deal is Frozen'), 'Expected Deal is Frozen error');
        }
        
        Boolean errorOccurred2 = false;
        try {
            delete qli2;
        } catch (DmlException e) {
            errorOccurred2 = true;
            System.debug(e);
            System.assert(e.getMessage().contains('Deal is Frozen'), 'Expected Deal is Frozen error');
        }

        Test.stopTest();

        // Verify duplicate was not inserted
        List<QuoteLineItem> qliItems = [SELECT Id, Discount, Quantity FROM QuoteLineItem];
        System.assertEquals(200, qliItems[0].Quantity, 'Quantity update should have been prevented)');
        System.assert(errorOccurred, 'DML exception should have occurred for duplicate product');
        
    }
}