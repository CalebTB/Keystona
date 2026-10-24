import 'package:flutter/material.dart';

import '../../models/project_photo.dart';
import '../../services/photo_grouping_service.dart';
import 'photo_timeline_row.dart';

/// The Timeline view: days, newest on top.
class PhotosTimelineView extends StatelessWidget {
  const PhotosTimelineView({
    super.key,
    required this.days,
    required this.onPhotoTap,
  });

  final List<PhotoDay> days;
  final ValueChanged<ProjectPhoto> onPhotoTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < days.length; i++)
          PhotoTimelineRow(
            key: ValueKey(days[i].date),
            day: days[i],
            last: i == days.length - 1,
            onPhotoTap: onPhotoTap,
          ),
      ],
    );
  }
}
