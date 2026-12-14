<?php

return [
    'title' => 'Invoice',
    'draft' => 'Draft invoice',
    'draft_notice' => 'Draft – not a valid invoice yet',
    'labour' => 'Labour: :job',
    'number' => 'Invoice number',
    'issued_on' => 'Invoice date',
    'due_on' => 'Due date',
    'service_date' => 'Service date',
    'service_period' => 'Service period',
    'paid_on' => 'Paid on',
    'job' => 'Job',
    'gross_total' => 'Total due',
    'pay_by' => 'Please pay :amount by :date to the account below, quoting :number.',
    // A credit note cancels an issued invoice; its amounts are shown negative.
    'credit_note' => 'Credit note',
    'cancels' => 'Cancels invoice :number of :date.',
    'credit_total' => 'Total credited',
    // Why an invoice has no VAT, which it has to say.
    'reverse_charge' => 'Reverse charge: the recipient owes the VAT (section 13b UStG). Recipient\'s VAT ID: :vat_id',
    'small_business' => 'No VAT is charged: small business under section 19 UStG.',
    // Down payment invoices, and the final invoice that deducts them.
    'down_payment_line' => 'Down payment: :job',
    'down_payment' => 'Down payment invoice',
    'less_down_payment' => 'Less down payment invoice :number of :date (net :net, VAT :vat)',
    'still_to_pay' => 'Still to pay',
];
