public with sharing class TicketHistoryHandler {
    public static void logStatusChange(Map<Id, Case> newMap, Map<Id, Case> oldMap) {
        if (newMap == null || newMap.isEmpty()) return;

        List<Ticket_History__c> historyList = new List<Ticket_History__c>();

        for (Id caseId : newMap.keySet()) {
            Case newCase = newMap.get(caseId);
            Case oldCase = oldMap.get(caseId);

            if (newCase.Status != oldCase.Status) {
                Ticket_History__c history = new Ticket_History__c(
                    Case__c = caseId,
                    Status_Change__c = oldCase.Status + ' → ' + newCase.Status,
                    Changed_By__c = UserInfo.getUserId(),
                    Change_Time__c = System.now()
                );
                historyList.add(history);
            }
        }

        if (!historyList.isEmpty()) {
            Database.insert(historyList, false);
        }
    }
}
