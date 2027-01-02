import 'package:supabase_flutter/supabase_flutter.dart';

String guildErrorMessage(Object error) {
  final message = error is PostgrestException
      ? error.message.toLowerCase()
      : '';

  if (message.contains('invite') &&
      (message.contains('expired') ||
          message.contains('invalid') ||
          message.contains('used') ||
          message.contains('revoked'))) {
    return 'Mã mời không hợp lệ, đã dùng hoặc hết hạn. Hãy xin mã mới từ quản trị viên.';
  }
  if (message.contains('age attestation')) {
    return 'Trước tiên, hãy hoàn tất xác nhận đủ 16 tuổi trong hồ sơ.';
  }
  if (message.contains('capacity exceeded')) {
    return 'Bang hội đã đủ 12 thành viên.';
  }
  if (message.contains('admin required') ||
      message.contains('not authorized') ||
      message.contains('unauthorized')) {
    return 'Bạn không có quyền thực hiện thao tác này.';
  }
  if (message.contains('report intake is disabled')) {
    return 'Tiếp nhận báo cáo đang tạm đóng. Chưa có báo cáo nào được gửi.';
  }
  return 'Hệ thống chưa thể hoàn tất thao tác. Hãy thử lại sau.';
}

bool isGuildReportIntakeDisabled(Object error) {
  final message = error is PostgrestException
      ? error.message.toLowerCase()
      : '';
  return message.contains('report intake is disabled');
}
