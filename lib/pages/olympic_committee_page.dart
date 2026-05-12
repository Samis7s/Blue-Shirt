import 'package:flutter/material.dart';

import 'committees/committee_data.dart';
import 'committees/committee_detail_page.dart';

class OlympicCommitteePage extends StatelessWidget {
  const OlympicCommitteePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommitteeDetailPage(committee: committeeById('olympic_committee'));
  }
}
