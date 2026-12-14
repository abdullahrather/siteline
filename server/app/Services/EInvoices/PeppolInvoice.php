<?php

namespace App\Services\EInvoices;

use DOMDocument;
use DOMElement;

/**
 * Peppol BIS Billing 3.0 in the UBL 2.1 syntax: the e-invoice used across Europe and beyond.
 * A credit note is UBL's own document, CreditNote, with the same parts under other names.
 */
final class PeppolInvoice
{
    private const string INVOICE = 'urn:oasis:names:specification:ubl:schema:xsd:Invoice-2';

    private const string CREDIT_NOTE = 'urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2';

    private const string CAC = 'urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2';

    private const string CBC = 'urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2';

    private DOMDocument $xml;

    private function __construct(private readonly EInvoiceData $invoice)
    {
        $this->xml = new DOMDocument('1.0', 'UTF-8');
        $this->xml->formatOutput = true;
    }

    public static function render(EInvoiceData $invoice): string
    {
        return (new self($invoice))->build();
    }

    private function build(): string
    {
        $invoice = $this->invoice;
        $credit = $invoice->typeCode === '381';
        $root = $this->xml->createElementNS($credit ? self::CREDIT_NOTE : self::INVOICE, $credit ? 'CreditNote' : 'Invoice');
        $root->setAttributeNS('http://www.w3.org/2000/xmlns/', 'xmlns:cac', self::CAC);
        $root->setAttributeNS('http://www.w3.org/2000/xmlns/', 'xmlns:cbc', self::CBC);
        $this->xml->appendChild($root);

        $this->basic($root, 'CustomizationID', 'urn:cen.eu:en16931:2017#compliant#urn:fdc:peppol.eu:2017:poacc:billing:3.0');
        $this->basic($root, 'ProfileID', 'urn:fdc:peppol.eu:2017:poacc:billing:01:1.0');
        $this->basic($root, 'ID', $invoice->number);
        $this->basic($root, 'IssueDate', $invoice->issuedOn->toDateString());
        // A credit note has its due date with the payment means instead.
        if (! $credit) {
            $this->basic($root, 'DueDate', $invoice->dueOn->toDateString());
        }
        $this->basic($root, $credit ? 'CreditNoteTypeCode' : 'InvoiceTypeCode', $invoice->typeCode);
        $this->basic($root, 'DocumentCurrencyCode', $invoice->currency);
        $this->basic($root, 'BuyerReference', $invoice->buyerReference);
        // When the work was done: a period (BG-14) here, or a day (BT-72) under Delivery.
        if ($invoice->serviceFrom !== null && $invoice->serviceUntil !== null) {
            $period = $this->aggregate($root, 'InvoicePeriod');
            $this->basic($period, 'StartDate', $invoice->serviceFrom->toDateString());
            $this->basic($period, 'EndDate', $invoice->serviceUntil->toDateString());
        }
        foreach ($invoice->references as $earlier) {
            $reference = $this->aggregate($this->aggregate($root, 'BillingReference'), 'InvoiceDocumentReference');
            $this->basic($reference, 'ID', $earlier['number']);
            if ($earlier['issued_on'] !== null) {
                $this->basic($reference, 'IssueDate', $earlier['issued_on']->toDateString());
            }
        }

        $this->party($this->aggregate($root, 'AccountingSupplierParty'), $invoice->seller, seller: true);
        $this->party($this->aggregate($root, 'AccountingCustomerParty'), $invoice->buyer, seller: false);

        if ($invoice->serviceFrom !== null && $invoice->serviceUntil === null) {
            $this->basic($this->aggregate($root, 'Delivery'), 'ActualDeliveryDate', $invoice->serviceFrom->toDateString());
        }

        $means = $this->aggregate($root, 'PaymentMeans');
        $this->basic($means, 'PaymentMeansCode', '58'); // SEPA credit transfer
        if ($credit) {
            $this->basic($means, 'PaymentDueDate', $invoice->dueOn->toDateString());
        }
        $this->basic($means, 'PaymentID', $invoice->number);
        $account = $this->aggregate($means, 'PayeeFinancialAccount');
        $this->basic($account, 'ID', (string) $invoice->seller['iban']);
        $this->basic($account, 'Name', (string) $invoice->seller['name']);
        if ($invoice->seller['bic'] !== null) {
            $this->basic($this->aggregate($account, 'FinancialInstitutionBranch'), 'ID', $invoice->seller['bic']);
        }

        $taxTotal = $this->aggregate($root, 'TaxTotal');
        $this->amount($taxTotal, 'TaxAmount', $invoice->vat);
        foreach ($invoice->rates as $rate) {
            $subtotal = $this->aggregate($taxTotal, 'TaxSubtotal');
            $this->amount($subtotal, 'TaxableAmount', $rate['net']);
            $this->amount($subtotal, 'TaxAmount', $rate['vat']);
            $this->category($subtotal, 'TaxCategory', $rate['category'], $rate['rate'], $rate['reason_code'], $rate['reason']);
        }

        $totals = $this->aggregate($root, 'LegalMonetaryTotal');
        $this->amount($totals, 'LineExtensionAmount', $invoice->net);
        $this->amount($totals, 'TaxExclusiveAmount', $invoice->net);
        $this->amount($totals, 'TaxInclusiveAmount', $invoice->gross);
        if (bccomp($invoice->prepaid, '0', 2) !== 0) {
            $this->amount($totals, 'PrepaidAmount', $invoice->prepaid);
        }
        $this->amount($totals, 'PayableAmount', $invoice->due);

        foreach ($invoice->lines as $index => $line) {
            $element = $this->aggregate($root, $credit ? 'CreditNoteLine' : 'InvoiceLine');
            $this->basic($element, 'ID', (string) ($index + 1));
            $this->basic($element, $credit ? 'CreditedQuantity' : 'InvoicedQuantity', $line['quantity'])->setAttribute('unitCode', $line['unit']);
            $this->amount($element, 'LineExtensionAmount', $line['net']);
            $item = $this->aggregate($element, 'Item');
            $this->basic($item, 'Name', $line['description']);
            $this->category($item, 'ClassifiedTaxCategory', $line['category'], $line['rate']);
            $this->amount($this->aggregate($element, 'Price'), 'PriceAmount', $line['price']);
        }

        return (string) $this->xml->saveXML();
    }

