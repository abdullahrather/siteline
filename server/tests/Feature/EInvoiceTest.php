<?php

use App\Enums\Role;
use App\Models\Invoice;
use App\Models\User;
use horstoeko\zugferd\ZugferdDocumentPdfReader;
use Illuminate\Support\Carbon;
use Illuminate\Testing\TestResponse;

/**
 * An issued invoice with labour, materials, a discount, a 7 % line and a 0 % line, to a
 * customer with a VAT ID.
 */
function eInvoice(User $office): Invoice
{
    $job = invoiceJob($office);
    $office->company->update(['peppol_id' => '9930:DE999999999']);
    $job->customer->update(['vat_id' => 'DE123456789', 'peppol_id' => '9930:DE123456789']);
    $id = test()->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    test()->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14', 'lines' => [
        ...invoiceLines(),
        ['description' => 'Wiring guide (book)', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => 24.9, 'vat_rate' => 7],
        ['description' => 'Solar module', 'quantity' => 2, 'unit' => 'piece', 'unit_price' => 180, 'vat_rate' => 0],
        ['description' => 'Discount', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => -5.5, 'vat_rate' => 19],
    ]])->assertOk();
    test()->postJson("/api/invoices/{$id}/issue")->assertOk();

    return Invoice::findOrFail($id);
}

/** The response's XML, searchable with the given namespace prefixes. */
function eInvoiceXml(TestResponse $response, array $namespaces): DOMXPath
{
    $document = new DOMDocument;
    $document->loadXML((string) $response->getContent());
    $xpath = new DOMXPath($document);
    foreach ($namespaces as $prefix => $uri) {
        $xpath->registerNamespace($prefix, $uri);
    }

    return $xpath;
}

/** Keeps the file for the KoSIT validator, when CI asks for it (see scripts/validate-einvoices.sh). */
function keepForValidation(TestResponse $response, string $name): void
{
    if (is_string($directory = getenv('EINVOICE_SAMPLES')) && $directory !== '') {
        @mkdir($directory, recursive: true);
        file_put_contents("{$directory}/{$name}", $response->getContent());
    }
}

beforeEach(fn () => Carbon::setTestNow('2026-12-14 10:00:00'));

