import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart'
    show ProductPhoto;
import '../controller/learning_controller.dart';
import '../model/learning.dart';
import 'widgets/youtube_player.dart';

class LearningVideoView extends GetView<LearningController> {
  const LearningVideoView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    key: const PageStorageKey('learning-video'),
    padding: const EdgeInsets.all(12),
    children: [
      const HomeText(
        'ড্রপশিপিং, পণ্য প্রচার এবং অনলাইন বিক্রি সম্পর্কে শিখুন।',
      ),
      const SizedBox(height: 12),
      AuthOutlineButton(
        label: 'ResellerBrain YouTube চ্যানেল',
        icon: Icons.smart_display_outlined,
        color: AppColors.redTextColor,
        onTap: controller.openChannel,
      ),
      const SizedBox(height: 14),
      for (final video in learningVideos) _video(video),
    ],
  );

  Widget _video(LearningVideo video) => HomeCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Obx(
              () => controller.playing.value == video.id
                  ? YouTubePlayer(video.id, key: ValueKey(video.id))
                  : _Cover(video, onTap: () => controller.play(video)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                video.title,
                style: TextStyle(
                  color: AppColors.homeTextColor1,
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              HomeSmallButton(
                'YouTube-এ দেখুন',
                onTap: () => controller.openOnYouTube(video),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Cover extends StatelessWidget {
  const _Cover(this.video, {required this.onTap});

  final LearningVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'ভিডিও চালান: ${video.title}',
    child: Stack(
      fit: StackFit.expand,
      children: [
        ProductPhoto(
          'https://i.ytimg.com/vi/${video.id}/hqdefault.jpg',
          width: 400,
        ),
        Material(
          color: Colors.black26,
          child: InkWell(
            onTap: onTap,
            child: const Icon(
              Icons.play_circle_fill_rounded,
              size: 62,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}
