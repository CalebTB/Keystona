/// Text printed inside the report PDF. Kit text where drawn; the rest is
/// invented (listed in the Track B report).
abstract final class ReportPdfCopy {
  static const String worthKnowing = 'WORTH KNOWING';
  static const String statProof = 'Record complete';
  static const String statOnTime = 'Maintenance tasks done on time';
  static const String statWarranties = 'Warranties still active';
  static String statProofSub(int n) =>
      'Record complete · $n ${n == 1 ? 'entry has' : 'entries have'} proof';
  static String statImprovements(int n, bool money) => money
      ? '$n ${n == 1 ? 'improvement' : 'improvements'}'
      : (n == 1 ? 'Improvement finished' : 'Improvements finished');
  static String endOfLife(String name) =>
      '$name is at the end of its expected life';
  static String pastLife(String name) => '$name is past its expected life';
  static String worthSub(int? year, String? cost) {
    final installed = year == null ? '' : 'Installed $year. ';
    final plan = cost == null
        ? 'Plan on replacing it soon.'
        : 'Plan on replacing it soon (about $cost).';
    return '$installed$plan';
  }

  static const String coverNote =
      'Prepared by the owner using Keystona. Not a home inspection.';
  static String verifyNote(String codeLabel, String host) =>
      'Check this report: $codeLabel at $host.';
  static String updatedOn(String date) => 'Updated $date';

  static const String systemsTitle = 'Systems & upkeep';
  static const String colSystem = 'SYSTEM';
  static const String colLife = 'LIFE USED';
  static const String colUpkeep = 'UPKEEP';
  static const String colWarranty = 'WARRANTY';
  static const String comingUp = 'COMING UP · NEXT 5 YEARS';
  static const String nothingOnRecord = 'Nothing on record yet';
  static String servedEvery(String season, int n) =>
      'Serviced every $season · $n×';
  static String servedTimes(int n) => 'Serviced $n×';
  static String servedOn(String date) => 'Serviced $date';
  static String warrantyTo(int year) => 'Warranty to $year';
  static String appliancesName(int n) => 'Appliances · $n';
  static String appliancesSub(double? avg) => avg == null
      ? 'Household appliances'
      : 'Avg. ${avg.toStringAsFixed(0)} years old';
  static String appliancesWarranty(int n) => '$n under warranty';
  static String replace(String name) => 'Replace the $name';
  static String about(String cost) => 'about $cost';
  static String entriesNote(int n) =>
      '$n maintenance entries are summed up above.';

  static const String improvementsTitle = 'Improvements';
  static const String improvementsNote =
      'Receipts and photos for these projects stay in the owner’s Keystona records.';
  static const String before = 'BEFORE';
  static const String after = 'AFTER';
  static const String ownerReportedUpper = 'OWNER-REPORTED';
  static String documentedOf(int done, int total) =>
      '$done OF $total DOCUMENTED';
  static String inProgress(int done, int total) =>
      'IN PROGRESS · $done OF $total STEPS DONE';
  static const String permitOnFile = 'permit on file';
  static const String warrantyOnFile = 'warranty on file';
  static const String ownerDid = 'owner did the work';
  static String duration(int days) => '$days ${days == 1 ? 'day' : 'days'}';

  static const String logTitle = 'Maintenance log';
  static const String colDate = 'DATE';
  static const String colEntry = 'ENTRY';
  static const String colProvider = 'WHO';
  static const String colCost = 'COST';

  static const String belongingsTitle = 'Belongings & photos';
  static const String emergencyTitle = 'Emergency info';
  static const String shutoffs = 'SHUTOFFS';
  static const String contacts = 'CONTACTS';
  static const String insurance = 'INSURANCE';
  static String policy(String masked) => 'Policy $masked';

  static const String documentsTitle = 'DOCUMENTS ON FILE';
}
