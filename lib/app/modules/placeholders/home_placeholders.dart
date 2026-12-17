import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../commons/font_family.dart';
import '../../commons/get_storage_data.dart';
import '../../routes/app_pages.dart';
import 'package:cj_jewellers/app/commons/app_color.dart';
import 'package:cj_jewellers/app/commons/cj_logo_mark.dart';
import 'package:cj_jewellers/app/modules/placeholders/controllers/admin_home_controller.dart';

import '../login/controllers/login_controller.dart';

class AdminHomePlaceholder extends GetView<AdminHomeController> {
  const AdminHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminHomeController>(
      builder: (c) {
        return Scaffold(
          backgroundColor: AppColor.cream,
          appBar: AppBar(
            backgroundColor: AppColor.navy,
            foregroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 64,
            leadingWidth: 56,
            leading: const Padding(
              padding: EdgeInsets.only(left: 10, top: 8, bottom: 8),
              child: CjLogoHome(size: 40, showSparkles: false),
            ),
            titleSpacing: 4,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CJ',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 10,
                    letterSpacing: 3,
                    color: AppColor.cream,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Admin Home',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            actions: [
              // IconButton(
              //   tooltip: 'Refresh',
              //   onPressed: () => c.loadDashboard(showLoader: false),
              //   icon: const Icon(
              //     Icons.refresh_rounded,
              //     color: AppColor.classicGoldLight,
              //   ),
              // ),
              // const FingerprintAction(),
              IconButton(
                tooltip: 'Logout',
                onPressed: _confirmLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppColor.classicGoldLight,
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: RefreshIndicator(
            color: AppColor.navy,
            onRefresh: () => c.loadDashboard(showLoader: false),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                if (c.errorMsg != null && !c.isLoading) ...[
                  _DashboardErrorBanner(
                    message: c.errorMsg!,
                    onRetry: () => c.loadDashboard(),
                  ),
                  const SizedBox(height: 16),
                ],
                _JobworkersBanner(
                  title: 'Jobworkers',
                  value: AdminHomeController.formatQty(c.stats.jobworkers),
                ),
                const SizedBox(height: 16),
                Text(
                  'Job Work Summary',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 16,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        icon: Icons.outbox_rounded,
                        qtyLabel: 'IssueQty',
                        amountLabel: 'IssueAmount',
                        qty: AdminHomeController.formatQty(c.stats.issueQty),
                        amount: AdminHomeController.formatAmount(
                          c.stats.issueAmount,
                        ),
                        accent: AppColor.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryCard(
                        icon: Icons.move_to_inbox_rounded,
                        qtyLabel: 'ReceivedQty',
                        amountLabel: 'ReceivedAmount',
                        qty: AdminHomeController.formatQty(c.stats.receivedQty),
                        amount: AdminHomeController.formatAmount(
                          c.stats.receivedAmount,
                        ),
                        accent: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _SummaryCard(
                  icon: Icons.pending_actions_rounded,
                  qtyLabel: 'PendingQty',
                  amountLabel: 'PendingAmount',
                  qty: AdminHomeController.formatQty(c.stats.pendingQty),
                  amount: AdminHomeController.formatAmount(
                    c.stats.pendingAmount,
                  ),
                  accent: Colors.orange.shade800,
                  wide: true,
                ),
                const SizedBox(height: 28),
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontFamily: FontFamily.semiBold,
                    fontSize: 16,
                    color: AppColor.navy,
                  ),
                ),
                const SizedBox(height: 14),
                _JobWorkActionCard(
                  title: 'Job Works',
                  subtitle: 'Create job works',
                  icon: Icons.work_rounded,
                  onTap: () => Get.toNamed(Routes.JOB_WORK),
                ),
                const SizedBox(height: 12),
                _JobWorkActionCard(
                  title: 'Job Work Return Verify',
                  subtitle: 'Verify returned box & pcs',
                  icon: Icons.verified_rounded,
                  onTap: () async {
                    await Get.toNamed(Routes.JOB_WORK_VERIFY);
                    if (context.mounted) {
                      c.loadDashboard(showLoader: false);
                    }
                  },
                ),
                const SizedBox(height: 12),
                _JobWorkActionCard(
                  title: 'Employees',
                  subtitle: 'List & face enrollment',
                  icon: Icons.groups_rounded,
                  onTap: () => Get.toNamed(Routes.EMPLOYEE_LIST),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DashboardErrorBanner extends StatelessWidget {
  const _DashboardErrorBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: Colors.red.shade800,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _JobworkersBanner extends StatelessWidget {
  const _JobworkersBanner({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.navy, AppColor.navyLight],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColor.classicGold.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColor.classicGoldLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: AppColor.classicGoldLight,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: FontFamily.bold,
                    fontSize: 28,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.qtyLabel,
    required this.amountLabel,
    required this.qty,
    required this.amount,
    required this.accent,
    this.wide = false,
  });

  final IconData icon;
  final String qtyLabel;
  final String amountLabel;
  final String qty;
  final String amount;
  final Color accent;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(height: 12),
          if (wide)
            Row(
              children: [
                Expanded(child: _metric(qtyLabel, qty)),
                const SizedBox(width: 12),
                Expanded(child: _metric(amountLabel, amount)),
              ],
            )
          else ...[
            _metric(qtyLabel, qty),
            const SizedBox(height: 10),
            _metric(amountLabel, amount),
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColor.cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.black.withOpacity(0.45),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: FontFamily.bold,
                fontSize: 16,
                color: AppColor.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobWorkActionCard extends StatelessWidget {
  const _JobWorkActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.pendingCount = 0,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.transparent,
            // color: AppColor.navyLight.withOpacity(0.85),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColor.classicGold.withOpacity(0.38),width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColor.classicGoldLight,
                  // gradient: AppColor.classicGoldGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppColor.classicNavy, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: FontFamily.semiBold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.black.withOpacity(0.60),
                      ),
                    ),
                  ],
                ),
              ),
              if (pendingCount > 0) ...[
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColor.classicGold,
                  child: Text(
                    '$pendingCount',
                    style: const TextStyle(fontSize: 11, color: AppColor.classicNavy),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.black.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmployeeHomePlaceholder extends StatelessWidget {
  const EmployeeHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return _HomeScaffold(
      title: 'Employee',
      subtitle: 'Your work, all in one place',
      actions: [
        _HomeAction(
          icon: Icons.keyboard_return_rounded,
          label: 'Job Work Return',
          caption: 'Return pending job works',
          onTap: () => Get.toNamed(Routes.RETURN_JOB_WORK),
        ),
      ],
    );
  }
}

class CustomerHomePlaceholder extends StatelessWidget {
  const CustomerHomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return _HomeScaffold(
      title: 'Customer',
      subtitle: 'Welcome back',
      actions: [
        _HomeAction(
          icon: Icons.keyboard_return_rounded,
          label: 'Job Work Return',
          caption: 'Return pending job works',
          onTap: () => Get.toNamed(Routes.RETURN_JOB_WORK),
        ),
      ],
    );
  }
}

class PdfViewPlaceholder extends StatelessWidget {
  const PdfViewPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>?;
    final url = args?['html']?.toString() ?? '';
    final fileName = args?['fileName']?.toString() ?? 'PDF';

    return Scaffold(
      appBar: AppBar(title: Text(fileName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          url.isEmpty ? 'No PDF URL provided' : url,
        ),
      ),
    );
  }
}

class _HomeAction {
  const _HomeAction({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;
}

class _HomeScaffold extends StatelessWidget {
  const _HomeScaffold({
    required this.title,
    required this.subtitle,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final List<_HomeAction> actions;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColor.navy,
        body: Column(
          children: [
            // ---------- Header ----------
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                22,
                media.padding.top + 18,
                22,
                34,
              ),
              decoration:  BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColor.navy, AppColor.navyLight],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -60,
                    right: -70,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColor.gold.withOpacity(0.25),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const CjLogoHome(size: 46, showSparkles: false),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CJ',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 3,
                                fontWeight: FontWeight.w600,
                                color: AppColor.gold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$title Home',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ---------- Body sheet ----------
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColor.cream,
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(30)),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                          children: [
                            if (actions.isNotEmpty) ...[
                               Text(
                                'Quick Actions',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.navy,
                                ),
                              ),
                              const SizedBox(height: 14),
                              for (final a in actions) ...[
                                _ActionCard(action: a),
                                const SizedBox(height: 12),
                              ],
                            ] else
                              const _EmptyState(),
                          ],
                        ),
                      ),

                      // Logout button
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          8,
                          20,
                          16 + media.padding.bottom,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _confirmLogout,
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            label: const Text(
                              'Logout',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade600,
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.red.shade200,
                              ),
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action});

  final _HomeAction action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: action.onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColor.navy.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: AppColor.navy.withOpacity(0.05),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient:  LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColor.dustyRose, AppColor.secondary],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColor.navy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      action.caption,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColor.navy.withOpacity(0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColor.navy.withOpacity(0.06),
            ),
            child: Icon(
              Icons.dashboard_customize_outlined,
              size: 36,
              color: AppColor.navy.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 16),
           Text(
            'Nothing here yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColor.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'New features will appear here soon.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

void _confirmLogout() {
  Get.dialog(
    AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title:  Text(
        'Logout',
        style: TextStyle(fontWeight: FontWeight.w700, color: AppColor.navy),
      ),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child:  Text('Cancel', style: TextStyle(color: AppColor.navy)),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            _logout();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.gold,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}

Future<void> _logout() async {
  await GetStorageData.removeData(GetStorageData.token);
  await GetStorageData.removeData(GetStorageData.role);
  await GetStorageData.removeData(GetStorageData.isOtpVerified);
  await GetStorageData.saveBoolean(GetStorageData.isCustomer, false);
  await GetStorageData.saveBoolean(GetStorageData.isEmployee, false);
  await GetStorageData.saveBoolean(GetStorageData.isAdmin, false);
  await GetStorageData.saveBoolean(GetStorageData.demoCustomer, false);
  GetStorageData.isFreshAppLaunch = false;

  final loginController = Get.isRegistered<LoginController>()
      ? Get.find<LoginController>()
      : null;

  loginController?.userNameController.clear();
  loginController?.passwordController.clear();
  loginController?.mobileNumberController.clear();
  Get.offAllNamed(Routes.LOGIN, arguments: {'isEmployee': true});
}