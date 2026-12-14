<?php

return [
    'title' => 'Rechnung',
    'draft' => 'Rechnungsentwurf',
    'draft_notice' => 'Entwurf – noch keine gültige Rechnung',
    'labour' => 'Arbeitszeit: :job',
    'number' => 'Rechnungsnummer',
    'issued_on' => 'Rechnungsdatum',
    'due_on' => 'Fällig am',
    'service_date' => 'Leistungsdatum',
    'service_period' => 'Leistungszeitraum',
    'paid_on' => 'Bezahlt am',
    'job' => 'Auftrag',
    'gross_total' => 'Rechnungsbetrag',
    'pay_by' => 'Bitte überweisen Sie :amount bis zum :date unter Angabe von :number auf das unten genannte Konto.',
    // A credit note cancels an issued invoice; its amounts are shown negative.
    'credit_note' => 'Stornorechnung',
    'cancels' => 'Storniert die Rechnung :number vom :date.',
    'credit_total' => 'Stornobetrag',
    // Why an invoice has no VAT, which it has to say.
    'reverse_charge' => 'Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG). USt-IdNr. des Leistungsempfängers: :vat_id',
    'small_business' => 'Gemäß § 19 UStG wird keine Umsatzsteuer berechnet.',
    // Down payment invoices, and the final invoice that deducts them.
    'down_payment_line' => 'Abschlag: :job',
    'down_payment' => 'Abschlagsrechnung',
    'less_down_payment' => 'Abzüglich Abschlagsrechnung :number vom :date (netto :net, USt. :vat)',
    'still_to_pay' => 'Noch zu zahlen',
];