it('writes the invoice as XRechnung', function () {
    $invoice = eInvoice(member(Role::Office));

    $response = $this->get("/api/invoices/{$invoice->id}/e-invoice?format=xrechnung")
        ->assertOk()
        ->assertHeader('Content-Type', 'application/xml')
        ->assertDownload('2026-0001-xrechnung.xml');
    keepForValidation($response, 'xrechnung.xml');
    $xml = eInvoiceXml($response, [
        'rsm' => 'urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100',
        'ram' => 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100',
        'udt' => 'urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100',
    ]);
    $value = fn (string $path) => $xml->evaluate("string({$path})");

    expect($value('//rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter/ram:ID'))
        ->toBe('urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0')
        ->and($value('//rsm:ExchangedDocument/ram:ID'))->toBe('2026-0001')
        ->and($value('//rsm:ExchangedDocument/ram:TypeCode'))->toBe('380')
        ->and($value('//rsm:ExchangedDocument/ram:IssueDateTime/udt:DateTimeString'))->toBe('20261214')
        // No buyer reference given, so the invoice number stands in.
        ->and($value('//ram:BuyerReference'))->toBe('2026-0001')
        ->and($value('//ram:SellerTradeParty/ram:URIUniversalCommunication/ram:URIID'))->toBe('office@lindqvist.example')
        ->and($value('//ram:SellerTradeParty/ram:DefinedTradeContact/ram:TelephoneUniversalCommunication/ram:CompleteNumber'))->toBe('+49 30 5550 1234')
        ->and($value('//ram:SellerTradeParty/ram:SpecifiedTaxRegistration/ram:ID[@schemeID="VA"]'))->toBe('DE999999999')
        ->and($value('//ram:BuyerTradeParty/ram:Name'))->toBe('Hoffmann Bakery')
        ->and($value('//ram:BuyerTradeParty/ram:SpecifiedTaxRegistration/ram:ID[@schemeID="VA"]'))->toBe('DE123456789')
        ->and($value('//ram:BuyerTradeParty/ram:URIUniversalCommunication/ram:URIID'))->toBe('orders@hoffmann.example')
        ->and($value('//ram:SpecifiedTradeSettlementPaymentMeans/ram:TypeCode'))->toBe('58')
        ->and($value('//ram:PayeePartyCreditorFinancialAccount/ram:IBANID'))->toBe('DE89370400440532013000')
        ->and($value('//ram:SpecifiedTradePaymentTerms/ram:DueDateDateTime/udt:DateTimeString'))->toBe('20261228')
        // The service date, which German invoices have to state.
        ->and($value('//ram:ApplicableHeaderTradeDelivery/ram:ActualDeliverySupplyChainEvent/ram:OccurrenceDateTime/udt:DateTimeString'))->toBe('20261214')
        ->and($value('count(//ram:IncludedSupplyChainTradeLineItem)'))->toBe('6')
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[1]/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity'))->toBe('1.830')
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[1]/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity/@unitCode'))->toBe('HUR')
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[3]/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity/@unitCode'))->toBe('MTR')
        // The discount: a negative quantity at a positive price.
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[6]/ram:SpecifiedLineTradeDelivery/ram:BilledQuantity'))->toBe('-1.000')
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[6]/ram:SpecifiedLineTradeAgreement/ram:NetPriceProductTradePrice/ram:ChargeAmount'))->toBe('5.50')
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[6]/ram:SpecifiedLineTradeSettlement/ram:SpecifiedTradeSettlementLineMonetarySummation/ram:LineTotalAmount'))->toBe('-5.50')
        ->and($value('//ram:IncludedSupplyChainTradeLineItem[5]/ram:SpecifiedLineTradeSettlement/ram:ApplicableTradeTax/ram:CategoryCode'))->toBe('Z')
        ->and($value('count(//ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax)'))->toBe('3')
        // 161.74 at 19 % (30.73 VAT), 24.90 at 7 % (1.74), 360.00 at 0 %.
        ->and($value('//ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:LineTotalAmount'))->toBe('546.64')
        ->and($value('//ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:TaxTotalAmount'))->toBe('32.47')
        ->and($value('//ram:SpecifiedTradeSettlementHeaderMonetarySummation/ram:DuePayableAmount'))->toBe('579.11');
});

