import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[delegate, ...GlobalMaterialLocalizations.delegates];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Siteline'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Plan jobs, work on site, send the invoice.'**
  String get tagline;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match an account.'**
  String get invalidCredentials;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute, then try again.'**
  String get tooManyAttempts;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection and try again.'**
  String get offline;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Try again in a moment.'**
  String get serverError;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @jobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobs;

  /// No description provided for @myJobs.
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get myJobs;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @team.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get team;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get required;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'This no longer exists, or it isn\'t yours to see.'**
  String get notFound;

  /// No description provided for @forbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this.'**
  String get forbidden;

  /// No description provided for @checkFields.
  ///
  /// In en, this message translates to:
  /// **'Some fields need another look.'**
  String get checkFields;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send an email'**
  String get sendEmail;

  /// No description provided for @cantOpenLink.
  ///
  /// In en, this message translates to:
  /// **'No app on this device can open that.'**
  String get cantOpenLink;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @jobCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job} other{{count} jobs}}'**
  String jobCount(int count);

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @noJobsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No jobs this week.'**
  String get noJobsThisWeek;

  /// No description provided for @notScheduledYet.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled yet'**
  String get notScheduledYet;

  /// No description provided for @newJob.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get newJob;

  /// No description provided for @editJob.
  ///
  /// In en, this message translates to:
  /// **'Edit job'**
  String get editJob;

  /// No description provided for @deleteJob.
  ///
  /// In en, this message translates to:
  /// **'Delete job'**
  String get deleteJob;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @site.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get site;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get ends;

  /// No description provided for @assignees.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignees;

  /// No description provided for @nobodyAssigned.
  ///
  /// In en, this message translates to:
  /// **'Nobody assigned yet'**
  String get nobodyAssigned;

  /// No description provided for @chooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get chooseCustomer;

  /// No description provided for @noSitesForCustomer.
  ///
  /// In en, this message translates to:
  /// **'This customer has no sites yet. Add one on the customer\'s page first.'**
  String get noSitesForCustomer;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get titleRequired;

  /// No description provided for @customerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer.'**
  String get customerRequired;

  /// No description provided for @siteRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a site.'**
  String get siteRequired;

  /// No description provided for @endsBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end can\'t be before the start.'**
  String get endsBeforeStart;

  /// No description provided for @notScheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get notScheduled;

  /// No description provided for @statusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get statusPlanned;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get roleOffice;

  /// No description provided for @roleWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get roleWorker;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @deleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get deleteCustomer;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search by name, email or phone'**
  String get searchCustomers;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get noCustomers;

  /// No description provided for @noCustomersFound.
  ///
  /// In en, this message translates to:
  /// **'No customers match.'**
  String get noCustomersFound;

  /// No description provided for @customerHasJobs.
  ///
  /// In en, this message translates to:
  /// **'This customer has jobs, so it can\'t be deleted.'**
  String get customerHasJobs;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @sites.
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get sites;

  /// No description provided for @noSites.
  ///
  /// In en, this message translates to:
  /// **'No sites yet.'**
  String get noSites;

  /// No description provided for @addSite.
  ///
  /// In en, this message translates to:
  /// **'Add site'**
  String get addSite;

  /// No description provided for @editSite.
  ///
  /// In en, this message translates to:
  /// **'Edit site'**
  String get editSite;

  /// No description provided for @deleteSite.
  ///
  /// In en, this message translates to:
  /// **'Delete site'**
  String get deleteSite;

  /// No description provided for @siteHasJobs.
  ///
  /// In en, this message translates to:
  /// **'This site has jobs, so it can\'t be deleted.'**
  String get siteHasJobs;

  /// No description provided for @siteName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional), such as \"Shop\"'**
  String get siteName;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCode;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country code'**
  String get country;

  /// No description provided for @countryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a two-letter code such as DE.'**
  String get countryInvalid;

  /// No description provided for @sitesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sites} =1{1 site} other{{count} sites}}'**
  String sitesCount(int count);

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This can\'t be undone.'**
  String deleteConfirm(String name);

  /// No description provided for @weekOf.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String weekOf(String start, String end);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. These are the jobs saved on this device; your changes are sent when you\'re back online.'**
  String get offlineBanner;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync with the server. Trying again shortly.'**
  String get syncFailed;

  /// No description provided for @changeRejected.
  ///
  /// In en, this message translates to:
  /// **'A change couldn\'t be saved because the job was removed or reassigned.'**
  String get changeRejected;

  /// No description provided for @startJob.
  ///
  /// In en, this message translates to:
  /// **'Start job'**
  String get startJob;

  /// No description provided for @finishJob.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get finishJob;

  /// No description provided for @waitingToSend.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get waitingToSend;

  /// No description provided for @notSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes not sent yet'**
  String get notSentTitle;

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get signOutAnyway;

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to be sent} other{{count} changes waiting to be sent}}'**
  String pendingChanges(int count);

  /// No description provided for @notSentBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change hasn\'t reached the server yet. If you sign out now, it\'s lost.} other{{count} changes haven\'t reached the server yet. If you sign out now, they\'re lost.}}'**
  String notSentBody(int count);

  /// No description provided for @checklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String checklistProgress(int done, int total);

  /// No description provided for @checklistItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get checklistItem;

  /// No description provided for @addChecklistItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addChecklistItem;

  /// No description provided for @removeChecklistItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeChecklistItem;

  /// No description provided for @timeWorked.
  ///
  /// In en, this message translates to:
  /// **'Time worked'**
  String get timeWorked;

  /// No description provided for @noTimeYet.
  ///
  /// In en, this message translates to:
  /// **'No time recorded yet.'**
  String get noTimeYet;

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get startTimer;

  /// No description provided for @stopTimer.
  ///
  /// In en, this message translates to:
  /// **'Stop timer'**
  String get stopTimer;

  /// No description provided for @timerRunning.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get timerRunning;

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String hoursMinutes(int hours, String minutes);

  /// No description provided for @deleteTimeEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete time entry'**
  String get deleteTimeEntry;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet.'**
  String get noPhotosYet;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get choosePhoto;

  /// No description provided for @deletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get deletePhoto;

  /// No description provided for @notAvailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Not available offline'**
  String get notAvailableOffline;

  /// No description provided for @signature.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s signature'**
  String get signature;

  /// No description provided for @notSignedYet.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet.'**
  String get notSignedYet;

  /// No description provided for @getSignature.
  ///
  /// In en, this message translates to:
  /// **'Get signature'**
  String get getSignature;

  /// No description provided for @signAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign again'**
  String get signAgain;

  /// No description provided for @signedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {name}, {when}'**
  String signedBy(String name, String when);

  /// No description provided for @signerName.
  ///
  /// In en, this message translates to:
  /// **'Name of the person signing'**
  String get signerName;

  /// No description provided for @signHere.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get signHere;

  /// No description provided for @clearSignature.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSignature;

  /// No description provided for @signatureRequired.
  ///
  /// In en, this message translates to:
  /// **'Please sign first.'**
  String get signatureRequired;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @mapOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Map of the day'**
  String get mapOfTheDay;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @noJobsThisDay.
  ///
  /// In en, this message translates to:
  /// **'No jobs on this day.'**
  String get noJobsThisDay;

  /// No description provided for @notOnTheMap.
  ///
  /// In en, this message translates to:
  /// **'Not on the map'**
  String get notOnTheMap;

  /// No description provided for @jobReport.
  ///
  /// In en, this message translates to:
  /// **'Job report'**
  String get jobReport;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'Nothing new.'**
  String get noNotifications;

  /// No description provided for @noticeAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned to you: {job}'**
  String noticeAssigned(String job);

  /// No description provided for @noticeUnassigned.
  ///
  /// In en, this message translates to:
  /// **'No longer assigned to you: {job}'**
  String noticeUnassigned(String job);

  /// No description provided for @noticeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {job}'**
  String noticeCancelled(String job);

  /// No description provided for @noticeFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished: {job}'**
  String noticeFinished(String job);

  /// No description provided for @noticeStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {when}'**
  String noticeStarts(String when);

  /// No description provided for @pushOff.
  ///
  /// In en, this message translates to:
  /// **'Get notifications on this device, even when Siteline is closed.'**
  String get pushOff;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @pushBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for Siteline on this device. Allow them in the device\'s settings to get them when Siteline is closed.'**
  String get pushBlocked;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'Materials used'**
  String get materials;

  /// No description provided for @noMaterialsYet.
  ///
  /// In en, this message translates to:
  /// **'No materials recorded yet.'**
  String get noMaterialsYet;

  /// No description provided for @addMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get addMaterial;

  /// No description provided for @editMaterial.
  ///
  /// In en, this message translates to:
  /// **'Edit material'**
  String get editMaterial;

  /// No description provided for @deleteMaterial.
  ///
  /// In en, this message translates to:
  /// **'Delete material'**
  String get deleteMaterial;

  /// No description provided for @materialDescription.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialDescription;

  /// No description provided for @materialDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Say what was used.'**
  String get materialDescriptionRequired;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0, with up to three decimals.'**
  String get quantityInvalid;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get unitPiece;

  /// No description provided for @unitMetre.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get unitMetre;

  /// No description provided for @unitSquareMetre.
  ///
  /// In en, this message translates to:
  /// **'m²'**
  String get unitSquareMetre;

  /// No description provided for @unitCubicMetre.
  ///
  /// In en, this message translates to:
  /// **'m³'**
  String get unitCubicMetre;

  /// No description provided for @unitKilogram.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKilogram;

  /// No description provided for @unitLitre.
  ///
  /// In en, this message translates to:
  /// **'l'**
  String get unitLitre;

  /// No description provided for @billingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing address'**
  String get billingAddress;

  /// No description provided for @billingAddressIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Fill in the whole address, or leave it empty.'**
  String get billingAddressIncomplete;

  /// No description provided for @companyDetails.
  ///
  /// In en, this message translates to:
  /// **'Company details'**
  String get companyDetails;

  /// No description provided for @companyDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on quotes and invoices.'**
  String get companyDetailsHint;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @taxAndBank.
  ///
  /// In en, this message translates to:
  /// **'Tax and bank'**
  String get taxAndBank;

  /// No description provided for @invoiceDefaults.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoiceDefaults;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get currency;

  /// No description provided for @currencyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a three-letter code such as EUR.'**
  String get currencyInvalid;

  /// No description provided for @vatId.
  ///
  /// In en, this message translates to:
  /// **'VAT ID'**
  String get vatId;

  /// No description provided for @taxNumber.
  ///
  /// In en, this message translates to:
  /// **'Tax number'**
  String get taxNumber;

  /// No description provided for @iban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get iban;

  /// No description provided for @bic.
  ///
  /// In en, this message translates to:
  /// **'BIC'**
  String get bic;

  /// No description provided for @hourlyRate.
  ///
  /// In en, this message translates to:
  /// **'Hourly rate, net'**
  String get hourlyRate;

  /// No description provided for @vatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT rate in %'**
  String get vatRate;

  /// No description provided for @paymentDays.
  ///
  /// In en, this message translates to:
  /// **'Payment term in days'**
  String get paymentDays;

  /// No description provided for @numberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get numberInvalid;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices here. Start one from a job.'**
  String get noInvoices;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get filterDrafts;

  /// No description provided for @filterUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get filterUnpaid;

  /// No description provided for @filterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get filterPaid;

  /// No description provided for @invoiceDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get invoiceDraft;

  /// No description provided for @invoiceUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get invoiceUnpaid;

  /// No description provided for @invoicePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicePaid;

  /// No description provided for @invoiceOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get invoiceOverdue;

  /// No description provided for @issuedOn.
  ///
  /// In en, this message translates to:
  /// **'Issued {date}'**
  String issuedOn(String date);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOn(String date);

  /// No description provided for @billTo.
  ///
  /// In en, this message translates to:
  /// **'Bill to'**
  String get billTo;

  /// No description provided for @editInvoice.
  ///
  /// In en, this message translates to:
  /// **'Edit invoice'**
  String get editInvoice;

  /// No description provided for @deleteInvoice.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get deleteInvoice;

  /// No description provided for @issueInvoice.
  ///
  /// In en, this message translates to:
  /// **'Issue invoice'**
  String get issueInvoice;

  /// No description provided for @issueConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue this invoice?'**
  String get issueConfirmTitle;

  /// No description provided for @issueConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It gets the next number and today\'s date. After that, it can\'t be changed or deleted.'**
  String get issueConfirmBody;

  /// No description provided for @cancelInvoice.
  ///
  /// In en, this message translates to:
  /// **'Cancel invoice'**
  String get cancelInvoice;

  /// No description provided for @cancelInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel invoice {number}?'**
  String cancelInvoiceTitle(String number);

  /// No description provided for @cancelInvoiceBody.
  ///
  /// In en, this message translates to:
  /// **'This makes a credit note with the next number that cancels the whole invoice. It can\'t be undone. The job can then get a new invoice.'**
  String get cancelInvoiceBody;

  /// No description provided for @keepInvoice.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepInvoice;

  /// No description provided for @creditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get creditNote;

  /// No description provided for @invoiceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get invoiceCancelled;

  /// No description provided for @cancelsInvoice.
  ///
  /// In en, this message translates to:
  /// **'Cancels invoice {number}'**
  String cancelsInvoice(String number);

  /// No description provided for @cancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by credit note {number}'**
  String cancelledBy(String number);

  /// No description provided for @finalInvoice.
  ///
  /// In en, this message translates to:
  /// **'Final invoice'**
  String get finalInvoice;

  /// No description provided for @downPaymentInvoice.
  ///
  /// In en, this message translates to:
  /// **'Down payment invoice'**
  String get downPaymentInvoice;

  /// No description provided for @lessDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Less down payment {number}'**
  String lessDownPayment(String number);

  /// No description provided for @stillToPay.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get stillToPay;

  /// No description provided for @issue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get issue;

  /// No description provided for @issueNeedsCompany.
  ///
  /// In en, this message translates to:
  /// **'Add the company\'s address, VAT ID or tax number, email, phone and IBAN first, in the company details.'**
  String get issueNeedsCompany;

  /// No description provided for @issueNeedsCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add the customer\'s billing address first.'**
  String get issueNeedsCustomer;

  /// No description provided for @issueNeedsLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line first.'**
  String get issueNeedsLines;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get markPaid;

  /// No description provided for @markUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as unpaid'**
  String get markUnpaid;

  /// No description provided for @invoiceLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get invoiceLines;

  /// No description provided for @addLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get addLine;

  /// No description provided for @removeLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get removeLine;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price, net'**
  String get unitPrice;

  /// No description provided for @vatPercent.
  ///
  /// In en, this message translates to:
  /// **'VAT %'**
  String get vatPercent;

  /// No description provided for @vatTreatment.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vatTreatment;

  /// No description provided for @vatStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard rates'**
  String get vatStandard;

  /// No description provided for @vatReverseCharge.
  ///
  /// In en, this message translates to:
  /// **'Reverse charge (§ 13b UStG)'**
  String get vatReverseCharge;

  /// No description provided for @vatSmallBusiness.
  ///
  /// In en, this message translates to:
  /// **'Small business (§ 19 UStG)'**
  String get vatSmallBusiness;

  /// No description provided for @reverseChargeNote.
  ///
  /// In en, this message translates to:
  /// **'Reverse charge: the customer owes the VAT (§ 13b UStG).'**
  String get reverseChargeNote;

  /// No description provided for @smallBusinessNote.
  ///
  /// In en, this message translates to:
  /// **'No VAT: small business (§ 19 UStG).'**
  String get smallBusinessNote;

  /// No description provided for @issueNeedsVatIds.
  ///
  /// In en, this message translates to:
  /// **'Reverse charge needs the VAT ID of the company and of the customer.'**
  String get issueNeedsVatIds;

  /// No description provided for @smallBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'New invoices charge no VAT.'**
  String get smallBusinessHint;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vat;

  /// No description provided for @unitHour.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHour;

  /// No description provided for @netTotal.
  ///
  /// In en, this message translates to:
  /// **'Total net'**
  String get netTotal;

  /// No description provided for @vatAt.
  ///
  /// In en, this message translates to:
  /// **'VAT {rate} %'**
  String vatAt(String rate);

  /// No description provided for @grossTotal.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get grossTotal;

  /// No description provided for @priceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount with up to two decimals.'**
  String get priceInvalid;

  /// No description provided for @vatInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate from 0 to 100.'**
  String get vatInvalid;

  /// No description provided for @quotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get quotes;

  /// No description provided for @quote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get quote;

  /// No description provided for @noQuotes.
  ///
  /// In en, this message translates to:
  /// **'No quotes here. Start one with New quote.'**
  String get noQuotes;

  /// No description provided for @newQuote.
  ///
  /// In en, this message translates to:
  /// **'New quote'**
  String get newQuote;

  /// No description provided for @editQuote.
  ///
  /// In en, this message translates to:
  /// **'Edit quote'**
  String get editQuote;

  /// No description provided for @deleteQuote.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get deleteQuote;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get filterOpen;

  /// No description provided for @filterAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get filterAccepted;

  /// No description provided for @quoteDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get quoteDraft;

  /// No description provided for @quoteSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get quoteSent;

  /// No description provided for @quoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get quoteAccepted;

  /// No description provided for @quoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get quoteDeclined;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String validUntil(String date);

  /// No description provided for @quoteExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get quoteExpired;

  /// No description provided for @expiredOn.
  ///
  /// In en, this message translates to:
  /// **'Expired {date}'**
  String expiredOn(String date);

  /// No description provided for @acceptExpiredQuote.
  ///
  /// In en, this message translates to:
  /// **'This quote expired on {date}. Accept it anyway?'**
  String acceptExpiredQuote(String date);

  /// No description provided for @acceptAnyway.
  ///
  /// In en, this message translates to:
  /// **'Accept anyway'**
  String get acceptAnyway;

  /// No description provided for @declineQuoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this quote as declined?'**
  String get declineQuoteConfirmTitle;

  /// No description provided for @declineQuoteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'If the customer changes their mind, you can reopen it.'**
  String get declineQuoteConfirmBody;

  /// No description provided for @markDeclined.
  ///
  /// In en, this message translates to:
  /// **'Mark declined'**
  String get markDeclined;

  /// No description provided for @reopenQuote.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopenQuote;

  /// No description provided for @sentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String sentOn(String date);

  /// No description provided for @validUntilLabel.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get validUntilLabel;

  /// No description provided for @noValidUntil.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get noValidUntil;

  /// No description provided for @sendQuote.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get sendQuote;

  /// No description provided for @sendQuoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this quote as sent?'**
  String get sendQuoteConfirmTitle;

  /// No description provided for @sendQuoteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It gets the next number and today\'s date. After that, it can\'t be changed or deleted.'**
  String get sendQuoteConfirmBody;

  /// No description provided for @acceptQuote.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get acceptQuote;

  /// No description provided for @declineQuote.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get declineQuote;

  /// No description provided for @quoteGrossTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get quoteGrossTotal;

  /// No description provided for @eInvoices.
  ///
  /// In en, this message translates to:
  /// **'E-invoices'**
  String get eInvoices;

  /// No description provided for @eInvoicesHint.
  ///
  /// In en, this message translates to:
  /// **'Only needed for customers who receive e-invoices: businesses and public bodies.'**
  String get eInvoicesHint;

  /// No description provided for @buyerReference.
  ///
  /// In en, this message translates to:
  /// **'Buyer reference or Leitweg-ID'**
  String get buyerReference;

  /// No description provided for @peppolId.
  ///
  /// In en, this message translates to:
  /// **'Peppol ID'**
  String get peppolId;

  /// No description provided for @peppolIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a four-digit scheme, a colon and the ID, such as 9930:DE123456789.'**
  String get peppolIdInvalid;

  /// No description provided for @eInvoice.
  ///
  /// In en, this message translates to:
  /// **'E-invoice'**
  String get eInvoice;

  /// No description provided for @xrechnung.
  ///
  /// In en, this message translates to:
  /// **'XRechnung (Germany)'**
  String get xrechnung;

  /// No description provided for @peppol.
  ///
  /// In en, this message translates to:
  /// **'Peppol BIS Billing'**
  String get peppol;

  /// No description provided for @peppolIdHint.
  ///
  /// In en, this message translates to:
  /// **'Such as 9930:DE123456789 for a German VAT ID.'**
  String get peppolIdHint;

  /// No description provided for @eInvoiceNeedsCompany.
  ///
  /// In en, this message translates to:
  /// **'The company details had no email, phone or IBAN when this invoice was issued, so it can\'t be an e-invoice.'**
  String get eInvoiceNeedsCompany;

  /// No description provided for @eInvoiceNeedsCustomer.
  ///
  /// In en, this message translates to:
  /// **'The customer had no email address when this invoice was issued, so it can\'t be an e-invoice.'**
  String get eInvoiceNeedsCustomer;

  /// No description provided for @eInvoiceNeedsPeppolIds.
  ///
  /// In en, this message translates to:
  /// **'Peppol needs the Peppol ID of the company and of the customer. Invoices issued after both are added can go by Peppol.'**
  String get eInvoiceNeedsPeppolIds;

  /// No description provided for @serviceDate.
  ///
  /// In en, this message translates to:
  /// **'Service date'**
  String get serviceDate;

  /// No description provided for @serviceUntil.
  ///
  /// In en, this message translates to:
  /// **'Until, for work over several days'**
  String get serviceUntil;

  /// No description provided for @sameDay.
  ///
  /// In en, this message translates to:
  /// **'On one day'**
  String get sameDay;

  /// No description provided for @noServiceDate.
  ///
  /// In en, this message translates to:
  /// **'Choose the day of the work'**
  String get noServiceDate;

  /// No description provided for @servicePeriodInvalid.
  ///
  /// In en, this message translates to:
  /// **'Pick a day after the service date.'**
  String get servicePeriodInvalid;

  /// No description provided for @issueNeedsServiceDate.
  ///
  /// In en, this message translates to:
  /// **'Add the date of the work first.'**
  String get issueNeedsServiceDate;

  /// No description provided for @serviceOn.
  ///
  /// In en, this message translates to:
  /// **'Service date {date}'**
  String serviceOn(String date);

  /// No description provided for @servicePeriod.
  ///
  /// In en, this message translates to:
  /// **'Service period {from} – {until}'**
  String servicePeriod(String from, String until);

  /// No description provided for @nothingOpen.
  ///
  /// In en, this message translates to:
  /// **'Pick one from the list to see it here.'**
  String get nothingOpen;

  /// No description provided for @workDone.
  ///
  /// In en, this message translates to:
  /// **'Work done'**
  String get workDone;

  /// No description provided for @noWorkNotes.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet.'**
  String get noWorkNotes;

  /// No description provided for @writeWorkNotes.
  ///
  /// In en, this message translates to:
  /// **'Write what was done'**
  String get writeWorkNotes;

  /// No description provided for @workNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What was done, what\'s still open, and anything the customer should know.'**
  String get workNotesHint;

  /// No description provided for @dictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictate;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get listening;

  /// No description provided for @dictationHint.
  ///
  /// In en, this message translates to:
  /// **'Say what you did, what you used, and what\'s still open.'**
  String get dictationHint;

  /// No description provided for @stopDictating.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stopDictating;

  /// No description provided for @writingUp.
  ///
  /// In en, this message translates to:
  /// **'Writing it up…'**
  String get writingUp;

  /// No description provided for @nothingHeard.
  ///
  /// In en, this message translates to:
  /// **'Nothing could be heard. Try again closer to the microphone.'**
  String get nothingHeard;

  /// No description provided for @dictationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn\'t available right now. Try again later, or type the notes.'**
  String get dictationUnavailable;

  /// No description provided for @microphoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'Siteline needs the microphone to dictate. Allow it in your settings.'**
  String get microphoneNeeded;

  /// No description provided for @addToJob.
  ///
  /// In en, this message translates to:
  /// **'Add to job'**
  String get addToJob;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncStateSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStateSynced;

  /// No description provided for @syncStateSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncStateSyncing;

  /// No description provided for @syncStateOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get syncStateOffline;

  /// No description provided for @syncStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncStateFailed;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced with the server yet.'**
  String get neverSynced;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String lastSynced(String time);

  /// No description provided for @nothingToSend.
  ///
  /// In en, this message translates to:
  /// **'Everything is sent. Nothing is waiting on this device.'**
  String get nothingToSend;

  /// No description provided for @changeKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, status{Status} check{Checklist} timeEntry{Time} deleteTime{Time removed} photo{Photo} deletePhoto{Photo removed} signature{Signature} material{Material} deleteMaterial{Material removed} workNotes{Work notes} other{Change}}'**
  String changeKind(String kind);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
