@isTest
private class AgentSelectorTest {
    
    @testSetup
    static void setupTestData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];

        User u1 = new User(
            FirstName = 'Agent',
            LastName = 'One',
            Alias = 'a1',
            Email = 'agent1@test.com',
            Username = 'agent1' + System.currentTimeMillis() + '@test.com',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'GMT',
            ProfileId = p.Id
        );

        User u2 = new User(
            FirstName = 'Agent',
            LastName = 'Two',
            Alias = 'a2',
            Email = 'agent2@test.com',
            Username = 'agent2' + System.currentTimeMillis() + '@test.com',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'GMT',
            ProfileId = p.Id
        );

        insert new List<User>{u1, u2};

        Agent_Profile__c ap1 = new Agent_Profile__c(
            Agent__c = u1.Id,
            Skills__c = 'billing;technical',
            Max_Open_Tickets__c = 5,
            Active__c = true
        );

        Agent_Profile__c ap2 = new Agent_Profile__c(
            Agent__c = u2.Id,
            Skills__c = 'account;general',
            Max_Open_Tickets__c = 5,
            Active__c = true
        );

        insert new List<Agent_Profile__c>{ap1, ap2};
    }

    @isTest
    static void testAssignment() {
        List<Case> newCases = new List<Case>();
        for (Integer i = 0; i < 5; i++) {
            Case c = new Case(
                Subject = 'Bulk Billing ' + i,
                Status = 'New',
                Priority = 'Medium',
                Category__c = 'Billing'
            );
            newCases.add(c);
        }

        Test.startTest();
        insert newCases;
        Test.stopTest();

        List<Case> assigned = [SELECT Id, Assigned_Agent__c FROM Case WHERE Id IN :newCases];
        System.assertEquals(5, assigned.size(), 'All cases should be inserted');
        
        Integer assignedCount = 0;
        for (Case c : assigned) {
            if (c.Assigned_Agent__c != null) assignedCount++;
        }
        System.assert(assignedCount > 0, 'At least some cases should be assigned');
    }

    @isTest
    static void testNoMatchingAgent() {
        List<Agent_Profile__c> profiles = [SELECT Id FROM Agent_Profile__c];
        for (Agent_Profile__c ap : profiles) {
            ap.Skills__c = 'billing';
        }
        update profiles;

        List<Case> newCases = new List<Case>();
        Case c = new Case(
            Subject = 'Technical Case',
            Status = 'New',
            Priority = 'Medium',
            Category__c = 'Technical'
        );
        newCases.add(c);

        Test.startTest();
        insert newCases;
        Test.stopTest();

        List<Case> result = [SELECT Id, Assigned_Agent__c FROM Case WHERE Id IN :newCases];
        System.assertEquals(1, result.size(), 'Case should be inserted');
        System.assertEquals(null, result[0].Assigned_Agent__c, 'No matching agent so should be null');
    }
}
