part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const SPLASH = _Paths.SPLASH;
  static const LOGIN = _Paths.LOGIN;
  static const SIGNUP = _Paths.SIGNUP;
  static const COMPANY_CODE = _Paths.COMPANY_CODE;
  static const BOTTOM_BAR = _Paths.BOTTOM_BAR;
  static const PDF_VIEW = _Paths.PDF_VIEW;
  static const CUSTOMER_Main_VIEW = _Paths.CUSTOMER_Main_VIEW;
  static const USER_MAIN_VIEW = _Paths.USER_MAIN_VIEW;
  static const JOB_WORK = _Paths.JOB_WORK;
  static const ADD_JOB_WORK = _Paths.ADD_JOB_WORK;
  static const RETURN_JOB_WORK = _Paths.RETURN_JOB_WORK;
  static const JOB_WORK_VERIFY = _Paths.JOB_WORK_VERIFY;
  static const EMPLOYEE_LIST = _Paths.EMPLOYEE_LIST;
  static const FACE_ENROLL = _Paths.FACE_ENROLL;
  static const PENDING_PURCHASE_RECEVIED_VERIFY = _Paths.PENDING_PURCHASE_RECEVIED_VERIFY;

}

abstract class _Paths {
  _Paths._();
  static const SPLASH = '/splash';
  static const LOGIN = '/login';
  static const SIGNUP = '/signup';
  static const COMPANY_CODE = '/company-code';
  static const BOTTOM_BAR = '/bottom-bar';
  static const PDF_VIEW = '/pdf-view';
  static const CUSTOMER_Main_VIEW = '/customerMainView';
  static const USER_MAIN_VIEW = '/USER_MAIN_VIEW';
  static const JOB_WORK = '/job-work';
  static const ADD_JOB_WORK = '/add-job-work';
  static const RETURN_JOB_WORK = '/return-job-work';
  static const JOB_WORK_VERIFY = '/job-work-verify';
  static const EMPLOYEE_LIST = '/employee-list';
  static const FACE_ENROLL = '/face-enroll';
  static const PENDING_PURCHASE_RECEVIED_VERIFY = '/pending-purchase-received-verify';

}
