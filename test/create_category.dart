import 'dart:convert';
import 'package:dio/dio.dart';

void main() async {
  final dio = Dio(BaseOptions(
    baseUrl: 'http://interview.geneat.pro/api/v1',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  // ✅ Token từ login trước đó
  const token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ4LXVzZXJOYW1lIjoibnZhMjAyIiwieC1mdWxsTmFtZSI6Ik5ndXnhu4VuIFbEg24gQSIsIngtdXNlcklkIjoiOWRmYjZjMzUtN2M3Zi00OThkLTlhMDAtYTg0NWRhNjU2MzUxIiwieC1yb2xlcyI6IltcIkFETUlOXCJdIiwieC1leHAiOiIxNzc2MTgxMzMwNDk1IiwieC1pYXQiOiIxNzgyMTgxMjcwNDk1IiwieC1sYW5ndWFnZSI6InZuIiwieC1yaWdodHMiOiJbXSIsIngtcGhvbmUiOiIwOTAxMjM0NTY3IiwiZXhwIjoxNzgyMTU2MDcwLCJpc3MiOiJHRU5FQVQgQ09SUCIsImF1ZCI6IkdFTkVBVCBDT1JQIn0.OGzADxMbQKfJi7l4hTOtrRyJ03trN64ISGRBwWGeVL4';

  try {
    print('📝 Tạo category...\n');

    final response = await dio.post(
      '/categories',
      data: {
        'name': 'Đồ uống',
        'description': 'Các loại nước giải khát',
      },
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );

    print('✅ Tạo category thành công!');
    print('\nResponse:');
    print(jsonEncode(response.data));
    
    if (response.data['isSuccess'] == true) {
      final categoryId = response.data['data']['id'];
      print('\n📌 Category ID: $categoryId');
      print('   Name: ${response.data['data']['name']}');
      print('   Description: ${response.data['data']['description']}');
    }
  } on DioException catch (e) {
    print('❌ Lỗi:');
    print('Status: ${e.response?.statusCode}');
    print('Message: ${e.message}');
    print('Response: ${e.response?.data}');
  } catch (e) {
    print('❌ Error: $e');
  }
}
