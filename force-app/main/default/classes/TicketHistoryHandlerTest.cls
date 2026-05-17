@isTest
private class TicketHistoryHandlerTest {

    @testSetup
    static void setupTestData() {
        try {
            Case c = new Case(
                Subject = 'Test Case for History',
                Status = 'New',
                Priority = 'Medium'
            );
            insert c;
        } catch (DmlException e) {
            System.debug('Case creation error (may have additional required fields): ' + e.getMessage());
        }
    }

    @isTest
    static void testInitialHistoryOnCreate() {
        List<Case> cases = [SELECT Id FROM Case WHERE Subject = 'Test Case for History' LIMIT 1];
        System.assertEquals(1, cases.size(), 'Test case should exist');

        List<Ticket_History__c> history = [
            SELECT Id, Status_Change__c
            FROM Ticket_History__c
            WHERE Case__c = :cases[0].Id
        ];

        System.assertEquals(1, history.size(), 'One history record should exist for case creation');
        System.assert(history[0].Status_Change__c.contains('Created'), 'History should contain Created');
    }

    @isTest
    static void testStatusChangeLogged() {
        List<Case> cases = [SELECT Id, Status FROM Case WHERE Subject = 'Test Case for History' LIMIT 1];
        System.assertEquals(1, cases.size(), 'Test case should exist');

        Case c = cases[0];
        c.Status = 'Working';

        Test.startTest();
        update c;
        Test.stopTest();

        List<Ticket_History__c> history = [
            SELECT Id, Status_Change__c
            FROM Ticket_History__c
            WHERE Case__c = :c.Id
            ORDER BY Change_Time__c DESC
        ];

        System.assertEquals(2, history.size(), 'Two history records should exist (create + status change)');
        System.assert(history[0].Status_Change__c.contains('Working'), 'Latest history should contain Working status');
    }
}
