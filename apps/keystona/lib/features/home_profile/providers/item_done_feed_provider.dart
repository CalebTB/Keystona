import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/item_completion.dart';
import '../models/item_done_feed.dart';
import '../models/item_ref.dart';
import '../models/item_service_entry.dart';
import 'item_data_providers.dart';
import 'item_service_log_provider.dart';

part 'item_done_feed_provider.g.dart';

/// The Done tab: finished tasks and service-log entries as one list.
///
/// Watches both sources, so a log edit made from the sheet shows at once
/// (the log notifier is optimistic).
@riverpod
ItemDoneFeedState itemDoneFeed(Ref ref, ItemRef item) => combineDoneSources(
  ref.watch(itemCompletionsProvider(item)),
  ref.watch(itemServiceLogProvider(item)),
);

/// Pure: the feed state for the two sources' async states.
ItemDoneFeedState combineDoneSources(
  AsyncValue<List<ItemCompletion>> tasks,
  AsyncValue<List<ItemServiceEntry>> log,
) {
  final tasksFailed = tasks.hasError && !tasks.hasValue;
  final logFailed = log.hasError && !log.hasValue;
  final loading =
      (!tasks.hasValue && !tasksFailed) || (!log.hasValue && !logFailed);
  return ItemDoneFeedState(
    rows: ItemDoneFeed.merge(tasks.value ?? const [], log.value ?? const []),
    loading: loading,
    tasksFailed: tasksFailed,
    logFailed: logFailed,
  );
}
