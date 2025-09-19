import 'dart:convert';

import 'package:spoilmedaddy/app_config.dart';
import 'package:spoilmedaddy/data_model/common_response.dart';
import 'package:spoilmedaddy/data_model/customer_package_response.dart';
import 'package:spoilmedaddy/helpers/shared_value_helper.dart';
import 'package:spoilmedaddy/middlewares/banned_user.dart';
import 'package:spoilmedaddy/repositories/api-request.dart';

class CustomerPackageRepository {
  Future<CustomerPackageResponse> getList() async {
    String url = ('${AppConfig.BASE_URL}/customer-packages');

    final response = await ApiRequest.get(url: url, headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer ${access_token.$}",
      "App-Language": app_language.$!,
    });

    return customerPackageResponseFromJson(response.body);
  }

  Future<dynamic> freePackagePayment(id) async {
    String url = ('${AppConfig.BASE_URL}/free/packages-payment');

    var postBody = jsonEncode({"package_id": "$id"});
    final response = await ApiRequest.post(
        url: url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${access_token.$}",
          "App-Language": app_language.$!,
        },
        body: postBody,
        middleware: BannedUser());
    return commonResponseFromJson(response.body);
  }

  Future<dynamic> offlinePackagePayment(
      {packageId, method, trx_id, photo}) async {
    String url = ('${AppConfig.BASE_URL}/offline/packages-payment');

    var postBody = jsonEncode({
      "package_id": "$packageId",
      "payment_option": "$method",
      "trx_id": "$trx_id",
      "photo": "$photo",
    });
    final response = await ApiRequest.post(
        url: url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${access_token.$}",
          "App-Language": app_language.$!,
        },
        body: postBody,
        middleware: BannedUser());
    return commonResponseFromJson(response.body);
  }
}
