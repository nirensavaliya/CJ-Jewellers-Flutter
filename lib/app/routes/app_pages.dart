import 'package:get/get.dart';
import 'package:cj_jewellers/app/modules/job-work/views/add_job_work_view.dart';
import 'package:cj_jewellers/app/modules/job-work/views/job_work_verify_view.dart';
import 'package:cj_jewellers/app/modules/job-work/views/return_job_work_list_view.dart';

import '../modules/SignUp/bindings/signup_binding.dart';
import '../modules/SignUp/views/signup_view.dart';
import '../modules/company_code/bindings/company_code_binding.dart';
import '../modules/company_code/views/company_code_view.dart';
import '../modules/job-work/bindings/job_work_binding.dart';
import '../modules/job-work/bindings/job_work_return_binding.dart';
import '../modules/job-work/bindings/job_work_verify_binding.dart';
import '../modules/job-work/views/job_work_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/placeholders/home_placeholders.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.SIGNUP,
      page: () => const SignupView(),
      binding: SignupBinding(),
    ),
    GetPage(
      name: _Paths.COMPANY_CODE,
      page: () => const CompanyCodeView(),
      binding: CompanyCodeBinding(),
    ),
    GetPage(
      name: _Paths.BOTTOM_BAR,
      page: () => const AdminHomePlaceholder(),
    ),
    GetPage(
      name: _Paths.USER_MAIN_VIEW,
      page: () => const EmployeeHomePlaceholder(),
    ),
    GetPage(
      name: _Paths.CUSTOMER_Main_VIEW,
      page: () => const CustomerHomePlaceholder(),
    ),
    GetPage(
      name: _Paths.PDF_VIEW,
      page: () => const PdfViewPlaceholder(),
    ),
    GetPage(
      name: _Paths.JOB_WORK,
      page: () => const JobWorkView(),
      binding: JobWorkBinding(),
    ),
    GetPage(
      name: _Paths.ADD_JOB_WORK,
      page: () => const AddJobWorkView(),
      binding: JobWorkBinding(),
    ),
    GetPage(
      name: _Paths.JOB_WORK_VERIFY,
      page: () => const JobWorkVerifyView(),
      binding: JobWorkVerifyBinding(),
    ),
    GetPage(
      name: _Paths.RETURN_JOB_WORK,
      page: () => const ReturnJobWorkListView(),
      binding: JobWorkReturnBinding(),
    ),
  ];
}
