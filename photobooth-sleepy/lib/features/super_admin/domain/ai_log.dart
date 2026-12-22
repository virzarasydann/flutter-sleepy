import '../../../core/utils/json_read.dart';

/// Satu riwayat log AI dari `/histories-log-ai`, hanya dibaca Super Admin.
class AiLog {
  const AiLog({
    required this.id,
    required this.prompt,
    required this.responses,
    this.userId,
    this.createdAt,
  });

  factory AiLog.fromJson(Map<String, dynamic> json) {
    return AiLog(
      id: readString(json['id']),
      prompt: readString(json['prompt']),
      // Kontrak backend memakai `responses`, halaman web membaca `response`; terima keduanya.
      responses: readString(json['responses'] ?? json['response']),
      // Nama field pemilik belum terlihat dari web; terima beberapa kemungkinan.
      userId: readStringOrNull(json['idUsers'] ?? json['idUser'] ?? json['userId']),
      createdAt: readDateTime(json['createdAt']),
    );
  }

  final String id;
  final String prompt;
  final String responses;
  final String? userId;
  final DateTime? createdAt;
}
