import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class CreatorPortfolioLink extends StatelessWidget {
  const CreatorPortfolioLink({super.key, this.onLaunch, this.compact = false});

  static final Uri portfolioUri = Uri.parse(
    'https://protfolio-eight-mauve.vercel.app/',
  );

  final Future<bool> Function(Uri uri)? onLaunch;
  final bool compact;

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = onLaunch == null
          ? await launchUrl(portfolioUri, mode: LaunchMode.externalApplication)
          : await onLaunch!(portfolioUri);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The creator portfolio could not be opened. Try again when online.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open Chandra Prakash portfolio',
      child: TextButton.icon(
        onPressed: () => _open(context),
        icon: Icon(
          Icons.open_in_new_rounded,
          size: compact ? 13 : 16,
          color: Theme.of(context).colorScheme.secondary,
        ),
        label: Text(
          compact ? 'Chandra Prakash' : 'Developed by Chandra Prakash',
          style: TextStyle(
            fontSize: compact ? 11 : 14,
            fontWeight: FontWeight.w700,
            letterSpacing: compact ? 0.35 : 0.1,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        style: TextButton.styleFrom(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}
