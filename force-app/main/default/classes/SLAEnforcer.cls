global class SLAEnforcer implements Schedulable {
    global void execute(SchedulableContext sc) {
        System.enqueueJob(new SLAEnforcerAsync());
    }
}
