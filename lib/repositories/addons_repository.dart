import 'package:spoilmedaddy/app_config.dart';
import 'package:spoilmedaddy/data_model/addons_response.dart';
import 'package:spoilmedaddy/repositories/api-request.dart';

class AddonsRepository {
  Future<List<AddonsListResponse>> getAddonsListResponse() async {
    // $();
    String url = ('${AppConfig.BASE_URL}/addon-list');
    final response = await ApiRequest.get(url: url);

    return addonsListResponseFromJson(response.body);
  }
}
//has_state =0
