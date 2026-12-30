import 'package:get/get.dart';

import '../../../../common/site_links.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../model/learning.dart';

/// Learning Video, General Questions and Sales Guideline.
class LearningController extends GetxController {
  LearningController(this.root);

  final RootDropshipperController root;

  /// The video that plays in the page. One at a time.
  final playing = RxnString();

  /// The question whose answer is shown.
  final openQuestion = RxnInt();

  final _counted = <String>{};

  List<Faq> get questions => root.inBangla.value ? faqBangla : faqEnglish;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, (path) {
      if (path != DropshipperPaths.learningVideo) playing.value = null;
    });
  }

  void play(LearningVideo video) {
    playing.value = video.id;
    if (_counted.add(video.id)) {
      root.tracker.track('learning.video_play', value: video.id);
    }
  }

  void openOnYouTube(LearningVideo video) {
    playing.value = null;
    root.tracker.track('learning.video_play', value: '${video.id} (YouTube)');
    SiteLinks.open(Uri.https('www.youtube.com', '/watch', {'v': video.id}));
  }

  void openChannel() => SiteLinks.open(Uri.parse(SiteLinks.youtube));

  void toggleQuestion(int index) =>
      openQuestion.value = openQuestion.value == index ? null : index;
}
