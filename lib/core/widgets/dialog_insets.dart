import 'package:flutter/widgets.dart';

/// Space around a dialog: the Material 40 px at the sides and 24 px above and
/// below, only 8 px above and below in a short window (landscape with the
/// keyboard open, split screen) so the buttons still fit.
EdgeInsets dialogInsetPadding(BuildContext context) {
  final free = MediaQuery.sizeOf(context).height -
      MediaQuery.viewInsetsOf(context).bottom -
      MediaQuery.paddingOf(context).vertical;
  return EdgeInsets.symmetric(horizontal: 40, vertical: free < 200 ? 8 : 24);
}
