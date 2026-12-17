import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../commons/all.dart';

class CommonScreen extends StatelessWidget {
  final Widget? body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final String? title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? titleWidget;
  final bool brandAppBar;
  final Color? scaffoldColor;
  final VoidCallback? onBack;
  final bool showBack;

  const CommonScreen({
    super.key,
    this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.actions,
    this.brandAppBar = false,
    this.scaffoldColor,
    this.onBack,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: scaffoldColor ?? AppColor.cream,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColor.navy,
          automaticallyImplyLeading: false,
          centerTitle: true,
          titleSpacing: 0,
          toolbarHeight: 60,
          shadowColor: AppColor.navy.withOpacity(0.45),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColor.navy, AppColor.navyLight],
              ),
            ),
          ),
          // Left: back button
          leadingWidth: 62,
          leading: showBack
              ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack ?? () => Get.back(),
            child: Container(
              margin: const EdgeInsets.only(left: 14, top: 10, bottom: 10),
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColor.gold.withOpacity(0.40)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          )
              : null,
          // Beech me sirf title — koi subtitle nahi
          title: titleWidget ??
              Text(
                title ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FontFamily.semiBold,
                  fontSize: FontSize.s18,
                  color: Colors.white,
                ),
              ),
          // Right: gold ring me Z logo
          actions: [
            if ((actions ?? []).isNotEmpty) ...actions!,
            const Gap(4),
          ],
          // Neeche gold line
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: Container(
              height: 3,
              decoration: const BoxDecoration(
                gradient: AppColor.goldGradient,
              ),
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.only(top: Platform.isIOS ? 0 : 8),
          child: body ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