it('writes the invoice as Peppol BIS Billing', function () {
    $invoice = eInvoice(member(Role::Office));

    $response = $this->get("/api/invoices/{$invoice->id}/e-invoice?format=peppol")
        ->assertOk()
        ->assertDownload('2026-0001-peppol.xml');
    keepForValidation($response, 'peppol.xml');
    $xml = eInvoiceXml($response, [
        'ubl' => 'urn:oasis:names:specification:ubl:schema:xsd:Invoice-2',
        'cac' => 'urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2',
        'cbc' => 'urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2',
    ]);
    $value = fn (string $path) => $xml->evaluate("string({$path})");

    expect($value('/ubl:Invoice/cbc:CustomizationID'))->toBe('urn:cen.eu:en16931:2017#compliant#urn:fdc:peppol.eu:2017:poacc:billing:3.0')
        ->and($value('/ubl:Invoice/cbc:ID'))->toBe('2026-0001')
        ->and($value('/ubl:Invoice/cbc:IssueDate'))->toBe('2026-12-14')
        ->and($value('/ubl:Invoice/cbc:DueDate'))->toBe('2026-12-28')
        ->and($value('/ubl:Invoice/cbc:BuyerReference'))->toBe('2026-0001')
        ->and($value('/ubl:Invoice/cac:Delivery/cbc:ActualDeliveryDate'))->toBe('2026-12-14')
        ->and($value('//cac:AccountingSupplierParty//cbc:EndpointID'))->toBe('DE999999999')
        ->and($value('//cac:AccountingSupplierParty//cbc:EndpointID/@schemeID'))->toBe('9930')
        ->and($value('//cac:AccountingSupplierParty//cac:Contact/cbc:ElectronicMail'))->toBe('office@lindqvist.example')
        ->and($value('//cac:AccountingSupplierParty//cac:PartyTaxScheme[cac:TaxScheme/cbc:ID="VAT"]/cbc:CompanyID'))->toBe('DE999999999')
        ->and($value('//cac:AccountingCustomerParty//cbc:EndpointID'))->toBe('DE123456789')
        ->and($value('//cac:AccountingCustomerParty//cac:PartyTaxScheme/cbc:CompanyID'))->toBe('DE123456789')
        ->and($value('//cac:PayeeFinancialAccount/cbc:ID'))->toBe('DE89370400440532013000')
        ->and($value('count(//cac:InvoiceLine)'))->toBe('6')
        ->and($value('//cac:InvoiceLine[1]/cbc:InvoicedQuantity'))->toBe('1.830')
        ->and($value('//cac:InvoiceLine[1]/cbc:InvoicedQuantity/@unitCode'))->toBe('HUR')
        ->and($value('//cac:InvoiceLine[6]/cbc:InvoicedQuantity'))->toBe('-1.000')
        ->and($value('//cac:InvoiceLine[6]/cbc:LineExtensionAmount'))->toBe('-5.50')
        ->and($value('//cac:InvoiceLine[6]/cac:Price/cbc:PriceAmount'))->toBe('5.50')
        ->and($value('//cac:InvoiceLine[5]/cac:Item/cac:ClassifiedTaxCategory/cbc:ID'))->toBe('Z')
        ->and($value('count(//cac:TaxTotal/cac:TaxSubtotal)'))->toBe('3')
        ->and($value('//cac:LegalMonetaryTotal/cbc:LineExtensionAmount'))->toBe('546.64')
        ->and($value('//cac:TaxTotal/cbc:TaxAmount'))->toBe('32.47')
        ->and($value('//cac:LegalMonetaryTotal/cbc:PayableAmount'))->toBe('579.11')
        ->and($value('//cac:LegalMonetaryTotal/cbc:PayableAmount/@currencyID'))->toBe('EUR');
});

it('routes the invoice with the customer\'s buyer reference, such as a Leitweg-ID', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    // A public body: Peppol delivers to its Leitweg-ID (scheme 0204).
    $office->company->update(['peppol_id' => '9930:DE999999999']);
    $job->customer->update(['buyer_reference' => '991-12345-67', 'peppol_id' => '0204:991-12345-67']);
    $id = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    // Work over several days: a service period.
    Invoice::findOrFail($id)->update(['service_until' => '2026-12-16']);
    $this->postJson("/api/invoices/{$id}/issue")->assertOk();
    // Set when the invoice was issued; a later change doesn't apply to it.
    $job->customer->update(['buyer_reference' => 'changed']);

    $response = $this->get("/api/invoices/{$id}/e-invoice?format=xrechnung")->assertOk();
    keepForValidation($response, 'xrechnung-leitweg.xml');
    $xml = eInvoiceXml($response, [
        'ram' => 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100',
        'udt' => 'urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100',
    ]);
    expect($xml->evaluate('string(//ram:BuyerReference)'))->toBe('991-12345-67')
        ->and($xml->evaluate('string(//ram:BillingSpecifiedPeriod/ram:StartDateTime/udt:DateTimeString)'))->toBe('20261214')
        ->and($xml->evaluate('string(//ram:BillingSpecifiedPeriod/ram:EndDateTime/udt:DateTimeString)'))->toBe('20261216');
    $peppol = $this->get("/api/invoices/{$id}/e-invoice?format=peppol")->assertOk();
    keepForValidation($peppol, 'peppol-leitweg.xml');
    expect($peppol->getContent())->toContain('<cbc:BuyerReference>991-12345-67</cbc:BuyerReference>')
        ->toContain('<cbc:EndpointID schemeID="0204">991-12345-67</cbc:EndpointID>')
        ->toContain('<cbc:StartDate>2026-12-14</cbc:StartDate>', '<cbc:EndDate>2026-12-16</cbc:EndDate>');
});

