public with sharing class AgentCaseListController {
    
    public class CaseWrapper {
        @AuraEnabled
        public Id caseId;
        
        @AuraEnabled
        public String caseNumber;
        
        @AuraEnabled
        public String subject;
        
        @AuraEnabled
        public String status;
        
        @AuraEnabled
        public String slaStatus;
        
        @AuraEnabled
        public String priority;
        
        @AuraEnabled
        public String category;
        
        @AuraEnabled
        public Datetime responseDeadline;
        
        @AuraEnabled
        public Datetime resolutionDeadline;
        
        public CaseWrapper(Case c) {
            this.caseId = c.Id;
            this.caseNumber = c.CaseNumber;
            this.subject = c.Subject;
            this.status = c.Status;
            this.slaStatus = c.SLA_Status__c;
            this.priority = c.Priority;
            this.category = c.Category__c;
            this.responseDeadline = c.Response_Deadline__c;
            this.resolutionDeadline = c.Resolution_Deadline__c;
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<CaseWrapper> getAgentCases() {
        List<CaseWrapper> result = new List<CaseWrapper>();
        
        List<Case> cases = [
            SELECT Id, CaseNumber, Subject, Status, SLA_Status__c, Priority, 
                   Category__c, Response_Deadline__c, Resolution_Deadline__c
            FROM Case
            WHERE Assigned_Agent__c = :UserInfo.getUserId()
            AND Status != 'Closed'
            ORDER BY Response_Deadline__c ASC NULLS LAST
            LIMIT 50
        ];
        
        for (Case c : cases) {
            result.add(new CaseWrapper(c));
        }
        
        return result;
    }
}
