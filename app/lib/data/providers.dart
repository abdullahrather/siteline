import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';
import 'package:siteline_api/api.dart' as sl;
import 'package:url_launcher/url_launcher.dart';

import '../api/api.dart';
import '../auth/auth_controller.dart';

typedef CustomerDetail = sl.CustomersStore201ResponseData;

/// The current time. Tests replace it to fix "this week".
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Monday 00:00 of the week [day] is in, in local time.
DateTime weekStart(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - 1));

/// Every job starting in the week from [monday], across all pages.
final weekJobsProvider = FutureProvider.autoDispose.family<List<Job>, DateTime>((
  ref,
  monday,
) async {
  final api = ref.watch(apiProvider);
  final sunday = DateTime(monday.year, monday.month, monday.day + 7);
  final jobs = <Job>[];
  for (var page = 1; ; page++) {
    final result = await Api.call(() => api.jobs.jobsIndex(from: monday, to: sunday, page: page));
    jobs.addAll(result.data);
    if (result.meta.currentPage >= result.meta.lastPage) return jobs;
  }
});

/// The jobs nobody has given a date yet, such as those made from accepted quotes, that are
/// still to do.
final unscheduledJobsProvider = FutureProvider.autoDispose<List<Job>>((ref) async {
  final api = ref.watch(apiProvider);
  final jobs = <Job>[];
  for (var page = 1; ; page++) {
    final result = await Api.call(() => api.jobs.jobsIndex(unscheduled: '1', page: page));
    jobs.addAll(result.data);
    if (result.meta.currentPage >= result.meta.lastPage) break;
  }
  return [
    for (final job in jobs)
      if (job.status == JobStatus.planned || job.status == JobStatus.inProgress) job,
  ];
});

final jobProvider = FutureProvider.autoDispose.family<Job, String>((ref, id) async {
  final response = await Api.call(() => ref.watch(apiProvider).jobs.jobsShow(id));
  return response.data;
});

/// A job photo's image, fetched with the device's token.
final photoBytesProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, id) => Api.bytes(() => ref.watch(apiProvider).photos.photosShowWithHttpInfo(id)),
);

/// The image of a job's signature; [Signature.signedAt] tells a new signature from an older one.
final signatureBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, ({String jobId, DateTime signedAt})>(
      (ref, key) =>
          Api.bytes(() => ref.watch(apiProvider).signature.jobSignatureShowWithHttpInfo(key.jobId)),
    );

/// Lets someone take or choose a photo, made smaller for the upload. Null when they cancel.
final pickPhotoProvider = Provider<Future<XFile?> Function(ImageSource source)>(
  (ref) =>
      (source) => ImagePicker().pickImage(
        source: source,
        maxWidth: 2000,
        maxHeight: 2000,
        imageQuality: 85,
      ),
);

/// Hands a PDF to the platform: the share sheet on phones, a download on the web, a save
/// dialog on desktops. Tests replace it.
final sharePdfProvider = Provider<Future<void> Function(Uint8List pdf, String fileName)>(
  (ref) =>
      (pdf, fileName) => Printing.sharePdf(bytes: pdf, filename: fileName),
);

/// Opens a phone number or an email address in the phone or mail app. Tests replace it.
final openLinkProvider = Provider<Future<bool> Function(Uri link)>((ref) => launchUrl);

/// Saves an XML file, such as an e-invoice: a download on the web, the Downloads folder
/// elsewhere. Tests replace it.
final saveXmlProvider = Provider<Future<void> Function(Uint8List xml, String name)>(
  (ref) => (xml, name) async {
    await FileSaver.instance.saveFile(
      name: name,
      bytes: xml,
      fileExtension: 'xml',
      mimeType: MimeType.xml,
    );
  },
);

/// The signed-in person's latest notifications, and how many are unread.
final notificationsProvider = FutureProvider.autoDispose<sl.NotificationIndex200Response>(
  (ref) => Api.call(() => ref.watch(apiProvider).notifications.notificationIndex()),
);

final customerProvider = FutureProvider.autoDispose.family<CustomerDetail, String>((ref, id) async {
  final response = await Api.call(() => ref.watch(apiProvider).customers.customersShow(id));
  return response.data;
});

