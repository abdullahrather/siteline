# What it does

Everything Siteline does, for the office and for the people on site. The people, companies and addresses in the pictures are made up.

## In the office

### Job planning

A week of jobs, day by day. The office creates and edits jobs: customer, site, time, status and who does the work.

![The office's week of jobs, with one job open beside the list](screenshots/1-office.webp)

### Map of the day

The day's jobs as numbered pins on an OpenStreetMap map, in the order they start, with the list below. Sites are found on the map from their address.

![The day's jobs on a map, numbered in the order they start](screenshots/4-map.webp)

### Customers and sites

Search customers, page through them, and keep each customer's billing address and sites (a house, a shop, a building site).

### Quotes

The office writes a quote for a customer's site: lines with quantities, units, prices and VAT rates, and an optional date it's valid until.

A draft can be changed or deleted; marking it sent gives it the next quote number of the year and today's date, and fixes it.

When the customer accepts, the quote becomes a planned job at that site, ready to schedule; until it gets a date, the office sees it above every week of jobs. A declined quote stays on record and can be reopened if the customer changes their mind.

A sent quote past its valid-until date shows as expired, and accepting it asks first. The PDF comes in the app's language.

![A sent quote waiting for the customer's answer](screenshots/6-quote.webp)

### Invoices

The office starts an invoice from a job. A job that came from a quote starts with the quote's lines and currency; any other job starts with a line for the time worked at the company's hourly rate and a line for each material.

A draft can be changed freely (lines, prices, VAT rates, discounts, currency). Issuing it gives it the next number of the year (2026-0001, 2026-0002 and so on, without gaps), today's date and a due date from the payment term, and keeps the company's and customer's details as they were. After that it can't be changed or deleted, only marked paid or unpaid; unpaid ones past their due date show as overdue.

A mistake on an issued or paid invoice is put right by cancelling it: that makes a credit note (Stornorechnung) with the next number, today's date and the same lines, which names the invoice it cancels and shows its amounts negative. The job can then get a new invoice.

For long jobs, the office can send down payment invoices (Abschlagsrechnungen) first, as many as needed; the job's final invoice (Schlussrechnung) then lists each one it deducts with its net and VAT, and asks only for what's still to pay. A down payment that a final invoice deducts can't be cancelled.

An invoice can also be reverse charge (§ 13b UStG, common for building work for other building firms: the customer owes the VAT, so the invoice has none, names both VAT IDs and says why), and a company can be a small business (§ 19 UStG), whose invoices start without VAT and say so.

Each invoice carries the service date (Leistungsdatum), the day or period of the work: it starts from the job's time entries, or else its planned dates, and can be changed on the draft.

Totals are worked out per VAT rate, to the cent, and the PDF comes in the app's language. Issuing needs the service date, and the company's address, VAT ID or tax number, email, phone and IBAN, so every issued invoice can also be an e-invoice.

![An issued, paid invoice with its lines and VAT](screenshots/5-invoice.webp)

### E-invoices

An issued invoice downloads as XRechnung 3.0 (UN/CEFACT CII), the German standard, or as Peppol BIS Billing 3.0 (UBL), used across Europe. The PDF of an issued invoice is itself a ZUGFeRD e-invoice: a PDF/A-3 with the EN 16931 XML inside, which people read as a normal PDF and accounting software reads as data.

Customers can carry a VAT ID, a buyer reference such as a Leitweg-ID for public bodies, and a Peppol ID; Peppol needs the Peppol IDs of the company and the customer.

Reverse charge and small business invoices use the VAT categories AE and E with their exemption reason. Down payment invoices go out as type 326, and final invoices carry the prepaid amount and refer to the down payments they deduct. Credit notes go out as type 381 with a reference to the cancelled invoice, and as UBL CreditNote for Peppol. Discounts become negative quantities and 0 % lines are zero-rated, as EN 16931 expects.

CI checks every format: XRechnung and Peppol with KoSIT's validator, the reference tool for German e-invoices, and the ZUGFeRD PDF with Mustang, which checks the PDF/A-3 with veraPDF and the XML against EN 16931.

### Company details

The owner keeps the company's address, VAT ID, tax number, bank account, hourly rate, VAT rate and payment term, for quotes and invoices. The office can see them; workers can't.

## On site

### Checklists

The office lists what to do on a job; workers tick it off on site.

### Time tracking

Workers start and stop a timer on a job. Everyone's time and the total show on the job.

### Materials

Workers record what they used on a job (cable, sockets and so on), with the quantity and unit. Prices come later, on the invoice.

### Photos

Workers take photos on a job, or pick them from the device. They're kept on the device until uploaded.

### Work done

The team writes what they did on each job, offline too, and the office can correct it. It goes into the job report under its own heading. When the same text changes on two devices, the later change wins.

### Dictation

A worker says what they did, what they used or installed and what's still open; the server writes down the words with Whisper and sorts them with a local language model into work notes and material lines. The worker checks both, unticks what's wrong, and adds the rest to the job. Everything runs on your own machine. Off until you set it up; see [Dictation](dictation.md).

![Dictation: listening, then the notes and materials to check](screenshots/3-dictation.webp)

### Customer's signature

The customer writes their name and signs on the screen when the work is done.

![A finished job on a worker's phone: work done, checklist, time, materials and the customer's signature](screenshots/2-on-site.webp)

### Job report

A PDF of the job for the customer: the details, the checklist, the time, the materials, the photos and the signature, in the app's language. Share it from a phone, download it on the web, or save it on a desktop.

### Works offline

Workers' jobs from a week ago to a month ahead are kept on the device, so they open without a connection, also after restarting the app. Starting and finishing a job, ticking off the checklist, recording time and materials, taking photos and getting the signature work offline too; each change waits in an outbox and is sent when the connection is back. See [Offline and sync](offline.md).

## Staying in touch

### Live updates

The office's screens show changes as they happen, without reloading, and a worker's device fetches a job as soon as it's assigned or changed. Runs on Laravel Reverb, a WebSocket server that comes with the server.

### Notifications

A bell with the number of unread notifications. Workers hear when they're put on or taken off a job and when a job of theirs is cancelled; the office hears when a job is finished. Tap one to open the job.

### Push notifications

On Android and the web, through Firebase Cloud Messaging, so they arrive when the app is closed. Each device gets them in its own language. Off until you add your own Firebase project; see [Push notifications](push-notifications.md).

## Everywhere

### Sign-in on every device

Each device gets its own token, kept in the platform's secure storage (Keychain, Keystore, and so on). Signing out on one device leaves the others signed in.

### Roles

Owners and the office plan the work; workers see only the jobs they're assigned to. Each company sees only its own data.

### Fits the screen

A side rail on desktop, web and tablets; a bottom bar on phones. On large screens, jobs, customers, quotes and invoices open beside their list.

### Keyboard

Ctrl+S (⌘S on a Mac) saves any form, as the Save button does.

### Accessible

Every screen meets Flutter's accessibility guidelines in light and dark: tap targets of at least 48 px, a label on everything tappable for screen readers, and readable text contrast. Screens also fit in German and with text enlarged to 200 %. Tests check all of this on each screen, scrolled from top to bottom.

### English and German

Following the device's language.

### Light and dark themes

Following the device's setting.

## Behind it

### Backups and monitoring

A nightly encrypted backup of the database, photos and signatures, kept for two weeks, with a one-line restore. A health check every five minutes, a `/up` endpoint for uptime monitors, and an email when something is wrong. See [Backups and monitoring](operations.md).

### Typed API client

The server describes its API in OpenAPI (docs at http://localhost:8100/docs/api in development), and the app's Dart client is generated from it.
