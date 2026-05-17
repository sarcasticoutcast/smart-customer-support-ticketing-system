public with sharing class CaseTriggerHandler {

    public static void beforeInsert(List<Case> newCases) {
        if (newCases == null || newCases.isEmpty()) return;
        List<Case> casesToAssign = new List<Case>();
        List<Integer> originalIndexes = new List<Integer>();
        for (Integer i = 0; i < newCases.size(); i++) {
            if (newCases[i].Assigned_Agent__c == null) {
                casesToAssign.add(newCases[i]);
                originalIndexes.add(i);
            }
        }
        if (casesToAssign.isEmpty()) return;
        List<AgentSelector.SelectionResult> results = AgentSelector.selectAgentsForCases(casesToAssign);
        for (Integer r = 0; r < results.size(); r++) {
            AgentSelector.SelectionResult sr = results[r];
            if (sr.agentUserId != null) {
                newCases[originalIndexes[r]].Assigned_Agent__c = sr.agentUserId;
            }
        }
    }

    public static void afterInsert(Map<Id, Case> newMap) {
        if (newMap == null || newMap.isEmpty()) return;
        List<Ticket_History__c> historyList = new List<Ticket_History__c>();
        for (Case c : newMap.values()) {
            historyList.add(new Ticket_History__c(
                Case__c = c.Id,
                Status_Change__c = 'Created to ' + c.Status,
                Changed_By__c = UserInfo.getUserId(),
                Change_Time__c = System.now(),
                Notes__c = 'Case created with status: ' + c.Status
            ));
        }
        if (!historyList.isEmpty()) Database.insert(historyList, false);
    }

    public static void afterUpdate(Map<Id, Case> newMap, Map<Id, Case> oldMap) {
        if (newMap == null || newMap.isEmpty()) return;
        List<Ticket_History__c> historyList = new List<Ticket_History__c>();
        for (Id caseId : newMap.keySet()) {
            Case newCase = newMap.get(caseId);
            Case oldCase = oldMap.get(caseId);
            if (newCase.Status != oldCase.Status) {
                historyList.add(new Ticket_History__c(
                    Case__c = caseId,
                    Status_Change__c = oldCase.Status + ' to ' + newCase.Status,
                    Changed_By__c = UserInfo.getUserId(),
                    Change_Time__c = System.now(),
                    Notes__c = 'Status changed from ' + oldCase.Status + ' to ' + newCase.Status
                ));
            }
        }
        if (!historyList.isEmpty()) Database.insert(historyList, false);
    }
}
