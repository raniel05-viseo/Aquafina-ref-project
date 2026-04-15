import { LightningElement, api, wire, track } from 'lwc';
import {getRecord} from 'lightning/uiRecordApi';
import {getRelatedListRecords} from 'lightning/uiRelatedListApi';

import ModalSummary from './dealSummaryModal';

export default class DealSummary extends LightningElement {
    @api recordId;
    @track accountName = 'Loading...';
    @track stage = 'Loading...';

    @track primaryContactName = 'None';
    @track hasPrimaryContact = false;
    @track primaryContactHasEmail = false;

    @track syncedQuoteId = '';
    @track quoteName = 'No Synced Quote';
    @track quoteStatus = '';
    @track hasQuote = false;
    @track isQuoteAccepted = false;
    @track hasQuoteProducts = false;
    @track productOverview = 'No products added';

    @track totalListAmount = 0;
    @track totalDiscountedAmount = 0;
    @track effectiveDealDiscount = 0;
    @track netAmount = 0;
    @track vatAmount = 0;
    @track totalAmount = 0;

    
    @wire(getRecord, { recordId: "$recordId", fields: ['Opportunity.Account.Name', 'Opportunity.StageName', 'Opportunity.SyncedQuoteId' ] } )
    wiredOpp ({error, data}) {
        if (error) {
            console.error("Error fetching Opportunity", error);
        } else if (data) {
            this.accountName = data.fields.Account.displayValue || data.fields.Account.value?.fields.Name?.value || 'No Account';
            this.stage = data.fields.StageName.value;
            this.syncedQuoteId = data.fields.SyncedQuoteId.value;
            this.hasQuote = !!this.syncedQuoteId;
        }
    }
    
    @wire(getRelatedListRecords, { parentRecordId: "$recordId", relatedListId: 'OpportunityContactRoles', fields: [ 'OpportunityContactRole.IsPrimary', 'OpportunityContactRole.Contact.Name', 'OpportunityContactRole.Contact.Email' ] } )
    wiredContactRoles ({error, data}) {
        if (error) {
            console.error('Error: ', error)
        } else if (data) {
            debugger;
            if(data.records){
                console.log('Contact Rec: ', data.records[0]);
                const primary = data.records.find(cr=>cr.fields.IsPrimary.value === true);
                    if(primary){
                        this.hasPrimaryContact = true;
                        this.primaryContactName = primary.fields.Contact.value.fields.Name.value;
                        this.primaryContactHasEmail = !!primary.fields.Contact.value.fields.Email.value;
                    }else{
                        this.hasPrimaryContact = false;
                        this.primaryContactName = 'None';
                        this.primaryContactHasEmail = false;
                    }
            }
        }
    }
    
    
    @wire(getRecord, { recordId: "$syncedQuoteId", fields: [ 'Quote.Name', 'Quote.Status'  ] } )
    wiredQuote ({error, data}) {
        if (error) {
            console.log("Error: ", error);
        } else if (data) {
            this.quoteName = data.fields.Name.value;
            this.quoteStatus = data.fields.Status.value;
            this.isQuoteAccepted = this.quoteStatus === 'Approved';
        }
    }

    
    @wire(getRelatedListRecords, { parentRecordId: "$syncedQuoteId", relatedListId: 'QuoteLineItems', fields: ['QuoteLineItem.ListPrice', 'QuoteLineItem.TotalPrice', 'QuoteLineItem.Quantity', 'QuoteLineItem.Product2.Name' ], pageSize: 100 } )
    wiredQLIs ({error, data}) {
        if (error) {
            console.log('Error: ', error);
        } else if (data ) {
            if(data.records.length > 0){
            this.hasQuoteProducts = true;

            let listAmt = 0;
            let netAmt = 0;
            let products = [];

            data.records.forEach(qli => {
                const qty = qli.fields.Quantity.value || 0;
                const listPrice = qli.fields.ListPrice.value || 0;
                const totalPrice = qli.fields.TotalPrice.value || 0;
                const prodName = qli.fields.Product2.value.fields.Name.value || 'Unknown Product';

                listAmt += (listPrice * qty);
                netAmt += totalPrice;
                products.push(`${qty}x ${prodName}`);
            });
            this.totalListAmount = listAmt;
            this.netAmount = netAmt;
            this.productOverview = products.join(', ');
                
            }else{
                this.hasQuoteProducts = false;
                this.productOverview = 'No products added';
                this.totalListAmount = 0;
                this.netAmount = 0;
            }

            this.calculateDerivedFinancials();
        }
    }

    calculateDerivedFinancials(){
        this.totalDiscountedAmount = this.totalListAmount - this.netAmount;

        if(this.totalListAmount > 0){
            this.effectiveDealDiscount = this.totalDiscountedAmount / this.totalListAmount;

        }else{
            this.effectiveDealDiscount = 0;
        }

        this.vatAmount = this.netAmount * 0.20;
        this.totalAmount = this.netAmount + this.vatAmount;
    }

    get isFinancialsCalculated(){
        return this.totalListAmount > 0;
    }

    get checkHasQuote(){return this.getCheckObj(this.hasQuote, 'Quote exists');}
    get checkQuoteAccepted(){return this.getCheckObj(this.isQuoteAccepted, 'Selected Quote is Accepted/Approved');}
    get checkHasProducts(){ return this.getCheckObj(this.hasQuoteProducts, 'Quote has products');}
    get checkPrimaryContact(){ return this.getCheckObj(this.hasPrimaryContact, 'Primary Contact exists'); }
    get checkContactEmail(){ return this.getCheckObj(this.primaryContactHasEmail, 'Primary Contact has email');}
    get checkFinancials(){ return this.getCheckObj(this.isFinancialsCalculated, 'Financial totals can be calculated' );}

    getCheckObj(isTrue, label){
        return {
            label: label,
            isTrue: isTrue,
            iconName: isTrue ? 'utility:success' : 'utility:error',
            iconClass: isTrue ? 'icon-success' : 'icon-error',
            textClass: isTrue ? 'text-success' : 'text-error'
        };
    }

    async handleSummaryModal(){
        const result = await ModalSummary.open({
            size: 'large',
            accountName: this.accountName,
            primaryContactName: this.primaryContactName,
            stage: this.stage,
            quoteName: this.quoteName,
            productOverview: this.productOverview,
            checkHasQuote: this.checkHasQuote,
            checkQuoteAccepted: this.checkQuoteAccepted,
            checkHasProducts: this.checkHasProducts,
            checkPrimaryContact: this.checkPrimaryContact,
            checkContactEmail: this.checkContactEmail,
            checkFinancials: this.checkFinancials,
            totalListAmount: this.totalListAmount,
            totalDiscountedAmount: this.totalDiscountedAmount,
            effectiveDealDiscount: this.effectiveDealDiscount,
            netAmount: this.netAmount,
            vatAmount: this.vatAmount,
            totalAmount: this.totalAmount
        });
    }
}