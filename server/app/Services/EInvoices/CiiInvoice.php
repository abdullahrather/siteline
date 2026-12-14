<?php

namespace App\Services\EInvoices;

use horstoeko\zugferd\ZugferdDocumentBuilder;
use horstoeko\zugferd\ZugferdDocumentPdfBuilder;
use horstoeko\zugferd\ZugferdProfiles;
use horstoeko\zugferd\ZugferdSettings;

/** An invoice in the UN/CEFACT CII syntax: as XRechnung, or as ZUGFeRD inside the PDF. */
final class CiiInvoice
{
    /** XRechnung 3.0: the German e-invoice. */
    public static function xrechnung(EInvoiceData $invoice): string
    {
        return self::build($invoice, ZugferdProfiles::PROFILE_XRECHNUNG_3)->getContent();
    }

    /**
     * ZUGFeRD (Factur-X) EN 16931: [$pdf] as PDF/A-3 with the invoice's XML inside, so people
     * read the PDF and software reads the XML.
     */
    public static function zugferdPdf(EInvoiceData $invoice, string $pdf): string
    {
        return ZugferdDocumentPdfBuilder::fromPdfString(self::build($invoice, ZugferdProfiles::PROFILE_EN16931), $pdf)
            ->generateDocument()
            ->downloadString();
    }

    private static function build(EInvoiceData $invoice, int $profile): ZugferdDocumentBuilder
    {
        ZugferdSettings::setQuantityDecimals(3);
        $seller = $invoice->seller;
        $buyer = $invoice->buyer;

        $document = ZugferdDocumentBuilder::createNew($profile)
            ->setDocumentInformation($invoice->number, $invoice->typeCode, $invoice->issuedOn, $invoice->currency)
            ->setDocumentBuyerReference($invoice->buyerReference)
            ->setDocumentSeller((string) $seller['name'])
            ->setDocumentSellerAddress($seller['street'], null, null, $seller['postal_code'], $seller['city'], $seller['country'])
            ->setDocumentSellerContact($seller['name'], null, $seller['phone'], null, $seller['email'])
            ->setDocumentSellerCommunication('EM', $seller['email'])
            ->setDocumentBuyer((string) $buyer['name'])
            ->setDocumentBuyerAddress($buyer['street'], null, null, $buyer['postal_code'], $buyer['city'], $buyer['country'])
            ->setDocumentBuyerCommunication('EM', $buyer['email'])
            ->addDocumentPaymentMeanToCreditTransfer((string) $seller['iban'], $seller['name'], null, $seller['bic'], $invoice->number)
            ->addDocumentPaymentTerm(null, $invoice->dueOn);
        // When the work was done: a day (BT-72) or a period (BG-14).
        if ($invoice->serviceUntil !== null) {
            $document->setDocumentBillingPeriod($invoice->serviceFrom, $invoice->serviceUntil, null);
        } elseif ($invoice->serviceFrom !== null) {
            $document->setDocumentSupplyChainEvent($invoice->serviceFrom);
        }
        foreach ($invoice->references as $reference) {
            $document->addDocumentInvoiceReferencedDocument($reference['number'], null, $reference['issued_on']);
        }
        if ($seller['vat_id'] !== null) {
            $document->addDocumentSellerVATRegistrationNumber($seller['vat_id']);
        }
        if ($seller['tax_number'] !== null) {
            $document->addDocumentSellerTaxNumber($seller['tax_number']);
        }
        if (($buyer['vat_id'] ?? null) !== null) {
            $document->addDocumentBuyerVATRegistrationNumber($buyer['vat_id']);
        }

        foreach ($invoice->lines as $index => $line) {
            $document->addNewPosition((string) ($index + 1))
                ->setDocumentPositionProductDetails($line['description'])
                ->setDocumentPositionNetPrice((float) $line['price'])
                ->setDocumentPositionQuantity((float) $line['quantity'], $line['unit'])
                ->addDocumentPositionTax($line['category'], 'VAT', (float) $line['rate'])
                ->setDocumentPositionLineSummation((float) $line['net']);
        }
        foreach ($invoice->rates as $rate) {
            $document->addDocumentTax($rate['category'], 'VAT', (float) $rate['net'], (float) $rate['vat'], (float) $rate['rate'], $rate['reason'], $rate['reason_code']);
        }
        $document->setDocumentSummation(
            grandTotalAmount: (float) $invoice->gross,
            duePayableAmount: (float) $invoice->due,
            lineTotalAmount: (float) $invoice->net,
            taxBasisTotalAmount: (float) $invoice->net,
            taxTotalAmount: (float) $invoice->vat,
            totalPrepaidAmount: bccomp($invoice->prepaid, '0', 2) === 0 ? null : (float) $invoice->prepaid,
        );

        return $document;
    }
}
