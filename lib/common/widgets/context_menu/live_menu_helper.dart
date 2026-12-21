part of 'package:PiliPlus/pages/live_room/superchat/superchat_card.dart';

Widget scMenuBuilder(
  BuildContext context,
  SelectableRegionState state,
) {
  final buttonItems = state.contextMenuButtonItems;
  if (state.isUncollapsed) {
    buttonItems.insertOrAdd(
      3,
      ContextMenuButtonItem(
        label: '视频',
        onPressed: () {
          state.onMenuPressed(
            (text) => PiliScheme.videoPush(null, text),
          );
        },
      ),
    );
  }
  return AdaptiveTextSelectionToolbar.buttonItems(
    buttonItems: buttonItems,
    anchors: state.contextMenuAnchors,
  );
}
