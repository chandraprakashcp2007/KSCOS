class KscosStorySection {
  const KscosStorySection({
    required this.title,
    required this.narration,
    required this.summary,
  });

  final String title;
  final List<String> narration;
  final String summary;
}

class KscosProjectStory {
  const KscosProjectStory._();

  static const creator = 'Chandra Prakash';
  static const institution = 'KIOT, Salem';
  static const department = 'Electronics and Computer Engineering';
  static const portfolioUrl = 'https://protfolio-eight-mauve.vercel.app/';
  static const githubUrl = 'https://github.com/chandraprakashcp2007';
  static const projectUrl = 'https://github.com/chandraprakashcp2007/KSCOS';

  static const shops = <String>[
    'Main Food Court',
    'B-Block Food Court',
    'Fresh Juice & Shake Bar',
    'Xerox & Digital Printing',
    'KIOT Central Stationery',
  ];

  static const timeline = <(String, String, String)>[
    (
      '26 Nov 2026',
      'Repository baseline',
      'The available Git history contains one baseline commit dated 26 November 2026. Its message says it predates the KSCOS transformation, so it is not evidence of the project start.',
    ),
    (
      '27 Nov 2026',
      'First dated KSCOS artifact',
      'The current working tree contains a campus schema migration named 20261127_kscos_schema.sql. Its filename dates the artifact, but does not establish when the project began.',
    ),
    (
      '29 Nov 2026',
      'Order integrity work recorded',
      'The progress log records shop-scoped order queues, retry idempotency, and safer student order tracking. Database behavior was not live-verified.',
    ),
    (
      '30 Nov 2026',
      'Accounts, campus discovery, and voice',
      'Progress records cover account and profile work, portfolio links, catalog search, and the first speech-to-text and text-to-speech assistant. Voice was recorded for English, Tamil, and Tanglish through device providers.',
    ),
    (
      '1 Dec 2026',
      'Tracking and operational workflows',
      'The log records pickup lifecycle work, QR passes, notifications, owner reporting, inventory, and continued Xerox and delivery workflows. Backend migrations remained unverified.',
    ),
    (
      '2 Dec 2026',
      'Reliability and student demo access',
      'Recorded work includes shop-isolation fixes, checkout coupon integrity, admin identity tools, inventory and delivery hardening, and an opt-in local student demo. The demo never creates real orders or payments.',
    ),
  ];

