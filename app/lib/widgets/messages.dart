import 'package:flutter/widgets.dart';

import '../api/api.dart';
import '../l10n/app_localizations.dart';

/// What to tell people when a request fails.
String failureMessage(AppLocalizations t, Object error) => switch (error) {
  ApiException(failure: ApiFailure.offline) => t.offline,
  ApiException(failure: ApiFailure.notFound) => t.notFound,
  ApiException(failure: ApiFailure.forbidden) => t.forbidden,
  ApiException(failure: ApiFailure.tooManyAttempts) => t.tooManyAttempts,
  ApiException(failure: ApiFailure.invalid) => t.checkFields,
  _ => t.serverError,
};

/// Checks a field with [local] first, then shows what the server said about [field], if anything.
FormFieldValidator<String> serverChecked(
  Map<String, String> errors,
  String field, [
  FormFieldValidator<String>? local,
]) =>
    (value) => local?.call(value) ?? errors[field];

/// Empty, or a Peppol participant ID: a four-digit scheme, a colon and the ID.
FormFieldValidator<String> peppolIdCheck(AppLocalizations t) => (value) {
  final text = (value ?? '').trim();
  return text.isEmpty || RegExp(r'^\d{4}:\S+$').hasMatch(text) ? null : t.peppolIdInvalid;
};

String statusLabel(AppLocalizations t, JobStatus status) => switch (status) {
  JobStatus.planned => t.statusPlanned,
  JobStatus.inProgress => t.statusInProgress,
  JobStatus.done => t.statusDone,
  JobStatus.cancelled => t.statusCancelled,
};

String roleLabel(AppLocalizations t, Role role) => switch (role) {
  Role.owner => t.roleOwner,
  Role.office => t.roleOffice,
  Role.worker => t.roleWorker,
};
