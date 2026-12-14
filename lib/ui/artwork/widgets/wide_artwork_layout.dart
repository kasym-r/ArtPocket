import 'package:material_ui/material_ui.dart';

/// The artwork page on a wide screen: the image on the left stays in place,
/// the text on the right scrolls.
class WideArtworkLayout extends StatelessWidget {
  const WideArtworkLayout({
    required this.image,
    required this.details,
    super.key,
  });

  final Widget image;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // The right edge of the image is not the edge of the screen, so
          // its buttons need no safe area there.
          child: MediaQuery.removePadding(
            context: context,
            removeRight: true,
            child: image,
          ),
        ),
        Expanded(child: SafeArea(left: false, bottom: false, child: details)),
      ],
    );
  }
}
