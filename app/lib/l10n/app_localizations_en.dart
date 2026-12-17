// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Siteline';

  @override
  String get tagline => 'Plan jobs, work on site, send the invoice.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get invalidCredentials => 'That email and password don\'t match an account.';

  @override
  String get tooManyAttempts => 'Too many attempts. Wait a minute, then try again.';

  @override
  String get offline => 'Can\'t reach the server. Check your connection and try again.';

  @override
  String get serverError => 'Something went wrong on the server. Try again in a moment.';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get jobs => 'Jobs';

  @override
  String get myJobs => 'My jobs';

  @override
  String get customers => 'Customers';

  @override
  String get team => 'Team';

  @override
  String get account => 'Account';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Try again';

  @override
  String get loadMore => 'Load more';

  @override
  String get required => 'Required.';

  @override
  String get notFound => 'This no longer exists, or it isn\'t yours to see.';

  @override
  String get forbidden => 'You don\'t have access to this.';

  @override
  String get checkFields => 'Some fields need another look.';

  @override
  String get thisWeek => 'This week';

  @override
  String get call => 'Call';

  @override
  String get sendEmail => 'Send an email';

  @override
  String get cantOpenLink => 'No app on this device can open that.';

  @override
  String get today => 'Today';

  @override
  String jobCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs',
      one: '1 job',
    );
    return '$_temp0';
  }

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get noJobsThisWeek => 'No jobs this week.';

  @override
  String get notScheduledYet => 'Not scheduled yet';

  @override
  String get newJob => 'New job';

  @override
  String get editJob => 'Edit job';

  @override
  String get deleteJob => 'Delete job';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get status => 'Status';

  @override
  String get customer => 'Customer';

  @override
  String get site => 'Site';

  @override
  String get starts => 'Starts';

  @override
  String get ends => 'Ends';

  @override
  String get assignees => 'Assigned to';

  @override
  String get nobodyAssigned => 'Nobody assigned yet';

  @override
  String get chooseCustomer => 'Choose a customer';

  @override
  String get noSitesForCustomer =>
      'This customer has no sites yet. Add one on the customer\'s page first.';

  @override
  String get titleRequired => 'Enter a title.';

  @override
  String get customerRequired => 'Choose a customer.';

  @override
  String get siteRequired => 'Choose a site.';

  @override
  String get endsBeforeStart => 'The end can\'t be before the start.';

  @override
  String get notScheduled => 'Not scheduled';

  @override
  String get statusPlanned => 'Planned';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleOffice => 'Office';

  @override
  String get roleWorker => 'Worker';

  @override
  String get newCustomer => 'New customer';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get deleteCustomer => 'Delete customer';

  @override
  String get searchCustomers => 'Search by name, email or phone';

  @override
  String get noCustomers => 'No customers yet.';

  @override
  String get noCustomersFound => 'No customers match.';

  @override
  String get customerHasJobs => 'This customer has jobs, so it can\'t be deleted.';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get notes => 'Notes';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get sites => 'Sites';

  @override
  String get noSites => 'No sites yet.';

  @override
  String get addSite => 'Add site';

  @override
  String get editSite => 'Edit site';

  @override
  String get deleteSite => 'Delete site';

  @override
  String get siteHasJobs => 'This site has jobs, so it can\'t be deleted.';

  @override
  String get siteName => 'Name (optional), such as \"Shop\"';

  @override
  String get street => 'Street';

  @override
  String get postalCode => 'Postal code';

  @override
  String get city => 'City';

  @override
  String get country => 'Country code';

  @override
  String get countryInvalid => 'Use a two-letter code such as DE.';

  @override
  String sitesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sites',
      one: '1 site',
      zero: 'No sites',
    );
    return '$_temp0';
  }

  @override
  String deleteConfirm(String name) {
    return 'Delete \"$name\"? This can\'t be undone.';
  }

  @override
  String weekOf(String start, String end) {
    return '$start – $end';
  }

  @override
  String get offlineBanner =>
      'You\'re offline. These are the jobs saved on this device; your changes are sent when you\'re back online.';

  @override
  String get syncFailed => 'Couldn\'t sync with the server. Trying again shortly.';

  @override
  String get changeRejected =>
      'A change couldn\'t be saved because the job was removed or reassigned.';

  @override
  String get startJob => 'Start job';

  @override
  String get finishJob => 'Mark as done';

  @override
  String get waitingToSend => 'Waiting to send';

  @override
  String get notSentTitle => 'Changes not sent yet';

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '1 change waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String notSentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes haven\'t reached the server yet. If you sign out now, they\'re lost.',
      one: '1 change hasn\'t reached the server yet. If you sign out now, it\'s lost.',
    );
    return '$_temp0';
  }

  @override
  String get checklist => 'Checklist';

  @override
  String checklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get checklistItem => 'Item';

  @override
  String get addChecklistItem => 'Add item';

  @override
  String get removeChecklistItem => 'Remove item';

  @override
  String get timeWorked => 'Time worked';

  @override
  String get noTimeYet => 'No time recorded yet.';

  @override
  String get startTimer => 'Start timer';

  @override
  String get stopTimer => 'Stop timer';

  @override
  String get timerRunning => 'running';

  @override
  String hoursMinutes(int hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get deleteTimeEntry => 'Delete time entry';

  @override
  String get photos => 'Photos';

  @override
  String get noPhotosYet => 'No photos yet.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get choosePhoto => 'Choose photo';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get notAvailableOffline => 'Not available offline';

  @override
  String get signature => 'Customer\'s signature';

  @override
  String get notSignedYet => 'Not signed yet.';

  @override
  String get getSignature => 'Get signature';

  @override
  String get signAgain => 'Sign again';

  @override
  String signedBy(String name, String when) {
    return 'Signed by $name, $when';
  }

  @override
  String get signerName => 'Name of the person signing';

  @override
  String get signHere => 'Sign here';

  @override
  String get clearSignature => 'Clear';

  @override
  String get signatureRequired => 'Please sign first.';

  @override
  String get map => 'Map';

  @override
  String get mapOfTheDay => 'Map of the day';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get noJobsThisDay => 'No jobs on this day.';

  @override
  String get notOnTheMap => 'Not on the map';

  @override
  String get jobReport => 'Job report';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'Nothing new.';

  @override
  String noticeAssigned(String job) {
    return 'Assigned to you: $job';
  }

  @override
  String noticeUnassigned(String job) {
    return 'No longer assigned to you: $job';
  }

  @override
  String noticeCancelled(String job) {
    return 'Cancelled: $job';
  }

  @override
  String noticeFinished(String job) {
    return 'Finished: $job';
  }

  @override
  String noticeStarts(String when) {
    return 'Starts $when';
  }

  @override
  String get pushOff => 'Get notifications on this device, even when Siteline is closed.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get pushBlocked =>
      'Notifications are blocked for Siteline on this device. Allow them in the device\'s settings to get them when Siteline is closed.';

  @override
  String get materials => 'Materials used';

  @override
  String get noMaterialsYet => 'No materials recorded yet.';

  @override
  String get addMaterial => 'Add material';

  @override
  String get editMaterial => 'Edit material';

  @override
  String get deleteMaterial => 'Delete material';

  @override
  String get materialDescription => 'Material';

  @override
  String get materialDescriptionRequired => 'Say what was used.';

  @override
  String get quantity => 'Quantity';

  @override
  String get quantityInvalid => 'Enter a number above 0, with up to three decimals.';

  @override
  String get unit => 'Unit';

  @override
  String get unitPiece => 'pcs';

  @override
  String get unitMetre => 'm';

  @override
  String get unitSquareMetre => 'm²';

  @override
  String get unitCubicMetre => 'm³';

  @override
  String get unitKilogram => 'kg';

  @override
  String get unitLitre => 'l';

  @override
  String get billingAddress => 'Billing address';

  @override
  String get billingAddressIncomplete => 'Fill in the whole address, or leave it empty.';

  @override
  String get companyDetails => 'Company details';

  @override
  String get companyDetailsHint => 'Shown on quotes and invoices.';

  @override
  String get address => 'Address';

  @override
  String get taxAndBank => 'Tax and bank';

  @override
  String get invoiceDefaults => 'Invoices';

  @override
  String get currency => 'Currency code';

  @override
  String get currencyInvalid => 'Use a three-letter code such as EUR.';

  @override
  String get vatId => 'VAT ID';

  @override
  String get taxNumber => 'Tax number';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get hourlyRate => 'Hourly rate, net';

  @override
  String get vatRate => 'VAT rate in %';

  @override
  String get paymentDays => 'Payment term in days';

  @override
  String get numberInvalid => 'Enter a number.';

  @override
  String get saved => 'Saved.';

  @override
  String get invoices => 'Invoices';

  @override
  String get invoice => 'Invoice';

  @override
  String get noInvoices => 'No invoices here. Start one from a job.';

  @override
  String get filterAll => 'All';

  @override
  String get filterDrafts => 'Drafts';

  @override
  String get filterUnpaid => 'Unpaid';

  @override
  String get filterPaid => 'Paid';

  @override
  String get invoiceDraft => 'Draft';

  @override
  String get invoiceUnpaid => 'Unpaid';

  @override
  String get invoicePaid => 'Paid';

  @override
  String get invoiceOverdue => 'Overdue';

  @override
  String issuedOn(String date) {
    return 'Issued $date';
  }

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String paidOn(String date) {
    return 'Paid $date';
  }

  @override
  String get billTo => 'Bill to';

  @override
  String get editInvoice => 'Edit invoice';

  @override
  String get deleteInvoice => 'Delete draft';

  @override
  String get issueInvoice => 'Issue invoice';

  @override
  String get issueConfirmTitle => 'Issue this invoice?';

  @override
  String get issueConfirmBody =>
      'It gets the next number and today\'s date. After that, it can\'t be changed or deleted.';

  @override
  String get cancelInvoice => 'Cancel invoice';

  @override
  String cancelInvoiceTitle(String number) {
    return 'Cancel invoice $number?';
  }

  @override
  String get cancelInvoiceBody =>
      'This makes a credit note with the next number that cancels the whole invoice. It can\'t be undone. The job can then get a new invoice.';

  @override
  String get keepInvoice => 'Keep it';

  @override
  String get creditNote => 'Credit note';

  @override
  String get invoiceCancelled => 'Cancelled';

  @override
  String cancelsInvoice(String number) {
    return 'Cancels invoice $number';
  }

  @override
  String cancelledBy(String number) {
    return 'Cancelled by credit note $number';
  }

  @override
  String get finalInvoice => 'Final invoice';

  @override
  String get downPaymentInvoice => 'Down payment invoice';

  @override
  String lessDownPayment(String number) {
    return 'Less down payment $number';
  }

  @override
  String get stillToPay => 'Still to pay';

  @override
  String get issue => 'Issue';

  @override
  String get issueNeedsCompany =>
      'Add the company\'s address, VAT ID or tax number, email, phone and IBAN first, in the company details.';

  @override
  String get issueNeedsCustomer => 'Add the customer\'s billing address first.';

  @override
  String get issueNeedsLines => 'Add at least one line first.';

  @override
  String get markPaid => 'Mark as paid';

  @override
  String get markUnpaid => 'Mark as unpaid';

  @override
  String get invoiceLines => 'Lines';

  @override
  String get addLine => 'Add line';

  @override
  String get removeLine => 'Remove line';

  @override
  String get unitPrice => 'Unit price, net';

  @override
  String get vatPercent => 'VAT %';

  @override
  String get vatTreatment => 'VAT';

  @override
  String get vatStandard => 'Standard rates';

  @override
  String get vatReverseCharge => 'Reverse charge (§ 13b UStG)';

  @override
  String get vatSmallBusiness => 'Small business (§ 19 UStG)';

  @override
  String get reverseChargeNote => 'Reverse charge: the customer owes the VAT (§ 13b UStG).';

  @override
  String get smallBusinessNote => 'No VAT: small business (§ 19 UStG).';

  @override
  String get issueNeedsVatIds =>
      'Reverse charge needs the VAT ID of the company and of the customer.';

  @override
  String get smallBusinessHint => 'New invoices charge no VAT.';

  @override
  String get vat => 'VAT';

  @override
  String get unitHour => 'h';

  @override
  String get netTotal => 'Total net';

  @override
  String vatAt(String rate) {
    return 'VAT $rate %';
  }

  @override
  String get grossTotal => 'Total due';

  @override
  String get priceInvalid => 'Enter an amount with up to two decimals.';

  @override
  String get vatInvalid => 'Enter a rate from 0 to 100.';

  @override
  String get quotes => 'Quotes';

  @override
  String get quote => 'Quote';

  @override
  String get noQuotes => 'No quotes here. Start one with New quote.';

  @override
  String get newQuote => 'New quote';

  @override
  String get editQuote => 'Edit quote';

  @override
  String get deleteQuote => 'Delete draft';

  @override
  String get filterOpen => 'Sent';

  @override
  String get filterAccepted => 'Accepted';

  @override
  String get quoteDraft => 'Draft';

  @override
  String get quoteSent => 'Sent';

  @override
  String get quoteAccepted => 'Accepted';

  @override
  String get quoteDeclined => 'Declined';

  @override
  String validUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get quoteExpired => 'Expired';

  @override
  String expiredOn(String date) {
    return 'Expired $date';
  }

  @override
  String acceptExpiredQuote(String date) {
    return 'This quote expired on $date. Accept it anyway?';
  }

  @override
  String get acceptAnyway => 'Accept anyway';

  @override
  String get declineQuoteConfirmTitle => 'Mark this quote as declined?';

  @override
  String get declineQuoteConfirmBody => 'If the customer changes their mind, you can reopen it.';

  @override
  String get markDeclined => 'Mark declined';

  @override
  String get reopenQuote => 'Reopen';

  @override
  String sentOn(String date) {
    return 'Sent $date';
  }

  @override
  String get validUntilLabel => 'Valid until';

  @override
  String get noValidUntil => 'No end date';

  @override
  String get sendQuote => 'Mark as sent';

  @override
  String get sendQuoteConfirmTitle => 'Mark this quote as sent?';

  @override
  String get sendQuoteConfirmBody =>
      'It gets the next number and today\'s date. After that, it can\'t be changed or deleted.';

  @override
  String get acceptQuote => 'Accepted';

  @override
  String get declineQuote => 'Declined';

  @override
  String get quoteGrossTotal => 'Total';

  @override
  String get eInvoices => 'E-invoices';

  @override
  String get eInvoicesHint =>
      'Only needed for customers who receive e-invoices: businesses and public bodies.';

  @override
  String get buyerReference => 'Buyer reference or Leitweg-ID';

  @override
  String get peppolId => 'Peppol ID';

  @override
  String get peppolIdInvalid =>
      'Use a four-digit scheme, a colon and the ID, such as 9930:DE123456789.';

  @override
  String get eInvoice => 'E-invoice';

  @override
  String get xrechnung => 'XRechnung (Germany)';

  @override
  String get peppol => 'Peppol BIS Billing';

  @override
  String get peppolIdHint => 'Such as 9930:DE123456789 for a German VAT ID.';

  @override
  String get eInvoiceNeedsCompany =>
      'The company details had no email, phone or IBAN when this invoice was issued, so it can\'t be an e-invoice.';

  @override
  String get eInvoiceNeedsCustomer =>
      'The customer had no email address when this invoice was issued, so it can\'t be an e-invoice.';

  @override
  String get eInvoiceNeedsPeppolIds =>
      'Peppol needs the Peppol ID of the company and of the customer. Invoices issued after both are added can go by Peppol.';

  @override
  String get serviceDate => 'Service date';

  @override
  String get serviceUntil => 'Until, for work over several days';

  @override
  String get sameDay => 'On one day';

  @override
  String get noServiceDate => 'Choose the day of the work';

  @override
  String get servicePeriodInvalid => 'Pick a day after the service date.';

  @override
  String get issueNeedsServiceDate => 'Add the date of the work first.';

  @override
  String serviceOn(String date) {
    return 'Service date $date';
  }

  @override
  String servicePeriod(String from, String until) {
    return 'Service period $from – $until';
  }

  @override
  String get nothingOpen => 'Pick one from the list to see it here.';

  @override
  String get workDone => 'Work done';

  @override
  String get noWorkNotes => 'Nothing written yet.';

  @override
  String get writeWorkNotes => 'Write what was done';

  @override
  String get workNotesHint =>
      'What was done, what\'s still open, and anything the customer should know.';

  @override
  String get dictate => 'Dictate';

  @override
  String get listening => 'Listening…';

  @override
  String get dictationHint => 'Say what you did, what you used, and what\'s still open.';

  @override
  String get stopDictating => 'Done';

  @override
  String get writingUp => 'Writing it up…';

  @override
  String get nothingHeard => 'Nothing could be heard. Try again closer to the microphone.';

  @override
  String get dictationUnavailable =>
      'Dictation isn\'t available right now. Try again later, or type the notes.';

  @override
  String get microphoneNeeded =>
      'Siteline needs the microphone to dictate. Allow it in your settings.';

  @override
  String get addToJob => 'Add to job';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncStateSynced => 'Synced';

  @override
  String get syncStateSyncing => 'Syncing';

  @override
  String get syncStateOffline => 'Offline';

  @override
  String get syncStateFailed => 'Sync failed';

  @override
  String get syncNow => 'Sync now';

  @override
  String get neverSynced => 'Not synced with the server yet.';

  @override
  String lastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get nothingToSend => 'Everything is sent. Nothing is waiting on this device.';

  @override
  String changeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'status': 'Status',
      'check': 'Checklist',
      'timeEntry': 'Time',
      'deleteTime': 'Time removed',
      'photo': 'Photo',
      'deletePhoto': 'Photo removed',
      'signature': 'Signature',
      'material': 'Material',
      'deleteMaterial': 'Material removed',
      'workNotes': 'Work notes',
      'other': 'Change',
    });
    return '$_temp0';
  }

  @override
  String get loading => 'Loading';
}
