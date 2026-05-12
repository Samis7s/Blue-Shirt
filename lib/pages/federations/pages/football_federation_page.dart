import 'package:flutter/widgets.dart';

import '../federation_data.dart';
import '../federation_detail_page.dart';
import '../standard_federation_sections.dart';

class FootballFederationPage extends StatelessWidget {
  const FootballFederationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final federation = federationById('football');

    return FederationDetailPage(
      federation: federation,
      showDefaultInfoCards: false,
      extraSectionsBuilder: (content) => standardFederationSections(
        federationId: federation.id,
        federationTitle: federation.title,
        sportName: federation.category,
        content: content,
        membershipAsset: 'assets/federations/football_memberships.png',
      ),
    );
  }
}
