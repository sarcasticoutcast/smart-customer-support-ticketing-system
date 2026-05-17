import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getAgentCases from '@salesforce/apex/AgentCaseListController.getAgentCases';

export default class AgentCaseList extends NavigationMixin(LightningElement) {
    @track cases = [];
    @track isLoading = true;
    @track hasError = false;

    @wire(getAgentCases)
    wiredCases({ error, data }) {
        if (data) {
            this.isLoading = false;
            this.hasError = false;
            this.cases = data.map(c => ({
                ...c,
                caseUrl: '/' + c.caseId,
                slaBadgeClass: this.getSLABadgeClass(c.slaStatus),
                responseDeadlineFormatted: c.responseDeadline 
                    ? new Date(c.responseDeadline).toLocaleString() 
                    : 'Not Set'
            }));
        } else if (error) {
            this.isLoading = false;
            this.hasError = true;
            console.error('Error loading cases:', error);
        }
    }

    get isEmpty() {
        return !this.isLoading && !this.hasError && this.cases.length === 0;
    }

    get hasCases() {
        return !this.isLoading && !this.hasError && this.cases.length > 0;
    }

    get caseCount() {
        return this.cases.length;
    }

    getSLABadgeClass(slaStatus) {
        if (slaStatus === 'Breached') {
            return 'slds-badge slds-theme_error';
        } else if (slaStatus === 'At Risk') {
            return 'slds-badge slds-theme_warning';
        } else if (slaStatus === 'Within SLA') {
            return 'slds-badge slds-theme_success';
        }
        return 'slds-badge';
    }
}
