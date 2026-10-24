import 'package:flutter/material.dart';

import '../contractors_copy.dart';
import '../models/project_contractor.dart';
import '../presenters/projdoc_format.dart';
import 'contractor_paperwork_row.dart';
import 'projdoc_group_card.dart';

/// Insurance, license and the written contract. Insurance and license open
/// the editor; the contract opens the document, or Documents when missing.
class ContractorPaperworkCard extends StatelessWidget {
  const ContractorPaperworkCard({
    super.key,
    required this.contractor,
    required this.hasContract,
    required this.onEdit,
    required this.onContract,
    required this.onDocuments,
  });

  final ProjectContractor contractor;
  final bool hasContract;
  final VoidCallback onEdit;

  /// Opens the signed contract (when [ProjectContractor.linkedDocumentId]).
  final VoidCallback onContract;

  /// Opens the project's documents (to add the missing contract).
  final VoidCallback onDocuments;

  String _insuranceMeta(DateTime? until) {
    if (until == null) return ContractorsCopy.insuranceNone;
    final text = ProjdocFormat.monthYear(until);
    final expired = until.isBefore(ProjdocFormat.dayOf(DateTime.now()));
    return expired
        ? ContractorsCopy.insuranceExpired(text)
        : ContractorsCopy.insuranceOnFile(text);
  }

  @override
  Widget build(BuildContext context) {
    final checked = contractor.licenseCheckedOn;
    final until = contractor.insuranceExpiresOn;
    final expired =
        until != null && until.isBefore(ProjdocFormat.dayOf(DateTime.now()));
    return ProjdocGroupCard(
      children: [
        ContractorPaperworkRow(
          icon: Icons.shield_outlined,
          title: ContractorsCopy.insurance,
          meta: _insuranceMeta(until),
          attention: until == null || expired,
          onTap: onEdit,
        ),
        ContractorPaperworkRow(
          icon: Icons.verified_outlined,
          title: ContractorsCopy.license,
          meta: checked == null
              ? ContractorsCopy.licenseNone
              : ContractorsCopy.licenseChecked(ProjdocFormat.shortDate(checked)),
          onTap: onEdit,
        ),
        if (hasContract)
          ContractorPaperworkRow(
            icon: Icons.description_outlined,
            title: ContractorsCopy.contractOnFile,
            meta: ContractorsCopy.contractOnFileMeta,
            onTap: contractor.linkedDocumentId == null
                ? onDocuments
                : onContract,
          )
        else
          ContractorPaperworkRow(
            icon: Icons.description_outlined,
            title: ContractorsCopy.noContract,
            meta: ContractorsCopy.noContractMeta,
            attention: true,
            onTap: onDocuments,
          ),
      ],
    );
  }
}
