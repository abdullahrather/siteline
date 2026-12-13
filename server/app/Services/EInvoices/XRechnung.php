<?php

namespace App\Services\EInvoices;

use horstoeko\zugferd\ZugferdDocumentBuilder;
use horstoeko\zugferd\ZugferdProfiles;
use horstoeko\zugferd\ZugferdSettings;

/** XRechnung 3.0 in the UN/CEFACT CII syntax: the German e-invoice. */
final class XRechnung
{
    public static function render(EInvoiceData $invoice): string
    {
        ZugferdSettings::setQuantityDecimals(3);
        $seller = $invoice->seller;
        $buyer = $invoice->buyer;

        $document = ZugferdDocumentBuilder::createNew(ZugferdProfiles::PROFILE_XRECHNUNG_3)
            ->setDocumentInformation($invoice->number, '380', $invoice->issuedOn, $invoice->currency)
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
            $document->addDocumentTax($rate['category'], 'VAT', (float) $rate['net'], (float) $rate['vat'], (float) $rate['rate']);
        }
        $document->setDocumentSummation(
            grandTotalAmount: (float) $invoice->gross,
            duePayableAmount: (float) $invoice->gross,
            lineTotalAmount: (float) $invoice->net,
            taxBasisTotalAmount: (float) $invoice->net,
            taxTotalAmount: (float) $invoice->vat,
        );

        return $document->getContent();
    }
}
