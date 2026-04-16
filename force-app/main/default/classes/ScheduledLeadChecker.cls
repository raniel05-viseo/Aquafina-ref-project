public with sharing class ScheduledLeadChecker implements Schedulable{
    public void execute(SchedulableContext SC){
        
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        notification.setBody('This is body of the custom notification!');
        notification.setTitle('Hi this is first notification sent using apex!');
        notification.setSenderId(Userinfo.getUserId());
        CustomNotificationType type = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Lead_Closed_Notification'];
        notification.setNotificationTypeId(type.id);


        List<Lead> leadList = [SELECT Id, IsConverted, Status, LastModifiedDate, Automatic_Closed_Reason__c, OwnerId
        FROM Lead 
        WHERE LastModifiedDate < LAST_N_DAYS:60 AND IsConverted = false AND (Status != 'Qualified' OR Status != 'Disqualified')];
        
        List<Lead> updatedLeadList = new List<Lead>();
        for(Lead l : leadList){
            l.Status = 'Closed – Not Converted';
            l.Automatic_Closed_Reason__c = 'Closed due to not been updated for 60 days.';
            updatedLeadList.add(l);
            notification.setTargetId(l.Id); // target object id
            notification.send(new Set<String> {l.OwnerId});
        }
        update updatedLeadList;


    }
}