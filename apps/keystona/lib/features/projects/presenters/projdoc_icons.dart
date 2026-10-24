import 'package:flutter/material.dart';

/// The icon of a document by its project link type.
abstract final class ProjdocIcons {
  static IconData forLinkType(String linkType) => switch (linkType) {
        'receipt' => Icons.receipt_long_outlined,
        'permit' => Icons.assignment_turned_in_outlined,
        'contract' => Icons.description_outlined,
        'warranty' => Icons.verified_user_outlined,
        'invoice' => Icons.request_quote_outlined,
        _ => Icons.insert_drive_file_outlined,
      };
}