  static const sections = <KscosStorySection>[
    KscosStorySection(
      title: 'An idea for campus life',
      summary: 'The person, place, and purpose behind KSCOS.',
      narration: [
        'Every meaningful project begins with an idea.',
        'For Chandra Prakash, a B.E. student in Electronics and Computer Engineering at KIOT, Salem, that idea became KSCOS, the KIOT Campus Super App.',
        'Campus life involves more than attending classes.',
        'Students need meals, refreshments, printing, stationery, and convenient access to everyday campus services.',
        'KSCOS brings these experiences together in one campus-focused application, with the goal of making common tasks easier to discover and manage.',
        'Its visual identity uses a premium black-and-gold palette and the tagline Enjoy Your Food.',
      ],
    ),
    KscosStorySection(
      title: 'A documented development journey',
      summary: 'A cautious timeline reconstructed from local records.',
      narration: [
        'The original KSCOS project start date could not be verified from the available development records, so an exact development duration cannot be calculated.',
        'The available Git history has a single commit dated November twenty-sixth, twenty twenty-six, whose message identifies it as a baseline before the KSCOS transformation.',
        'The earliest KSCOS-specific dated artifact currently present is a campus schema migration named for November twenty-seventh, twenty twenty-six.',
        'A migration filename is not proof of the day the project began.',
        'The first dated implementation checkpoint in the available progress log records order integrity and shop-specific access work on November twenty-ninth.',
        'On November thirtieth, records describe account and profile work, campus catalog search, portfolio links, and an early voice assistant using device speech services.',
        'A progress entry reports a successful local debug APK build on November twenty-ninth, though the available records do not establish that it was the first APK.',
        'December first entries document pickup tracking, QR passes, notifications, and continued owner, inventory, Xerox, and delivery work.',
        'December second entries record further shop isolation and checkout safeguards, administrative identity workflows, and a clearly separated local student demo. The demo checkpoint reports two hundred seventy-five passing Flutter tests and a successful debug build; these are local checks, not live backend verification.',
        'The records also show repeated successful local debug builds, but do not establish the date of the first KSCOS APK.',
      ],
    ),
    KscosStorySection(
      title: 'Five campus services',
      summary: 'One app shell with five distinct shop identities.',
      narration: [
        'KSCOS brings five campus services into one application.',
        'Students can browse the Main Food Court and the B-Block Food Court, explore the Fresh Juice and Shake Bar, find KIOT Central Stationery, and use Xerox and Digital Printing workflows.',
        'The student app includes shop discovery, shop-scoped catalog browsing, search, a persistent single-shop cart, checkout, and order history and tracking screens.',
        'Catalog prices and order status are only authoritative when returned by the configured backend.',
        'An opt-in student demo can explore local sample catalogs and a separate local cart.',
        'Demo checkout creates a simulated unpaid order that is not sent to a shop or payment provider.',
        'Xerox includes document selection and validation, job workflows, and history screens; live storage and backend access still depend on server configuration.',
      ],
    ),
    KscosStorySection(
      title: 'People and operations',
      summary: 'Role-scoped tools for students, shop teams, partners, and administrators.',
      narration: [
        'KSCOS also includes role-specific work areas.',
        'Shop owners have a shop-scoped dashboard with order inbox and inventory workflows, plus operational summaries where the configured records are available.',
        'Delivery partner screens connect to assignment and status operations defined by the existing backend contracts.',
        'Administrators have operational summaries, owner invitation tools, and delivery partner approval through existing server boundaries.',
        'These operational integrations have local code and test coverage, but they have not been verified against the inactive Supabase project.',
        'The app does not treat a client-side message as proof that an order, payment, delivery, or administrative change succeeded.',
      ],
    ),
    KscosStorySection(
      title: 'How KSCOS is built',
      summary: 'A maintainable Flutter app with clear server boundaries.',
      narration: [
        'KSCOS is built with Flutter and Dart, allowing the application to share much of its interface and behavior across supported platforms.',
        'Riverpod manages application state and dependencies, while GoRouter connects screens and applies role-aware navigation.',
        'Supabase is the intended authentication and data service.',
        'The Flutter client uses authenticated repository operations; the database and trusted server functions are expected to enforce permissions and authoritative transactions.',
        'Automated Flutter tests cover local models, repositories, and screen behavior, and debug APK builds provide a local Android artifact.',
        'Because the Supabase project and migrations were not live-verified during this investigation, local tests cannot establish production authorization or database behavior.',
      ],
    ),
    KscosStorySection(
      title: 'The developer and the vision',
      summary: 'A student project shaped by learning and iteration.',
      narration: [
        'KSCOS was created and developed by Chandra Prakash, a B.E. student in Electronics and Computer Engineering at KIOT, Salem.',
        'The project reflects a process of learning, experimentation, debugging, testing, and steady improvement.',
        'You can explore more of the developer’s work through the portfolio link on this page.',
        'The vision is to make campus services easier to reach through one convenient platform for students and campus operations.',
        'The current assistant supports typed requests and optional English, Tamil, and Tanglish speech paths when the device providers offer them.',
        'It uses a role-aware deterministic command router and real app repositories where available; it is not a connected generative AI or translation service.',
        'This is KSCOS, built with curiosity and designed to make campus life more convenient.',
        'KSCOS. Enjoy Your Food.',
      ],
    ),
  ];

  static String? answer(String input) {
    final query = input.trim().toLowerCase();
    if (query.isEmpty) return null;

    if (query.contains('portfolio') || query.contains('port folio')) {
      return 'You can open Chandra Prakash’s developer portfolio from The Story of KSCOS.';
    }
    if (query.contains('who developed') ||
        query.contains('who created') ||
        query.contains('developer') ||
        query.contains('யார் உருவாக்க')) {
      return 'KSCOS was created and developed by Chandra Prakash, a B.E. student in Electronics and Computer Engineering at KIOT, Salem.';
    }
    if (query.contains('how long') ||
        query.contains('when did') ||
        query.contains('start date') ||
        query.contains('project start') ||
        query.contains('எவ்வளவு காலம்')) {
      return 'The original project start date could not be verified from the available development records, so I cannot give an exact development duration. The earliest Git commit is labeled as a pre-KSCOS baseline; the first KSCOS-specific dated artifact found is a schema migration named 27 November 2026.';
    }
    if (query.contains('feature') ||
        query.contains('what can') ||
        query.contains('what is kscos') ||
        query.contains('tell me about kscos') ||
        query.contains('story of kscos')) {
      return 'KSCOS is a campus services app for the Main Food Court, B-Block Food Court, Fresh Juice & Shake Bar, Xerox & Digital Printing, and KIOT Central Stationery. It includes student shop browsing, a persistent cart, checkout and order tracking screens, plus partial owner, delivery, and administrator workflows. Live backend operations remain unverified. Open The Story of KSCOS for the documented journey and limitations.';
    }
    return null;
  }
}
