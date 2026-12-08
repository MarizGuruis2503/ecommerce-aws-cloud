
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  static const String _region = 'eu-north-1';
  static const String _clientId = '68kome262qst5a0ulhq233bg0c';

  static const String _endpoint =
      'https://cognito-idp.$_region.amazonaws.com/';

  Future<Map<String, dynamic>> _sendRequest(
    String action,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/x-amz-json-1.1',
        'X-Amz-Target': 'AWSCognitoIdentityProviderService.$action',
      },
      body: jsonEncode(body),
    );

    final data = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};

    if (response.statusCode != 200) {
      final message = data['message'] ??
          data['Message'] ??
          'Authentication request failed.';

      throw Exception(message.toString());
    }

    return data;
  }

  Future<String> signIn(String email, String password) async {
    final result = await _sendRequest(
      'InitiateAuth',
      {
        'AuthFlow': 'USER_PASSWORD_AUTH',
        'ClientId': _clientId,
        'AuthParameters': {
          'USERNAME': email.trim(),
          'PASSWORD': password,
        },
      },
    );

    final token = result['AuthenticationResult']?['IdToken'];

    if (token == null) {
      throw Exception('Login failed. No authentication token received.');
    }

    return token as String;
  }

  Future<void> signUp(
    String email,
    String password, {
    required String name,
  }) async {
    await _sendRequest(
      'SignUp',
      {
        'ClientId': _clientId,
        'Username': email.trim(),
        'Password': password,
        'UserAttributes': [
          {
            'Name': 'email',
            'Value': email.trim(),
          },
          {
            'Name': 'name',
            'Value': name.trim(),
          },
        ],
      },
    );
  }

  Future<void> confirmSignUp(
    String email,
    String confirmationCode,
  ) async {
    await _sendRequest(
      'ConfirmSignUp',
      {
        'ClientId': _clientId,
        'Username': email.trim(),
        'ConfirmationCode': confirmationCode.trim(),
      },
    );
  }

  Future<void> resendConfirmationCode(String email) async {
    await _sendRequest(
      'ResendConfirmationCode',
      {
        'ClientId': _clientId,
        'Username': email.trim(),
      },
    );
  }
}
