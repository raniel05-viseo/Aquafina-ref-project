import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue} from 'lightning/uiRecordApi';

import STATUS_FIELD from '@salesforce/schema/Quote.Status';

export default class ApprovalStatusWarningComponent extends LightningElement {
    @api recordId;
    status;

    @wire(getRecord, { recordId: '$recordId', fields: [STATUS_FIELD] })
    wiredQuote({ data, error }) {
        if (data) {
            this.status = getFieldValue(data, STATUS_FIELD);
        } else if (error) {
            this.status = undefined;
        }
    }

    
    get isDraft() {return this.status === 'Draft';}
    get isInReview() {return this.status === 'In Review';}
    get isApproved() {return this.status === 'Approved';}
    get isRejected() {return this.status === 'Rejected';}
}