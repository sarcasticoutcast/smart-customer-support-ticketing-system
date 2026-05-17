public with sharing class AgentSelector {
    public class SelectionResult {
        public Id caseId;
        public Id agentUserId;
        public Integer listIndex;
        
        public SelectionResult(Id cId, Id aId, Integer idx) {
            this.caseId = cId;
            this.agentUserId = aId;
            this.listIndex = idx;
        }
    }

    private static Map<String, String> categoryToSkill = new Map<String, String>{
        'Billing' => 'billing',
        'Technical' => 'technical',
        'Account' => 'account',
        'General' => 'general',
        'Other' => 'general'
    };

    public static List<SelectionResult> selectAgentsForCases(List<Case> caseList) {
        if (caseList == null || caseList.isEmpty()) return new List<SelectionResult>();

        Map<Integer, String> indexToSkill = new Map<Integer, String>();
        Set<String> skillsNeeded = new Set<String>();
        
        for (Integer i = 0; i < caseList.size(); i++) {
            Case c = caseList[i];
            String cat = c.Category__c;
            String needed = categoryToSkill.containsKey(cat) ? categoryToSkill.get(cat) : 'general';
            indexToSkill.put(i, needed);
            skillsNeeded.add(needed);
        }

        List<Agent_Profile__c> agentProfiles = [
            SELECT Id, Agent__c, Skills__c, Max_Open_Tickets__c, Active__c
            FROM Agent_Profile__c
            WHERE Active__c = true
            AND Agent__c != null
            LIMIT 200
        ];

        if (agentProfiles.isEmpty()) {
            List<SelectionResult> emptyRes = new List<SelectionResult>();
            for (Integer i = 0; i < caseList.size(); i++) {
                emptyRes.add(new SelectionResult(null, null, i));
            }
            return emptyRes;
        }

        Map<Id, Agent_Profile__c> userToProfile = new Map<Id, Agent_Profile__c>();
        for (Agent_Profile__c ap : agentProfiles) {
            if (ap.Agent__c != null) userToProfile.put(ap.Agent__c, ap);
        }
        
        if (userToProfile.isEmpty()) {
            List<SelectionResult> emptyRes = new List<SelectionResult>();
            for (Integer i = 0; i < caseList.size(); i++) {
                emptyRes.add(new SelectionResult(null, null, i));
            }
            return emptyRes;
        }

        Map<Id, Integer> openCounts = new Map<Id, Integer>();
        List<AggregateResult> aggr = [
            SELECT Assigned_Agent__c a, COUNT(Id) cnt
            FROM Case
            WHERE Assigned_Agent__c IN :userToProfile.keySet()
            AND Status != 'Closed'
            GROUP BY Assigned_Agent__c
        ];
        
        for (AggregateResult ar : aggr) {
            Id uid = (Id) ar.get('a');
            Integer cnt = Integer.valueOf(String.valueOf(ar.get('cnt')));
            openCounts.put(uid, cnt);
        }
        
        for (Id uid : userToProfile.keySet()) {
            if (!openCounts.containsKey(uid)) openCounts.put(uid, 0);
        }

        List<SelectionResult> results = new List<SelectionResult>();

        for (Integer i = 0; i < caseList.size(); i++) {
            String needed = indexToSkill.get(i);
            Id chosen = null;
            Integer chosenOpen = 9999999;
            
            for (Id uid : userToProfile.keySet()) {
                Agent_Profile__c ap = userToProfile.get(uid);
                if (String.isBlank(ap.Skills__c)) continue;
                
                List<String> parts = new List<String>();
                for (String s : ap.Skills__c.split(';')) {
                    if (s != null) parts.add(s.trim().toLowerCase());
                }
                
                if (!parts.contains(needed.toLowerCase())) continue;
                
                Integer oc = openCounts.containsKey(uid) ? openCounts.get(uid) : 0;
                Integer maxOpen = (ap.Max_Open_Tickets__c == null) ? 9999999 : Integer.valueOf(ap.Max_Open_Tickets__c);
                
                if (oc < maxOpen && oc < chosenOpen) {
                    chosenOpen = oc;
                    chosen = uid;
                }
            }
            
            results.add(new SelectionResult(null, chosen, i));
            if (chosen != null) openCounts.put(chosen, openCounts.get(chosen) + 1);
        }

        return results;
    }
}
