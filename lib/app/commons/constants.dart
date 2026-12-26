import '../modules/bottom_bar/model/customer_model.dart';
import '../modules/bottom_bar/model/get_branch_list_model.dart';
import '../modules/bottom_bar/model/get_gst_model.dart';
import '../modules/bottom_bar/model/get_item_list.dart';

class Constants {
  static String baseUrl = 'https://cjjwellerswebapis.azurewebsites.net/api/';
  static String apiKey = '';

  static String sendOTP = 'User/SendOTP';
  static String IsUserIsAdmin = 'User/IsUserIsAdmin';
  static String CustomerSignup = 'User/CustomerSignup';
  static String getCustomerList = 'Master/GetCustomerList';
  static String getGstTaxList = 'Master/GetGstTaxList';
  static String getItemList = 'Master/GetItemList';
  static String getBranchList = 'Master/GetBranchList';
  static String getUserPermissions = 'Master/GetUserPermissions';
  static String login = 'https://cjjwellerswebapis.azurewebsites.net/api/User/UserLogin';
  static String YYYY_MM_DD_HH_MM_SS_24 = 'yyyy-MM-dd HH:mm:ss';
  static String nextOrderNo = 'SaleOrder/NextOrderNo';
  static String jobWorkerLogin = 'JwellersJobwork/JobworkerLogin';

  /// NextOrderNo API ke peeche pass hone wala Job Work ka type.
  /// URL me ye apne aap 'Job%20Work' ban jata hai, jaise
  /// 'Bill of Supply' ka 'Bill%20of%20Supply' banta hai.
  static String jobWorkOrderType = 'Job Work';

  static String getJobworkerList = 'JwellersJobwork/GetJobworkerList';
  // static String getJobworkCategoryList =
  //     'JwellersJobwork/GetJobworkCategoryList';
  static String purchaseReceivedForJobworkList =
      'JwellersJobwork/PurchaseReceivedForJobworkList';
  static String issueNextSerialNo = 'JwellersJobwork/IssueNextSerialNo';
  static String issueList = 'JwellersJobwork/IssueList';
  static String saveJobworkIssue = 'JwellersJobwork/SaveJobworkIssue';
  static String issueData = 'JwellersJobwork/IssueData';
  static String updateJobworkIssue = 'JwellersJobwork/UpdateJobworkIssue';
  static String deleteJobworkIssue = 'JwellersJobwork/DeleteJobworkIssue';

  static String returnList = 'JwellersJobwork/ReturnList';
  static String returnNextSerialNo = 'JwellersJobwork/ReturnNextSerialNo';
  static String saveJobworkReturn = 'JwellersJobwork/SaveJobworkReturn';
  static String returnData = 'JwellersJobwork/ReturnData';
  static String updateJobworkReturn = 'JwellersJobwork/UpdateJobworkReturn';
  static String deleteJobworkReturn = 'JwellersJobwork/DeleteJobworkReturn';
  static String issuePendingList = 'JwellersJobwork/IssuePendingList';

  static String pendingVerificationList =
      'JwellersJobwork/PendingVerificationList';
  static String verifiedReturnList = 'JwellersJobwork/VerifiedReturnList';
  static String changeVerificationStatus = 'JwellersJobwork/ChangeVerificationStatus';

  static String dashboardElements = 'Dashboard/DashboardElements';

  static String getEmployeeFaceBiometricList =
      'User/GetEmployeeFaceBiometricList';
  static String registerEmployeeFace = 'User/RegisterEmployeeFace';
  static String deleteEmployeeFace = 'User/DeleteEmployeeFace';

  static String pendingPurchaseReceivedVerificationList = 'JwellersJobwork/PendingPurchaseReceivedVerificationList';
  static String savePurchaseReceivedVerify = 'JwellersJobwork/PurchaseReceivedVerify';

  static List<CustomerData> customerList = [];
  static List<GetGstData> gstList = [];
  static List<ItemData> itemList = [];
  static List<ItemData> categoryWiseItemList = [];
  static List<BranchData> branchList = [];
  static bool isAddAllowed = false;
}

List<ItemData> filteredItems = [];
List<CustomerData> filteredCustomer = [];
List<GetGstData> filteredGst = [];
List<BranchData> filteredBranch = [];
