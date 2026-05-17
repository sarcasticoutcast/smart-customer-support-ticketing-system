String sch = '0 0 * * * ?';
System.schedule('SLAEnforcer_Hourly', sch, new SLAEnforcer());
System.debug('SLA Enforcer scheduled to run every hour');
