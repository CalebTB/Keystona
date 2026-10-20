import 'lifespan/lifespan_reading.dart';

/// Words for a system whose age is estimated from the property's year built
/// (it has no install date). All of this copy is invented: the kit does not
/// draw an estimated state.
abstract final class HomeYearBuiltCopy {
  /// Before an age in a callout or timeline line: "EST. 20 YRS".
  static const String agePrefix = 'EST. ';

  /// Row footnote with nothing else to say; also under a compact row name.
  static const String rowNote = 'ESTIMATED FROM YEAR BUILT';

  /// Added after a row footnote that already says something.
  static const String rowTag = 'ESTIMATED';

  /// Detail card start line: "ESTIMATED FROM YEAR BUILT 1998".
  static String startLabel(int year) => 'ESTIMATED FROM YEAR BUILT $year';

  /// Opens the card sentence.
  static const String bodyLead =
      'Estimated from the year your home was built. ';

  /// Timeline meta head: "BUILT 1998 · ESTIMATE".
  static String timelineHead(int year) => 'BUILT $year · ESTIMATE';

  /// The age as shown in callouts and the timeline: "EST. 5½ YRS" when
  /// estimated, else "5½ YRS". Empty when there is no age.
  static String age(LifespanReading r) {
    final label = r.ageLabel.toUpperCase();
    return label.isEmpty || !r.isEstimated ? label : '$agePrefix$label';
  }
}