it('makes the PDF of an issued invoice a ZUGFeRD e-invoice, with the XML inside', function () {
    $office = member(Role::Office);
    $invoice = eInvoice($office);

    $pdf = $this->get("/api/invoices/{$invoice->id}/pdf?locale=de")
        ->assertOk()
        ->assertHeader('Content-Type', 'application/pdf')
        ->assertDownload('rechnung-2026-0001.pdf');
    keepForValidation($pdf, 'zugferd.pdf');
    $content = (string) $pdf->getContent();
    expect($content)->toStartWith('%PDF-')->toContain('/F (factur-x.xml)', '/AFRelationship /Data');
    // Only the letters used are embedded, not the whole font (that was 880 KB).
    expect(strlen($content))->toBeLessThan(150_000);
    // The XML inside is the invoice in the EN 16931 profile.
    $xml = new DOMDocument;
    $xml->loadXML(ZugferdDocumentPdfReader::getXmlFromContent($content));
    $xpath = new DOMXPath($xml);
    $xpath->registerNamespace('ram', 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100');
    $xpath->registerNamespace('rsm', 'urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100');
    expect($xpath->evaluate('string(//rsm:ExchangedDocumentContext/ram:GuidelineSpecifiedDocumentContextParameter/ram:ID)'))->toBe('urn:cen.eu:en16931:2017')
        ->and($xpath->evaluate('string(//rsm:ExchangedDocument/ram:ID)'))->toBe('2026-0001')
        ->and($xpath->evaluate('string(//ram:DuePayableAmount)'))->toBe('579.11');

    // A draft isn't an invoice yet, so its PDF has no XML.
    $job = invoiceJob($office);
    $draft = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    expect($this->get("/api/invoices/{$draft}/pdf")->assertOk()->getContent())->not->toContain('factur-x.xml');
});

it('makes credit notes as e-invoices that refer to the invoice they cancel', function () {
    $office = member(Role::Office);
    $invoice = eInvoice($office);
    $credit = $this->postJson("/api/invoices/{$invoice->id}/cancel")->assertCreated()->json('data.id');

    $response = $this->get("/api/invoices/{$credit}/e-invoice?format=xrechnung")->assertOk();
    keepForValidation($response, 'xrechnung-credit-note.xml');
    $xml = eInvoiceXml($response, [
        'rsm' => 'urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100',
        'ram' => 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100',
    ]);
    expect($xml->evaluate('string(//rsm:ExchangedDocument/ram:TypeCode)'))->toBe('381')
        ->and($xml->evaluate('string(//ram:InvoiceReferencedDocument/ram:IssuerAssignedID)'))->toBe('2026-0001')
        ->and($xml->evaluate('string(//ram:DuePayableAmount)'))->toBe('579.11');

    $response = $this->get("/api/invoices/{$credit}/e-invoice?format=peppol")->assertOk();
    keepForValidation($response, 'peppol-credit-note.xml');
    $xml = eInvoiceXml($response, [
        'ubl' => 'urn:oasis:names:specification:ubl:schema:xsd:CreditNote-2',
        'cac' => 'urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2',
        'cbc' => 'urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2',
    ]);
    expect($xml->evaluate('string(/ubl:CreditNote/cbc:CreditNoteTypeCode)'))->toBe('381')
        ->and($xml->evaluate('string(/ubl:CreditNote/cac:BillingReference/cac:InvoiceDocumentReference/cbc:ID)'))->toBe('2026-0001')
        ->and($xml->evaluate('count(/ubl:CreditNote/cac:CreditNoteLine)'))->toBe(6.0)
        ->and($xml->evaluate('string(/ubl:CreditNote/cac:LegalMonetaryTotal/cbc:PayableAmount)'))->toBe('579.11');

    $pdf = $this->get("/api/invoices/{$credit}/pdf?locale=de")->assertOk();
    keepForValidation($pdf, 'zugferd-credit-note.pdf');
    expect(ZugferdDocumentPdfReader::getXmlFromContent((string) $pdf->getContent()))->toContain('<ram:TypeCode>381</ram:TypeCode>');
});

it('marks reverse charge and small business e-invoices with their VAT category and reason', function (string $treatment, string $category, string $reason) {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $office->company->update(['peppol_id' => '9930:DE999999999']);
    $job->customer->update(['vat_id' => 'DE123456789', 'peppol_id' => '9930:DE123456789']);
    $id = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    $this->putJson("/api/invoices/{$id}", ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14', 'vat_treatment' => $treatment, 'lines' => invoiceLines()])->assertOk();
    $this->postJson("/api/invoices/{$id}/issue")->assertOk();
    $name = str_replace('_', '-', $treatment);

    $response = $this->get("/api/invoices/{$id}/e-invoice?format=xrechnung")->assertOk();
    keepForValidation($response, "xrechnung-{$name}.xml");
    $xml = eInvoiceXml($response, ['ram' => 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100']);
    expect($xml->evaluate('string(//ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:CategoryCode)'))->toBe($category)
        ->and($xml->evaluate('string(//ram:ApplicableHeaderTradeSettlement/ram:ApplicableTradeTax/ram:ExemptionReason)'))->toBe($reason)
        ->and($xml->evaluate('string(//ram:TaxTotalAmount)'))->toBe('0.00');

    $response = $this->get("/api/invoices/{$id}/e-invoice?format=peppol")->assertOk();
    keepForValidation($response, "peppol-{$name}.xml");
    expect($response->getContent())->toContain("<cbc:TaxExemptionReason>{$reason}</cbc:TaxExemptionReason>")
        ->toContain("<cbc:ID>{$category}</cbc:ID>");

    keepForValidation($this->get("/api/invoices/{$id}/pdf?locale=de")->assertOk(), "zugferd-{$name}.pdf");
})->with([
    'reverse charge' => ['reverse_charge', 'AE', 'Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG)'],
    'small business' => ['small_business', 'E', 'Kleinunternehmer: keine Umsatzsteuer gemäß § 19 UStG'],
]);

it('makes down payment e-invoices, and final ones that deduct them', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $office->company->update(['peppol_id' => '9930:DE999999999']);
    $job->customer->update(['vat_id' => 'DE123456789', 'peppol_id' => '9930:DE123456789']);
    $fields = ['title' => 'Kitchen', 'currency' => 'EUR', 'service_from' => '2026-12-14'];
    $partial = $this->postJson("/api/jobs/{$job->id}/invoice", ['partial' => true])->json('data.id');
    $this->putJson("/api/invoices/{$partial}", [...$fields, 'lines' => [
        ['description' => 'Down payment', 'quantity' => 1, 'unit' => 'piece', 'unit_price' => 500, 'vat_rate' => 19],
    ]])->assertOk();
    $this->postJson("/api/invoices/{$partial}/issue")->assertOk();
    $final = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    $this->putJson("/api/invoices/{$final}", [...$fields, 'lines' => [
        ['description' => 'Labour', 'quantity' => 20, 'unit' => 'hour', 'unit_price' => 68, 'vat_rate' => 19],
    ]])->assertOk();
    $this->postJson("/api/invoices/{$final}/issue")->assertOk();
    $cii = ['rsm' => 'urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100', 'ram' => 'urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100'];

    $response = $this->get("/api/invoices/{$partial}/e-invoice?format=xrechnung")->assertOk();
    keepForValidation($response, 'xrechnung-down-payment.xml');
    expect(eInvoiceXml($response, $cii)->evaluate('string(//rsm:ExchangedDocument/ram:TypeCode)'))->toBe('326');
    keepForValidation($this->get("/api/invoices/{$partial}/e-invoice?format=peppol")->assertOk(), 'peppol-down-payment.xml');

    $response = $this->get("/api/invoices/{$final}/e-invoice?format=xrechnung")->assertOk();
    keepForValidation($response, 'xrechnung-final.xml');
    $xml = eInvoiceXml($response, $cii);
    expect($xml->evaluate('string(//rsm:ExchangedDocument/ram:TypeCode)'))->toBe('380')
        ->and($xml->evaluate('string(//ram:TotalPrepaidAmount)'))->toBe('595.00')
        ->and($xml->evaluate('string(//ram:DuePayableAmount)'))->toBe('1023.40')
        ->and($xml->evaluate('string(//ram:InvoiceReferencedDocument/ram:IssuerAssignedID)'))->toBe('2026-0001');

    $response = $this->get("/api/invoices/{$final}/e-invoice?format=peppol")->assertOk();
    keepForValidation($response, 'peppol-final.xml');
    expect($response->getContent())->toContain('<cbc:PrepaidAmount currencyID="EUR">595.00</cbc:PrepaidAmount>')
        ->toContain('<cbc:PayableAmount currencyID="EUR">1023.40</cbc:PayableAmount>');

    keepForValidation($this->get("/api/invoices/{$final}/pdf")->assertOk(), 'zugferd-final.pdf');
});

it('makes e-invoices of issued invoices only, and says what they lacked when issued', function () {
    $office = member(Role::Office);
    $job = invoiceJob($office);
    $id = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');

    $this->getJson("/api/invoices/{$id}/e-invoice?format=xrechnung")->assertConflict();
    $this->getJson("/api/invoices/{$id}/e-invoice?format=pdf")->assertUnprocessable()->assertJsonValidationErrors(['format']);

    // Without Peppol IDs there is XRechnung, but no Peppol.
    $this->postJson("/api/invoices/{$id}/issue")->assertOk();
    $this->get("/api/invoices/{$id}/e-invoice?format=xrechnung")->assertOk();
    $this->getJson("/api/invoices/{$id}/e-invoice?format=peppol")
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['peppol_id'])
        ->assertJsonMissingValidationErrors(['company', 'customer']);

    $job = invoiceJob($office);
    $id = $this->postJson("/api/jobs/{$job->id}/invoice")->json('data.id');
    $job->customer->update(['email' => null]);
    $this->postJson("/api/invoices/{$id}/issue")->assertOk();
    $this->getJson("/api/invoices/{$id}/e-invoice?format=peppol")
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['customer']);

    // Issued before issuing asked for the company's email, phone and IBAN.
    $old = eInvoice($office);
    $old->forceFill(['seller' => [...$old->seller, 'email' => null, 'phone' => null, 'iban' => null]])->save();
    $this->getJson("/api/invoices/{$old->id}/e-invoice?format=xrechnung")
        ->assertUnprocessable()
        ->assertJsonValidationErrors(['company'])
        ->assertJsonMissingValidationErrors(['customer']);
});

it('keeps e-invoices from workers and other companies', function () {
    $invoice = eInvoice(member(Role::Office));

    member(Role::Worker, $invoice->company);
    $this->getJson("/api/invoices/{$invoice->id}/e-invoice?format=xrechnung")->assertForbidden();
    member(Role::Office);
    $this->getJson("/api/invoices/{$invoice->id}/e-invoice?format=xrechnung")->assertNotFound();
});
