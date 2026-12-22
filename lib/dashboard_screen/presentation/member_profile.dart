import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileApiProvider = Provider(
  (ref) => ProfileApi(ref.watch(apiDioProvider)),
);
final memberProfileProvider = FutureProvider.autoDispose((ref) {
  ref.watch(
    loginScreenNotifierProvider.select(
      (s) => s.loginScreenResponse?.data?.apiKey,
    ),
  );
  return ref.watch(profileApiProvider).fetch();
});

class MemberProfile {
  MemberProfile.fromJson(Map data)
    : editable = data['member_edit'] == true,
      values = {
        for (final key in [
          'firstname',
          'lastname',
          'email',
          'phone',
          'street',
          'country',
          'state',
          'city',
          'findus',
          'toured',
          'secret_question1',
          'secret_question2',
          'dob',
        ])
          key: data[key]?.toString().trim() ?? '',
      } {
    if (values['dob'] == '0000-00-00') values['dob'] = '';
  }
  final bool editable;
  final Map<String, String> values;
  String get name => '${values['firstname']} ${values['lastname']}'.trim();
  String get email => values['email']!;
}

class ProfileApi {
  const ProfileApi(this.dio);
  final Dio dio;

  Future<Map> _call(String command, Map<String, String> fields) async {
    final response = await dio.post<Object>(
      autobizMobileEndpoint,
      data: {'process': 'au_mobile_user', 'cmd': command, ...fields},
      options: Options(
        receiveTimeout: const Duration(seconds: 25),
        sendTimeout: const Duration(seconds: 20),
      ),
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Unexpected profile response.');
    }
    if (body['status'] != true && body['status'] != 1) {
      throw FormatException(
        body['server_message']?.toString() ??
            'Unable to complete your request.',
      );
    }
    return body;
  }

  Future<MemberProfile> fetch() async {
    final data = (await _call('get_profile', {
      'profile_view': 'member',
    }))['data'];
    if (data is! Map ||
        !data.containsKey('firstname') ||
        !data.containsKey('lastname')) {
      throw const FormatException('Profile details unavailable.');
    }
    return MemberProfile.fromJson(data);
  }

  Future<void> save(MemberProfile profile, Map<String, String> fields) async {
    if (!profile.editable) {
      await _call('update_user_profile', {
        'first_name': fields['firstname'] ?? profile.values['firstname']!,
        'last_name': fields['lastname'] ?? profile.values['lastname']!,
      });
      return;
    }
    await _call('update_member_profile', fields);
  }
}
