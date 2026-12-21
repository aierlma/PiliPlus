import 'dart:async';

import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/common/widgets/modal_bottom_sheet_layout.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/sliver/sliver_pinned_header.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/dynamic/dyn_mention/group.dart';
import 'package:PiliPlus/models_new/dynamic/dyn_mention/item.dart';
import 'package:PiliPlus/pages/dynamics_mention/controller.dart';
import 'package:PiliPlus/pages/dynamics_mention/widgets/item.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class DynMentionPanel extends StatefulWidget {
  const DynMentionPanel({
    super.key,
    this.scrollController,
    this.onCachePos,
    this.top,
  });

  final ScrollController? scrollController;
  final ValueChanged<double>? onCachePos;
  final MentionItem? top;

  static Future<Object? /* ListOr<MentionItem> */> onDynMention(
    BuildContext context, {
    double offset = 0,
    ValueChanged<double>? onCachePos,
    MentionItem? top,
  }) {
    return showModalBottomSheet(
      context: Get.context!,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(),
      builder: (context) => ModalBottomSheetLayout.width(
        child: DraggableScrollableSheet(
          expand: false,
          snap: true,
          minChildSize: 0,
          maxChildSize: 1,
          initialChildSize: offset == 0 ? 0.65 : 1,
          initialScrollOffset: offset,
          snapSizes: const [0.65],
          builder: (context, scrollController) => DynMentionPanel(
            scrollController: scrollController,
            onCachePos: onCachePos,
            top: top,
          ),
        ),
      ),
    );
  }

  @override
  State<DynMentionPanel> createState() => _DynMentionPanelState();
}

class _DynMentionPanelState extends State<DynMentionPanel> {
  final _controller = Get.put(DynMentionController());

  @override
  void initState() {
    super.initState();
    if (_controller.loadingState.value is Error) {
      _controller.onReload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = MediaQuery.paddingOf(context).bottom;
    return Column(
      children: [
        SizedBox(
          height: 35,
          child: Center(
            child: Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline,
                borderRadius: const BorderRadius.all(Radius.circular(3)),
              ),
            ),
          ),
        ),
        Expanded(
          child: ScaffoldLayout(
            body: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollEndNotification) {
                  widget.onCachePos?.call(notification.metrics.pixels);
                }
                return false;
              },
              child: CustomScrollView(
                controller: widget.scrollController,
                slivers: [
                  Obx(
                    () => _buildBody(theme, _controller.loadingState.value),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: padding + 100)),
                ],
              ),
            ),
            fab: Obx(() {
              return Padding(
                padding: .only(
                  right: kFloatingActionButtonMargin,
                  bottom: kFloatingActionButtonMargin + padding,
                ),
                child: ViewInsetsSafeArea(
                  child: AnimatedSlide(
                    offset: _controller.showBtn.value
                        ? .zero
                        : const Offset(0, 3),
                    duration: const Duration(milliseconds: 120),
                    child: FloatingActionButton(
                      onPressed: () {
                        if (_controller.mentionList.isNullOrEmpty) {
                          _controller.showBtn.value = false;
                          return;
                        }
                        Get.back(result: _controller.mentionList);
                        _controller.showBtn.value = false;
                      },
                      child: const Icon(Icons.check),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(
    ThemeData theme,
    LoadingState<List<MentionGroup>?> loadingState,
  ) {
    return switch (loadingState) {
      Loading() => const SliverPadding(
        padding: EdgeInsets.only(top: 8),
        sliver: linearLoading,
      ),
      Success<List<MentionGroup>?>(:final response) =>
        response != null && response.isNotEmpty
            ? SliverMainAxisGroup(
                slivers: [
                    if (widget.top case final top?)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const .only(top: 5),
                          child: DynMentionItem(
                            item: top,
                            onTap: () => Get.back(result: top),
                          ),
                        ),
                      ),
                  ...response.map((group) {
                    if (group.items.isNullOrEmpty) {
                      return const SliverToBoxAdapter();
                    }
                    return SliverMainAxisGroup(
                      slivers: [
                        SliverPinnedHeader(
                          backgroundColor:
                              theme.bottomSheetTheme.backgroundColor,
                          child: Padding(
                            padding: const .symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Text(group.groupName!),
                          ),
                        ),
                        SliverList.builder(
                          itemCount: group.items!.length,
                          itemBuilder: (context, index) {
                            final item = group.items![index];
                            return DynMentionItem(
                              item: item,
                              onTap: () => Get.back(result: item),
                              onCheck: (value) =>
                                  _controller.onCheck(value, item),
                            );
                          },
                        ),
                      ],
                    );
                  }),
                ],
              )
            : HttpError(onReload: _controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: _controller.onReload,
      ),
    };
  }
}
