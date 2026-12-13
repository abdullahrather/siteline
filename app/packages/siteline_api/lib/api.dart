//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library openapi.api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/auth_api.dart';
part 'api/broadcast_api.dart';
part 'api/checklist_item_api.dart';
part 'api/company_api.dart';
part 'api/customer_api.dart';
part 'api/invoice_api.dart';
part 'api/invoice_e_invoice_api.dart';
part 'api/invoice_pdf_api.dart';
part 'api/job_dictation_api.dart';
part 'api/job_invoice_api.dart';
part 'api/job_photo_api.dart';
part 'api/job_report_api.dart';
part 'api/job_signature_api.dart';
part 'api/job_status_api.dart';
part 'api/job_work_notes_api.dart';
part 'api/live_api.dart';
part 'api/material_api.dart';
part 'api/notification_api.dart';
part 'api/push_token_api.dart';
part 'api/quote_api.dart';
part 'api/quote_pdf_api.dart';
part 'api/site_api.dart';
part 'api/sync_api.dart';
part 'api/team_api.dart';
part 'api/time_entry_api.dart';
part 'api/work_order_api.dart';

part 'model/auth_login200_response.dart';
part 'model/auth_login200_response_user.dart';
part 'model/auth_login429_response.dart';
part 'model/auth_login_request.dart';
part 'model/auth_me200_response.dart';
part 'model/checklist_item200_response.dart';
part 'model/checklist_item_request.dart';
part 'model/company_details_resource.dart';
part 'model/company_request.dart';
part 'model/company_resource.dart';
part 'model/company_show200_response.dart';
part 'model/customer_request.dart';
part 'model/customer_resource.dart';
part 'model/customers_destroy409_response.dart';
part 'model/customers_index200_response.dart';
part 'model/customers_index200_response_links.dart';
part 'model/customers_index200_response_meta.dart';
part 'model/customers_index200_response_meta_links_inner.dart';
part 'model/customers_store201_response.dart';
part 'model/customers_store201_response_data.dart';
part 'model/inline_object.dart';
part 'model/invoice_payment_request.dart';
part 'model/invoice_request.dart';
part 'model/invoice_request_lines_inner.dart';
part 'model/invoice_resource.dart';
part 'model/invoice_resource_buyer.dart';
part 'model/invoice_resource_customer.dart';
part 'model/invoice_resource_job.dart';
part 'model/invoice_resource_lines_inner.dart';
part 'model/invoice_resource_seller.dart';
part 'model/invoice_resource_vat_rates_inner.dart';
part 'model/invoice_status.dart';
part 'model/invoices_index200_response.dart';
part 'model/invoices_show200_response.dart';
part 'model/job_dictation200_response.dart';
part 'model/job_dictation200_response_data.dart';
part 'model/job_dictation200_response_data_materials_inner.dart';
part 'model/job_dictation200_response_data_materials_inner_unit.dart';
part 'model/job_dictation503_response.dart';
part 'model/job_dictation503_response_any_of.dart';
part 'model/job_dictation503_response_any_of1.dart';
part 'model/job_invoice_request.dart';
part 'model/job_photo_store200_response.dart';
part 'model/job_status.dart';
part 'model/job_status_request.dart';
part 'model/job_work_notes_request.dart';
part 'model/jobs_index200_response.dart';
part 'model/live200_response.dart';
part 'model/materials_update_request.dart';
part 'model/notification_index200_response.dart';
part 'model/notification_resource.dart';
part 'model/push_token_store_request.dart';
part 'model/quote_request.dart';
part 'model/quote_resource.dart';
part 'model/quote_resource_job.dart';
part 'model/quote_status.dart';
part 'model/quotes_index200_response.dart';
part 'model/quotes_store201_response.dart';
part 'model/role.dart';
part 'model/site_request.dart';
part 'model/site_resource.dart';
part 'model/site_store201_response.dart';
part 'model/sync200_response.dart';
part 'model/team_index200_response.dart';
part 'model/time_entries_update_request.dart';
part 'model/unit.dart';
part 'model/user_resource.dart';
part 'model/work_order_request.dart';
part 'model/work_order_request_checklist_inner.dart';
part 'model/work_order_resource.dart';
part 'model/work_order_resource_assignees_inner.dart';
part 'model/work_order_resource_checklist_inner.dart';
part 'model/work_order_resource_materials_inner.dart';
part 'model/work_order_resource_photos_inner.dart';
part 'model/work_order_resource_signature.dart';
part 'model/work_order_resource_time_entries_inner.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';