    /** @param  array<string, string|null>  $details */
    private function party(DOMElement $parent, array $details, bool $seller): void
    {
        $party = $this->aggregate($parent, 'Party');
        // Checked before: scheme and identifier, such as 9930:DE123456789.
        [$scheme, $id] = explode(':', (string) $details['peppol_id'], 2);
        $this->basic($party, 'EndpointID', $id)->setAttribute('schemeID', $scheme);
        $this->basic($this->aggregate($party, 'PartyName'), 'Name', (string) $details['name']);

        $address = $this->aggregate($party, 'PostalAddress');
        $this->basic($address, 'StreetName', (string) $details['street']);
        $this->basic($address, 'CityName', (string) $details['city']);
        $this->basic($address, 'PostalZone', (string) $details['postal_code']);
        $this->basic($this->aggregate($address, 'Country'), 'IdentificationCode', (string) $details['country']);

        if (($details['vat_id'] ?? null) !== null) {
            $this->taxScheme($party, $details['vat_id'], 'VAT');
        }
        if ($seller && $details['tax_number'] !== null) {
            $this->taxScheme($party, $details['tax_number'], 'FC');
        }
        $this->basic($this->aggregate($party, 'PartyLegalEntity'), 'RegistrationName', (string) $details['name']);

        if ($seller) {
            $contact = $this->aggregate($party, 'Contact');
            $this->basic($contact, 'Name', (string) $details['name']);
            $this->basic($contact, 'Telephone', (string) $details['phone']);
            $this->basic($contact, 'ElectronicMail', (string) $details['email']);
        }
    }

    private function taxScheme(DOMElement $party, string $id, string $scheme): void
    {
        $tax = $this->aggregate($party, 'PartyTaxScheme');
        $this->basic($tax, 'CompanyID', $id);
        $this->basic($this->aggregate($tax, 'TaxScheme'), 'ID', $scheme);
    }

    private function category(DOMElement $parent, string $name, string $category, string $rate, ?string $reasonCode = null, ?string $reason = null): void
    {
        $element = $this->aggregate($parent, $name);
        $this->basic($element, 'ID', $category);
        $this->basic($element, 'Percent', $rate);
        if ($reasonCode !== null) {
            $this->basic($element, 'TaxExemptionReasonCode', $reasonCode);
        }
        if ($reason !== null) {
            $this->basic($element, 'TaxExemptionReason', $reason);
        }
        $this->basic($this->aggregate($element, 'TaxScheme'), 'ID', 'VAT');
    }

    private function aggregate(DOMElement $parent, string $name): DOMElement
    {
        return $parent->appendChild($this->xml->createElementNS(self::CAC, 'cac:'.$name));
    }

    private function basic(DOMElement $parent, string $name, string $value): DOMElement
    {
        $element = $this->xml->createElementNS(self::CBC, 'cbc:'.$name);
        $element->appendChild($this->xml->createTextNode($value));

        return $parent->appendChild($element);
    }

    private function amount(DOMElement $parent, string $name, string $value): void
    {
        $this->basic($parent, $name, $value)->setAttribute('currencyID', $this->invoice->currency);
    }
}
