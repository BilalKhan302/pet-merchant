class Constants {
  // Base URL
  static const String apiBaseUrl = 'https://cdsrh.top/merchant';

  // 1. Auth Endpoints
  static const String loginEndpoint = "/v1/app/auth/login";
  static const String registerEndpoint = "/v1/app/auth/register";
  static const String sendCodeEndpoint = "/v1/app/auth/send-verification-code";
  static const String verifyCodeLoginEndpoint =
      "/v1/app/auth/verify-code-login";
  static const String forgotPasswordEndpoint = "/v1/app/auth/forgot-password";
  static const String logoutEndpoint = "/v1/app/logout";

  // 2. Public Endpoints
  static const String publicConfigEndpoint = "/v1/app/public/config";
  static const String publicServicesEndpoint = "/v1/app/public/services";

  // 3. Merchant Profile Management
  static const String profileEndpoint = "/v1/app/profile"; // GET, PUT
  static const String updateAvatarEndpoint = "/v1/app/avatar"; // PUT

  // 4. Shop Information Management
  static const String shopInfoEndpoint = "/v1/app/shop/info"; // GET, PUT
  static const String shopCreateEndpoint = "/v1/app/shop/create"; // POST
  static const String shopStatusEndpoint = "/v1/app/shop/status"; // PUT
  static const String shopPhotosEndpoint = "/v1/app/shop/photos"; // GET, POST
  // For DELETE: /v1/app/shop/photos/{id} - Append ID manually

  // 5. Verification (Real-name Auth)
  static const String verificationStatusEndpoint =
      "/v1/app/auth/verification-status";
  static const String submitVerificationEndpoint =
      "/v1/app/auth/submit-verification";
  static const String verificationInfoEndpoint =
      "/v1/app/auth/verification-info";

  // 6. Service Management
  static const String serviceListEndpoint = "/v1/app/services"; // GET
  static const String createServiceEndpoint = "/v1/app/services"; // POST
  // Dynamic Base URLs (Append ID):
  static const String serviceBaseEndpoint =
      "/v1/app/services"; // PUT, DELETE /{id}
  // Example: "$serviceBaseEndpoint/$id/status"

  // 7. Staff Management
  static const String staffListEndpoint = "/v1/app/staff"; // GET (with params)
  static const String createStaffEndpoint = "/v1/app/staff"; // POST
  // Dynamic Base URL:
  static const String staffBaseEndpoint =
      "/v1/app/staff"; // PUT, DELETE, GET /{id}

  // --- 7.7 Staff Type Management (NEW) ---
  static const String staffTypesEndpoint = "/v1/app/staff/types"; // GET, POST
  static const String staffTypesBaseEndpoint =
      "/v1/app/staff/types"; // PUT, DELETE /{id}

  // --- 8. Product Management (NEW) ---
  static const String productListEndpoint = "/v1/app/products"; // GET
  static const String createProductEndpoint = "/v1/app/products"; // POST
  // Dynamic Base URL:
  static const String productBaseEndpoint =
      "/v1/app/products"; // GET, PUT, DELETE /{id}
  // Example: "$productBaseEndpoint/$id/status" for PUT status

  // 9. Appointment Management
  static const String appointmentListEndpoint = "/v1/app/appointments"; // GET
  // Dynamic Base URL:
  static const String appointmentBaseEndpoint =
      "/v1/app/appointments"; // GET /{id}

  // 10. Order Management
  static const String orderListEndpoint = "/v1/app/orders"; // GET
  // Dynamic Base URL:
  static const String orderBaseEndpoint = "/v1/app/orders"; // GET /{id}
  // Specific Actions:
  // "$orderBaseEndpoint/$id/status"
  // "$orderBaseEndpoint/$id/refund"
  // "$orderBaseEndpoint/$id/check-in"
  // "$orderBaseEndpoint/$id/check-out"
  // "$orderBaseEndpoint/$id/daily-record"
  // "$orderBaseEndpoint/$id/exception-report"

  // 11. Customer Management
  static const String customerListEndpoint = "/v1/app/customers"; // GET
  // Dynamic Base URL:
  static const String customerBaseEndpoint = "/v1/app/customers"; // GET /{id}
  static const String petDetailBaseEndpoint = "/v1/app/pets"; // GET /{id}

  // 12. Business Data Analysis
  static const String analyticsDashboard = "/v1/app/analytics/dashboard";
  static const String analyticsServiceDist =
      "/v1/app/analytics/service-distribution";
  static const String analyticsOrderReport = "/v1/app/analytics/order-report";
  static const String analyticsStaffPerf =
      "/v1/app/analytics/staff-performance";
  static const String analyticsTopServices = "/v1/app/analytics/top-services";
  static const String analyticsTrend = "/v1/app/analytics/trend-analysis";
  static const String analyticsRefundStats = "/v1/app/analytics/refund-stats";

  // 13. Financial Management
  static const String financeBase = "/v1/app/finance";
  static const String statementsEndpoint =
      "$financeBase/statements"; // GET, POST
  static const String withdrawalsEndpoint =
      "$financeBase/withdrawals"; // GET, POST
  static const String financeAccountEndpoint = "$financeBase/account"; // GET
  static const String refundRecordsEndpoint = "$financeBase/refunds";

  // 14. OSS File Upload
  static const String ossUploadEndpoint = "/v1/app/oss/upload";
  static const String ossUploadMultipleEndpoint = "/v1/app/oss/upload-multiple";
}
