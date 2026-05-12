import 'package:flutter/widgets.dart';

import '../federation_data.dart';
import '../federation_detail_page.dart';
import '../standard_federation_sections.dart';

class BasketballFederationPage extends StatelessWidget {
  const BasketballFederationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final federation = federationById('basketball');

    return FederationDetailPage(
      federation: federation,
      showDefaultInfoCards: false,
      extraSectionsBuilder: (content) => standardFederationSections(
        federationId: federation.id,
        federationTitle: federation.title,
        sportName: federation.category,
        content: content,
      ),
    );
  }
}