final teamProvider = FutureProvider.autoDispose<List<Member>>((ref) async {
  final response = await Api.call(() => ref.watch(apiProvider).team.teamIndex());
  return response.data;
});

/// One search's customers, loaded a page at a time.
class CustomerPage {
  const CustomerPage(this.customers, {required this.page, required this.hasMore});

  final List<Customer> customers;
  final int page;
  final bool hasMore;
}

final customerListProvider = AsyncNotifierProvider.autoDispose
    .family<CustomerList, CustomerPage, String>(CustomerList.new);

class CustomerList extends AsyncNotifier<CustomerPage> {
  CustomerList(this.query);

  final String query;

  @override
  Future<CustomerPage> build() => _load(1, const []);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || state.isLoading) return;
    state = await AsyncValue.guard(() => _load(current.page + 1, current.customers));
  }

  Future<CustomerPage> _load(int page, List<Customer> before) async {
    final api = ref.read(apiProvider);
    final result = await Api.call(
      () => api.customers.customersIndex(q: query.isEmpty ? null : query, page: page),
    );
    return CustomerPage(
      [...before, ...result.data],
      page: page,
      hasMore: result.meta.currentPage < result.meta.lastPage,
    );
  }
}

/// The company with its billing details, for owners and the office.
final companyProvider = FutureProvider.autoDispose<CompanyDetails>((ref) async {
  final response = await Api.call(() => ref.watch(apiProvider).company.companyShow());
  return response.data;
});

class InvoicePage {
  const InvoicePage(this.invoices, {required this.page, required this.hasMore});

  final List<Invoice> invoices;
  final int page;
  final bool hasMore;
}

/// Invoices, newest first, a page at a time; all of them, or those with one status.
final invoiceListProvider = AsyncNotifierProvider.autoDispose
    .family<InvoiceList, InvoicePage, InvoiceStatus?>(InvoiceList.new);

class InvoiceList extends AsyncNotifier<InvoicePage> {
  InvoiceList(this.status);

  final InvoiceStatus? status;

  @override
  Future<InvoicePage> build() => _load(1, const []);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || state.isLoading) return;
    state = await AsyncValue.guard(() => _load(current.page + 1, current.invoices));
  }

  Future<InvoicePage> _load(int page, List<Invoice> before) async {
    final api = ref.read(apiProvider);
    final result = await Api.call(() => api.invoices.invoicesIndex(status: status, page: page));
    return InvoicePage(
      [...before, ...result.data],
      page: page,
      hasMore: result.meta.currentPage < result.meta.lastPage,
    );
  }
}

final invoiceProvider = FutureProvider.autoDispose.family<Invoice, String>((ref, id) async {
  final response = await Api.call(() => ref.watch(apiProvider).invoices.invoicesShow(id));
  return response.data;
});

class QuotePage {
  const QuotePage(this.quotes, {required this.page, required this.hasMore});

  final List<Quote> quotes;
  final int page;
  final bool hasMore;
}

/// Quotes, newest first, a page at a time; all of them, or those with one status.
final quoteListProvider = AsyncNotifierProvider.autoDispose
    .family<QuoteList, QuotePage, QuoteStatus?>(QuoteList.new);

class QuoteList extends AsyncNotifier<QuotePage> {
  QuoteList(this.status);

  final QuoteStatus? status;

  @override
  Future<QuotePage> build() => _load(1, const []);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || state.isLoading) return;
    state = await AsyncValue.guard(() => _load(current.page + 1, current.quotes));
  }

  Future<QuotePage> _load(int page, List<Quote> before) async {
    final api = ref.read(apiProvider);
    final result = await Api.call(() => api.quotes.quotesIndex(status: status, page: page));
    return QuotePage(
      [...before, ...result.data],
      page: page,
      hasMore: result.meta.currentPage < result.meta.lastPage,
    );
  }
}

final quoteProvider = FutureProvider.autoDispose.family<Quote, String>((ref, id) async {
  final response = await Api.call(() => ref.watch(apiProvider).quotes.quotesShow(id));
  return response.data;
});
