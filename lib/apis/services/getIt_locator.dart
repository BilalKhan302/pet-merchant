import 'package:get_it/get_it.dart';
import 'package:petmerchant/apis/analyticsApis/merchant_analytics_apis.dart';
import 'package:petmerchant/apis/appointmentApis/merchant_appointment_apis.dart';
import 'package:petmerchant/apis/authApis/merchant_auth_Apis.dart';
import 'package:petmerchant/apis/authApis/merchant_profile_apis.dart';
import 'package:petmerchant/apis/authApis/merchant_real_authentication_apis.dart';
import 'package:petmerchant/apis/boardingRecordApis/boarding_record_apis.dart';
import 'package:petmerchant/apis/customerAPis/merchant_customer_apis.dart';
import 'package:petmerchant/apis/employeeAPis/merchant_employee_apis.dart';
import 'package:petmerchant/apis/financialStatementApis/merchant_financial_statement_apis.dart';
import 'package:petmerchant/apis/orderApis/merchant_order_apis.dart';
import 'package:petmerchant/apis/productApis/merchant_product_apis.dart';
import 'package:petmerchant/apis/services/api_service.dart';
import 'package:petmerchant/apis/servicesApis/merchant_services_apis.dart';
import 'package:petmerchant/apis/shopApis/merchant_shop_apis.dart';
import 'package:petmerchant/apis/mediaUploadApis/oss_upload_apis.dart';
import 'secureStorageServices.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<ApiService>(() => ApiService());
  getIt.registerLazySingleton<StorageService>(() => StorageService());
  //auth apis
  getIt.registerLazySingleton<MerchantAuthRepository>(
    () => MerchantAuthRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //profile apis
  getIt.registerLazySingleton<MerchantProfileRepository>(
    () =>
        MerchantProfileRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //shop apis
  getIt.registerLazySingleton<MerchantShopRepository>(
    () => MerchantShopRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //verification apis
  getIt.registerLazySingleton<MerchantVerificationRepository>(
    () => MerchantVerificationRepository(
      getIt<ApiService>(),
      getIt<StorageService>(),
    ),
  );
  //service apis
  getIt.registerLazySingleton<MerchantServiceRepository>(
    () =>
        MerchantServiceRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //employee apis
  getIt.registerLazySingleton<MerchantStaffRepository>(
    () => MerchantStaffRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //appointment apis
  getIt.registerLazySingleton<MerchantAppointmentRepository>(
    () => MerchantAppointmentRepository(
      getIt<ApiService>(),
      getIt<StorageService>(),
    ),
  );
  //order apis
  getIt.registerLazySingleton<MerchantOrderRepository>(
    () => MerchantOrderRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //boarding apis
  getIt.registerLazySingleton<MerchantBoardingRepository>(
    () => MerchantBoardingRepository(
      getIt<ApiService>(),
      getIt<StorageService>(),
    ),
  );
  //customer apis
  getIt.registerLazySingleton<MerchantCustomerRepository>(
    () => MerchantCustomerRepository(
      getIt<ApiService>(),
      getIt<StorageService>(),
    ),
  );
  //analytics apis
  getIt.registerLazySingleton<MerchantAnalyticsRepository>(
    () => MerchantAnalyticsRepository(
      getIt<ApiService>(),
      getIt<StorageService>(),
    ),
  );
  //finance apis
  getIt.registerLazySingleton<MerchantFinanceRepository>(
    () =>
        MerchantFinanceRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //product apis
  getIt.registerLazySingleton<MerchantProductRepository>(
    () =>
        MerchantProductRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
  //oss apis
  getIt.registerLazySingleton<OssRepository>(
    () => OssRepository(getIt<ApiService>(), getIt<StorageService>()),
  );
}
