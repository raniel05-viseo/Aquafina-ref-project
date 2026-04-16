@IsTest
public with sharing class ScheduledLeadCheckerTest {
    public static String CRON_EXP = '0 0 0 * * ?';
    @IsTest
    static void testScheduledJob(){
        List<Lead> leadList = Test.loadData(Lead.getSObjectType(), 'MockLeadData');
        
        //insert as user leadList;
        Map<Id, Lead> leadMap = new Map<Id, Lead>(leadList);

        Test.startTest();
        String jobId = System.schedule('ScheduledApexTest', CRON_EXP, new ScheduledLeadChecker());
        
        List<Lead> ld = [SELECT Id, Status FROM Lead WHERE Id in :leadMap.keySet() WITH USER_MODE];
        Assert.areNotEqual('Closed – Not Converted', ld[0].Status, 'Leads status changed before job has run');
        Test.stopTest();

        List<Lead> ld1 = [SELECT Id,Status, Automatic_Closed_Reason__c FROM Lead WHERE Id in :leadMap.keySet() WITH USER_MODE];
        Assert.areEqual(ld1[0].Status, 'Closed – Not Converted');
        Assert.areEqual(ld1[0].Automatic_Closed_Reason__c, 'Closed due to not been updated for 60 days.');

    

    }

}