import 'package:flutter/material.dart';

import 'committees/committee_data.dart';
import 'committees/committee_detail_page.dart';

class ParalympicCommitteePage extends StatelessWidget {
  const ParalympicCommitteePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommitteeDetailPage(
      committee: committeeById('paralympic_committee'),
    );
  }
}
