import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/app_preferences_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/services/student_demo_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/order.dart';
import '../../shared/models/shop.dart';
import '../../shared/models/user_role.dart';
import '../../shared/providers/campus_providers.dart';
import '../../shared/repositories/supabase_campus_repository.dart';
import 'assistant_command_router.dart';
import 'assistant_voice_service.dart';
import 'kscos_story_content.dart';

class AssistantProductHit {
  const AssistantProductHit({required this.item, required this.shop});
  final MenuItem item;
  final Shop shop;
  bool get canAdd =>
      item.isAvailable && shop.isOpen && item.customOptions == null;
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? actionRoute;
  final List<AssistantProductHit> productHits;
  final List<Shop> shopHits;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionRoute,
    this.productHits = const [],
    this.shopHits = const [],
  });
}

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen>
    with WidgetsBindingObserver {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'I can search your signed-in shop catalog, show your own order status, and open role-appropriate KSCOS tools. I only report live prices and availability when the server catalog is reachable.',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];

  AssistantLanguage _language = AssistantLanguage.english;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isProcessing = false;
  String? _voiceError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final savedLanguage = ref
        .read(sharedPreferencesProvider)
        ?.getString('kscos.assistant.language.v1');
    _language = AssistantLanguage.values.firstWhere(
      (language) => language.name == savedLanguage,
      orElse: () => AssistantLanguage.english,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    final voice = ref.read(assistantVoiceServiceProvider);
    unawaited(voice.cancelListening());
    unawaited(voice.stopSpeaking());
    if (mounted) {
      setState(() {
        _isListening = false;
        _isSpeaking = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<String> _promptsFor(UserRole role) => switch (role) {
    UserRole.student => const [
      'Find shops',
      'Find available items',
      'Track my order',
      'Open Xerox',
      'Show wishlist',
    ],
    UserRole.shopOwner || UserRole.shopEmployee => const [
      'Incoming orders',
      'Check inventory',
      'Open POS',
      'View analytics',
      'Delivery assignments',
    ],
    UserRole.deliveryPartner => const [
      'Show my deliveries',
      'Accept delivery',
      'Confirm pickup',
      'Mark delivered',
    ],
    UserRole.admin => const [
      'Open admin dashboard',
      'Show operations summary',
      'Manage shops',
    ],
  };

  Future<void> _sendMessage(String query, {bool fromVoice = false}) async {
    final text = query.trim();
    if (text.isEmpty || _isProcessing) return;
    HapticsService.lightImpact();
    final now = DateTime.now();
    setState(() {
      _isProcessing = true;
      _messages.add(ChatMessage(text: text, isUser: true, timestamp: now));
      _inputController.clear();
    });
    _scrollToBottom();

    String response;
    String? route;
    var products = <AssistantProductHit>[];
    var shops = <Shop>[];
    try {
      final session = ref.read(supabaseAuthServiceProvider).currentSession;
      if (!session.isAuthenticated) {
        response = 'Sign in to use KSCOS assistant features.';
        route = session.role.loginRoutePath;
      } else {
        final storyAnswer = KscosProjectStory.answer(text);
        if (storyAnswer != null) {
          response = storyAnswer;
          route = AppRoutes.aiAssistantStory;
        } else {
          final plan = const AssistantCommandRouter().resolve(
            text,
            session.role,
          );
          response = plan.response;
          route = plan.route;
          switch (plan.kind) {
            case AssistantCommandKind.searchCatalog:
            case AssistantCommandKind.addToCart:
              final result = await _searchCatalog(text);
              response = result.$1;
              products = result.$2;
              shops = result.$3;
            case AssistantCommandKind.orderStatus:
            case AssistantCommandKind.orderHistory:
            case AssistantCommandKind.pickupStatus:
              final result = await _readMyOrders(plan.kind);
              response = result.$1;
              route = result.$2 ?? route;
            case AssistantCommandKind.showCart:
              final cart = ref.read(cartProvider);
              response = cart.items.isEmpty
                  ? 'Your device cart is empty.'
                  : 'Your cart has ${cart.totalItemCount} item(s) from ${cart.activeShopName ?? 'one shop'}, total ₹${cart.grandTotal.toStringAsFixed(2)}. Review it before checkout.';
              route = cart.items.isEmpty ? '/student' : AppRoutes.checkout;
            default:
              break;
          }
          if (plan.requiresReview) {
            final confirmed = await _confirmReview(plan);
            if (!confirmed) {
              route = null;
              response = 'No action was taken. You can review this request again whenever you are ready.';
            } else {
              response =
                  '${plan.response} No order or delivery mutation was submitted by the assistant.';
            }
          }
        }
      }
    } catch (_) {
      response = 'I could not load that information right now. Check your connection and retry, or continue to the relevant KSCOS screen.';
    }

    if (!mounted) return;
    setState(() {
      _messages.add(
        ChatMessage(
          text: response,
          isUser: false,
          timestamp: DateTime.now(),
          actionRoute: route,
          productHits: products,
          shopHits: shops,
        ),
      );
      _isProcessing = false;
    });
    HapticsService.successBurst();
    _scrollToBottom();
    if (fromVoice) await _speak(response);
  }

  Future<(String, List<AssistantProductHit>, List<Shop>)> _searchCatalog(
    String query,
  ) async {
    if (ref.read(supabaseAuthServiceProvider).currentSession.isDemo) {
      const demoRepository = StudentDemoRepository();
      final demoShops = demoRepository.shops;
      final normalizedQuery = query.toLowerCase().trim();
      final terms = normalizedQuery
          .split(RegExp(r'\s+'))
          .where((term) => term.length > 1 && !_stopWords.contains(term))
          .toList();
      final wantsShops = RegExp(r'\b(shop|shops|store|stall|browse)\b')
          .hasMatch(normalizedQuery);
      final shopHits = demoShops
          .where((shop) {
            if (terms.isEmpty || wantsShops) return true;
            final searchable =
                '${shop.name} ${shop.type.name} ${shop.location} ${shop.tags.join(' ')}'
                    .toLowerCase();
            return terms.any(searchable.contains);
          })
          .take(8)
          .toList();
      if (wantsShops) {
        return (
          'These are local demo shops and sample data. No live availability is checked.',
          <AssistantProductHit>[],
          shopHits,
        );
      }
      final hits = <AssistantProductHit>[];
      for (final shop in demoShops) {
        for (final item in demoRepository.menuForShop(shop.id)) {
          final searchable =
              '${item.name} ${item.category} ${item.description} ${shop.name}'
                  .toLowerCase();
          if (terms.isEmpty || terms.any(searchable.contains)) {
            hits.add(AssistantProductHit(item: item, shop: shop));
          }
        }
      }
      return (
        hits.isEmpty
            ? 'No matching sample products. Try another search or browse the demo shops.'
            : 'Sample demo catalog results only. Prices and availability are not live.',
        hits.take(8).toList(),
        <Shop>[],
      );
    }
    final repository = ref.read(supabaseCampusRepositoryProvider);
    if (!repository.isSupabaseInitialized) {
      return (
        'The live campus catalog is not connected right now, so I cannot verify shop availability, product stock, or current prices. You can still open the shop browser.',
        <AssistantProductHit>[],
        <Shop>[],
      );
    }

    final shops = await repository.fetchShops();
    if (shops.isEmpty) {
      return (
        'No active shops were returned by the server.',
        <AssistantProductHit>[],
        <Shop>[],
      );
    }
    final normalized = query.toLowerCase();
    final wantsShops =
        RegExp(r'\b(shop|shops|store|stall|browse)\b').hasMatch(normalized) &&
        !RegExp(r'\b(item|product|food|price|available|search|add)\b')
            .hasMatch(normalized);
    final terms = normalized
        .replaceAll(RegExp(r'[^a-z0-9\sஅ-௹]'), ' ')
        .split(RegExp(r'\s+'))
        .where((term) => term.length > 1 && !_stopWords.contains(term))
        .toList();

    final shopHits = shops
        .where((shop) {
          if (terms.isEmpty || wantsShops) return true;
          final searchable =
              '${shop.name} ${shop.type.name} ${shop.location} ${shop.tags.join(' ')}'
                  .toLowerCase();
          return terms.any(searchable.contains);
        })
        .take(8)
        .toList();
    if (wantsShops) {
      return (
        'These shops came from the current server catalog. Tap one to browse its items.',
        <AssistantProductHit>[],
        shopHits,
      );
    }

    final menuLists = await Future.wait(
      shops.map((shop) => repository.fetchMenuItemsForShop(shop.id)),
    );
    final hits = <AssistantProductHit>[];
    for (var index = 0; index < shops.length; index++) {
      final shop = shops[index];
      for (final item in menuLists[index]) {
        if (item.shopId != shop.id) continue;
        final searchable =
            '${item.name} ${item.category} ${item.description} ${shop.name}'
                .toLowerCase();
        final matched = terms.isEmpty
            ? item.isAvailable && shop.isOpen
            : terms.any(searchable.contains);
        if (matched) hits.add(AssistantProductHit(item: item, shop: shop));
      }
    }
    hits.sort((a, b) {
      final aAvailable = a.item.isAvailable && a.shop.isOpen ? 0 : 1;
      final bAvailable = b.item.isAvailable && b.shop.isOpen ? 0 : 1;
      return aAvailable.compareTo(bAvailable);
    });
    if (hits.isEmpty) {
      return (
        'No matching products were returned by the current server catalog. Try another search term or browse shops.',
        <AssistantProductHit>[],
        shopHits,
      );
    }
    return (
      'Current catalog matches are shown below. Prices and availability are from this refresh; checkout verifies them again.',
      hits.take(8).toList(),
      <Shop>[],
    );
  }

  static const _stopWords = <String>{
    'find',
    'show',
    'search',
    'look',
    'for',
    'the',
    'a',
    'an',
    'at',
    'in',
    'to',
    'my',
    'me',
    'please',
    'available',
    'items',
    'item',
    'product',
    'products',
    'shops',
    'shop',
    'store',
    'stall',
    'browse',
    'food',
    'price',
    'prices',
    'how',
    'much',
    'what',
    'is',
    'are',
    'today',
    'add',
    'cart',
    'healthy',
    'near',
    'menu',
    'current',
    'now',
    'saapadu',
    'sapadu',
    'evlo',
    'vila',
    'enga',
    'கடை',
    'விலை',
  };

  Future<(String, String?)> _readMyOrders(AssistantCommandKind kind) async {
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (session.isDemo) {
      final demoOrders = ref.read(studentDemoOrdersProvider).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (demoOrders.isEmpty) {
        return (
          'There are no local demo orders yet. Demo orders never reach a shop.',
          null,
        );
      }
      final latest = demoOrders.first;
      return (
        'Your latest local demo order ${latest.id} is ${latest.status.displayTitle}. It is not a real shop order.',
        AppRoutes.orderDetailsPath(latest.id),
      );
    }
    final repository = ref.read(supabaseCampusRepositoryProvider);
    if (!session.isAuthenticated || !repository.isSupabaseInitialized) {
      return (
        'Order status is unavailable until your account can reach the order service.',
        null,
      );
    }
    final orders = await repository.fetchOrdersForStudent();
    final ownOrders =
        orders.where((order) => order.studentId == session.userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (kind == AssistantCommandKind.pickupStatus) {
      final ready = ownOrders
          .where(
            (order) =>
                order.status == OrderStatus.readyForPickup ||
                order.status == OrderStatus.outForDelivery,
          )
          .toList();
      if (ready.isEmpty) {
        return (
          'No order in your account is currently ready for pickup or delivery.',
          null,
        );
      }
      return (
        '${ready.length} of your order(s) are ready for pickup or already out for delivery. The latest is ${ready.first.status.displayTitle} at ${ready.first.shopName}.',
        AppRoutes.orderDetailsPath(ready.first.id),
      );
    }
    if (ownOrders.isEmpty) {
      return (
        'There are no server-confirmed orders in your account yet.',
        null,
      );
    }
    final latest = ownOrders.first;
    return (
      'Your latest order from ${latest.shopName} is ${latest.status.displayTitle}. I found ${ownOrders.length} order(s) on your account.',
      AppRoutes.orderDetailsPath(latest.id),
    );
  }

  Future<bool> _confirmReview(AssistantCommandPlan plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Review this request?'),
        content: Text(
          '${plan.response}\n\nThe assistant will only open the relevant KSCOS screen. You must review and complete any operation there.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Review in app'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _toggleListening() async {
    final service = ref.read(assistantVoiceServiceProvider);
    if (_isListening) {
      await service.stopListening();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    await service.stopSpeaking();
    if (mounted) {
      setState(() {
        _isSpeaking = false;
        _voiceError = null;
      });
    }
    final started = await service.startListening(
      language: _language,
      onTranscript: (text) {
        if (!mounted) return;
        _inputController.text = text;
        _inputController.selection = TextSelection.collapsed(
          offset: text.length,
        );
        setState(() {});
      },
      onFinalTranscript: () {
        final transcript = service.transcript.trim();
        if (!mounted) return;
        setState(() => _isListening = false);
        if (transcript.isNotEmpty) _sendMessage(transcript, fromVoice: true);
      },
      onListeningChanged: (value) {
        if (mounted) setState(() => _isListening = value);
      },
    );
    if (mounted) {
      setState(() {
        _isListening = started;
        _voiceError = service.error;
      });
    }
  }

  Future<void> _speak(String text) async {
    final service = ref.read(assistantVoiceServiceProvider);
    if (mounted) {
      setState(() {
        _isSpeaking = true;
        _voiceError = null;
      });
    }
    await service.speak(text, _language);
    if (mounted) {
      setState(() {
        _isSpeaking = false;
        _voiceError = service.error;
      });
    }
  }

  Future<void> _stopSpeaking() async {
    await ref.read(assistantVoiceServiceProvider).stopSpeaking();
    if (mounted) setState(() => _isSpeaking = false);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(supabaseAuthServiceProvider).currentSession;
    final prompts = _promptsFor(session.role);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.obsidianCanvas,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
        title: Text(
          'CAMPUS ASSISTANT',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.goldChampagne,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'The Story of KSCOS',
            onPressed: () => context.push(AppRoutes.aiAssistantStory),
            icon: const Icon(
              Icons.auto_stories_rounded,
              color: AppColors.goldChampagne,
            ),
          ),
          if (_isSpeaking)
            IconButton(
              tooltip: 'Stop speaking',
              onPressed: _stopSpeaking,
              icon: const Icon(
                Icons.volume_off_rounded,
                color: AppColors.goldChampagne,
              ),
            ),
          PopupMenuButton<AssistantLanguage>(
            tooltip: 'Choose assistant language',
            initialValue: _language,
            onSelected: (language) {
              setState(() => _language = language);
              final preferences = ref.read(sharedPreferencesProvider);
              if (preferences != null) {
                unawaited(
                  preferences.setString(
                    'kscos.assistant.language.v1',
                    language.name,
                  ),
                );
              }
            },
            itemBuilder: (context) => AssistantLanguage.values
                .map(
                  (language) => PopupMenuItem(
                    value: language,
                    child: Text(language.label),
                  ),
                )
                .toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                child: Text(
                  _language.label,
                  style: const TextStyle(
                    color: AppColors.goldChampagne,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: _messages.length + (_isProcessing ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const Padding(
                      padding: EdgeInsets.all(12),
                      child: LinearProgressIndicator(),
                    );
                  }
                  return _buildMessageBubble(_messages[index]);
                },
              ),
            ),
            if (_voiceError != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Text(
                  _voiceError!,
                  style: const TextStyle(color: AppColors.nonVegRed),
                  textAlign: TextAlign.center,
                ),
              ),
            if (_isListening)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Listening… speak a short request',
                  style: TextStyle(
                    color: AppColors.goldChampagne,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: prompts.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(prompts[index]),
                    onPressed: _isProcessing
                        ? null
                        : () => _sendMessage(prompts[index]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              decoration: const BoxDecoration(
                color: AppColors.graphiteSurface,
                border: Border(
                  top: BorderSide(color: AppColors.surfaceBorder, width: 0.8),
                ),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening
                          ? AppColors.goldPrimary.withValues(alpha: 0.25)
                          : Colors.transparent,
                    ),
                    child: IconButton(
                      tooltip: _isListening
                          ? 'Stop listening'
                          : 'Start voice input',
                      onPressed: _isProcessing ? null : _toggleListening,
                      icon: Icon(
                        _isListening
                            ? Icons.stop_circle_rounded
                            : Icons.mic_rounded,
                        color: _isListening
                            ? AppColors.goldChampagne
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.charcoalCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: TextField(
                        controller: _inputController,
                        enabled: !_isProcessing,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                        onSubmitted: (text) => _sendMessage(text),
                        decoration: const InputDecoration(
                          hintText: 'Ask or type a KSCOS command…',
                          hintStyle: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12.5,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Send request',
                    onPressed: _isProcessing
                        ? null
                        : () => _sendMessage(_inputController.text),
                    icon: const Icon(
                      Icons.send_rounded,
                      color: AppColors.goldPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Align(
        alignment: message.isUser
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.86,
          ),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: message.isUser
                ? AppColors.goldPrimary.withValues(alpha: 0.2)
                : AppColors.charcoalCard,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(message.isUser ? 16 : 4),
              bottomRight: Radius.circular(message.isUser ? 4 : 16),
            ),
            border: Border.all(
              color: message.isUser
                  ? AppColors.goldPrimary.withValues(alpha: 0.5)
                  : AppColors.surfaceBorder,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: message.isUser
                      ? AppColors.goldChampagne
                      : AppColors.textPrimary,
                ),
              ),
              for (final shop in message.shopHits)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    shop.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    shop.isOpen
                        ? 'Open · ${shop.location}'
                        : 'Closed · ${shop.location}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.goldChampagne,
                  ),
                  onTap: () => context.push(AppRoutes.shopDetailPath(shop.id)),
                ),
              for (final hit in message.productHits)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.graphiteSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hit.item.name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${hit.shop.name} · ₹${hit.item.price.toStringAsFixed(2)} · ${hit.item.isAvailable && hit.shop.isOpen ? 'Available' : 'Unavailable'}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hit.canAdd)
                          TextButton(
                            onPressed: () {
                              final added = ref
                                  .read(cartProvider.notifier)
                                  .addItem(hit.item, hit.shop.name);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added
                                        ? '${hit.item.name} added to your cart.'
                                        : 'Your cart contains another shop. Review or clear it before adding this item.',
                                  ),
                                ),
                              );
                            },
                            child: const Text('ADD'),
                          )
                        else if (hit.item.isAvailable &&
                            hit.item.customOptions != null)
                          IconButton(
                            tooltip: 'Choose product options',
                            onPressed: () => context.push(
                              AppRoutes.shopDetailPath(hit.shop.id),
                            ),
                            icon: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.goldChampagne,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (message.actionRoute != null) ...[
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: () {
                    HapticsService.lightImpact();
                    context.push(message.actionRoute!);
                  },
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('OPEN IN KSCOS'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
