public class SLAEnforcerAsync implements System.Queueable {
    public void execute(System.QueueableContext qc) {
        Datetime nowDt = System.now();
        Datetime nearDt = nowDt.addHours(1);

        Set<Id> casesToProcess = new Set<Id>();
        List<Case> caseList = [
            SELECT Id, SLA_Status__c, Response_Deadline__c, Resolution_Deadline__c, Status, OwnerId
            FROM Case
            WHERE (Response_Deadline__c != null OR Resolution_Deadline__c != null)
            AND Status != 'Closed'
            LIMIT 200
        ];

        for (Case c : caseList) {
            casesToProcess.add(c.Id);
        }

        Set<Id> alreadyNotified = new Set<Id>();
        List<Task> existingTasks = [
            SELECT WhatId
            FROM Task
            WHERE WhatId IN :casesToProcess
            AND Subject = 'SLA Breached - Case Follow Up'
            AND Status != 'Completed'
        ];
        
        for (Task t : existingTasks) {
            alreadyNotified.add(t.WhatId);
        }

        List<Case> updates = new List<Case>();
        List<Task> tasks = new List<Task>();

        for (Case c : caseList) {
            String newStatus = null;
            Boolean isBreached = false;
            Boolean isAtRisk = false;

            if (c.Response_Deadline__c != null) {
                if (c.Response_Deadline__c <= nowDt) {
                    isBreached = true;
                } else if (c.Response_Deadline__c <= nearDt) {
                    isAtRisk = true;
                }
            }

            if (c.Resolution_Deadline__c != null) {
                if (c.Resolution_Deadline__c <= nowDt) {
                    isBreached = true;
                } else if (c.Resolution_Deadline__c <= nearDt) {
                    isAtRisk = true;
                }
            }

            if (isBreached) {
                newStatus = 'Breached';
            } else if (isAtRisk) {
                newStatus = 'At Risk';
            }

            if (newStatus != null && newStatus != c.SLA_Status__c) {
                c.SLA_Status__c = newStatus;
                updates.add(c);

                if (newStatus == 'Breached' && !alreadyNotified.contains(c.Id)) {
                    tasks.add(new Task(
                        Subject = 'SLA Breached - Case Follow Up',
                        WhatId = c.Id,
                        OwnerId = c.OwnerId,
                        ActivityDate = Date.today(),
                        Description = 'SLA has been breached. Immediate action required.'
                    ));
                    alreadyNotified.add(c.Id);
                }
            }
        }

        if (!updates.isEmpty()) {
            try {
                update updates;
            } catch (Exception e) {
                System.debug('SLAEnforcerAsync update error: ' + e.getMessage());
            }
        }

        if (!tasks.isEmpty()) {
            try {
                Database.insert(tasks, false);
            } catch (Exception e) {
                System.debug('SLAEnforcerAsync task insert error: ' + e.getMessage());
            }
        }
    }
}
