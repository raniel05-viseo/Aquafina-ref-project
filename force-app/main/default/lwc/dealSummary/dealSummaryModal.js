import { LightningElement, api } from 'lwc';
import LightningModal from 'lightning/modal';

export default class DealSummaryModal extends LightningModal {
    // Example public API to control modal visibility from parent if needed
    @api open = false;
    @api accountName = '';
    @api primaryContactName = '';
    @api stage = '';
    @api quoteName = '';
    @api productOverview = '';
    @api checkHasQuote = {};
    @api checkQuoteAccepted = {};
    @api checkHasProducts = {};
    @api checkPrimaryContact = {};
    @api checkContactEmail = {};
    @api checkFinancials = {};
    @api totalListAmount = 0;
    @api totalDiscountedAmount = 0;
    @api effectiveDealDiscount = 0;
    @api netAmount = 0;
    @api vatAmount = 0;
    @api totalAmount = 0;

    


    // Placeholder lifecycle to ensure file is non-empty and valid
    connectedCallback() {
        // no-op
    }

    // Example close handler stub (parent can listen for this event)
    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
    }
}