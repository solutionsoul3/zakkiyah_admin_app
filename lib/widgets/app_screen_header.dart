import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zakkiyah_admin_app/constants/images/images.dart';
import 'package:zakkiyah_admin_app/services/voice_service.dart';
import 'package:zakkiyah_admin_app/widgets/menu_drawer_button.dart';

class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    required this.titleContent,
    this.topBarHeight = 64,
    this.topBarPadding = const EdgeInsets.symmetric(horizontal: 12),
    this.greetingText = 'Good Morning Zakkiyah!',
    this.enableBackArrow = true,
    this.onSoundIconTap,
    this.forceShowSoundIcon = false,
    this.forceActiveSoundIcon = false,
  });

  final Widget titleContent;
  final double topBarHeight;
  final EdgeInsetsGeometry topBarPadding;
  final String greetingText;
  final bool enableBackArrow;
  final Future<void> Function()? onSoundIconTap;
  final bool forceShowSoundIcon;
  final bool forceActiveSoundIcon;

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.of(context).canPop();
    return Column(
      children: <Widget>[
        Container(
          height: topBarHeight.h,
          color: Colors.black,
          padding: topBarPadding,
          child: Row(
            children: <Widget>[
              if (enableBackArrow && canPop)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: Colors.white,
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              Expanded(
                child: IconTheme(
                  data: const IconThemeData(color: Colors.white),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: Colors.white),
                    child: titleContent,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              const MenuDrawerButton(),
            ],
          ),
        ),
        Container(
          height: 80.h,
          color: const Color(0xFF63CCF8),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 24.r,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: Image.asset(
                    AppImages.homeAvatar,
                    width: 64.w,
                    height: 64.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.person, size: 16.w, color: Colors.blueGrey),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(greetingText, style: TextStyle(fontSize: 18.sp, color: Colors.black)),
              const Spacer(),
              ValueListenableBuilder<bool>(
                valueListenable: VoiceService.instance.showSoundIconNotifier,
                builder: (_, bool showSoundIcon, __) {
                  if (!showSoundIcon && !forceShowSoundIcon) {
                    return const SizedBox.shrink();
                  }
                  return ValueListenableBuilder<bool>(
                    valueListenable: VoiceService.instance.isMutedNotifier,
                    builder: (_, bool isMuted, __) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          InkWell(
                            borderRadius: BorderRadius.circular(20.r),
                            onTap: () async {
                              if (onSoundIconTap != null) {
                                await onSoundIconTap!();
                                return;
                              }
                              await VoiceService.instance.toggleMute();
                            },
                            child: Icon(
                              (isMuted && !forceActiveSoundIcon)
                                  ? Icons.volume_off_outlined
                                  : Icons.volume_up_outlined,
                              size: 30.w,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 8.w),
                        ],
                      );
                    },
                  );
                },
              ),
              Icon(Icons.help_outline, size: 30.w, color: Colors.black),
            ],
          ),
        ),
      ],
    );
  }
}
