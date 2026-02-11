class OssUploadResponse {
  final String url;
  final String filename;
  final String fileType;
  final int size;
  final String uploadedAt;

  OssUploadResponse({
    required this.url,
    required this.filename,
    required this.fileType,
    required this.size,
    required this.uploadedAt,
  });

  factory OssUploadResponse.fromJson(Map<String, dynamic> json) {
    return OssUploadResponse(
      url: json['url'] ?? '',
      filename: json['filename'] ?? '',
      fileType: json['file_type'] ?? '',
      size: json['size'] ?? 0,
      uploadedAt: json['uploaded_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'filename': filename,
      'file_type': fileType,
      'size': size,
      'uploaded_at': uploadedAt,
    };
  }

  OssUploadResponse copyWith({
    String? url,
    String? filename,
    String? fileType,
    int? size,
    String? uploadedAt,
  }) {
    return OssUploadResponse(
      url: url ?? this.url,
      filename: filename ?? this.filename,
      fileType: fileType ?? this.fileType,
      size: size ?? this.size,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}
