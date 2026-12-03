import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/router/app_router.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/supabase_auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/kscos_badge.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../core/widgets/luxe_button.dart';
import '../../core/widgets/luxe_card.dart';
import '../../core/widgets/luxe_chip.dart';
import 'xerox_job_repository.dart';
import 'xerox_pdf_document.dart';

/// Configuration Model for Xerox Print Job
class XeroxJobConfig {
  final String fileName;
  final String fileType; // PDF, JPG, PNG
  final int pageCount;
  final int copies;
  final int? pageRangeStart;
  final int? pageRangeEnd;
  final String paperSize; // A4, A3, Legal
  final String gsmQuality; // 75 GSM, 80 GSM, 100 GSM
  final bool isColor; // false = B&W (₹2), true = Color (₹10)
  final bool isBackToBack; // duplex
  final String binding; // None, Staple, Spiral, Hardbound
  final String lamination; // None, Transparent Cover, Thermal Lamination

  const XeroxJobConfig({
    this.fileName = '',
    this.fileType = 'PDF',
    this.pageCount = 0,
    this.copies = 1,
    this.pageRangeStart,
    this.pageRangeEnd,
    this.paperSize = 'A4',
    this.gsmQuality = '75 GSM (Standard)',
    this.isColor = false,
    this.isBackToBack = false,
    this.binding = 'Spiral Comb Binding',
    this.lamination = 'Transparent Cover',
  });

  XeroxJobConfig copyWith({
    String? fileName,
    String? fileType,
    int? pageCount,
    int? copies,
    int? pageRangeStart,
    int? pageRangeEnd,
    String? paperSize,
    String? gsmQuality,
    bool? isColor,
    bool? isBackToBack,
    String? binding,
    String? lamination,
    bool replacePageRange = false,
  }) {
    return XeroxJobConfig(
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      pageCount: pageCount ?? this.pageCount,
      copies: copies ?? this.copies,
      pageRangeStart: replacePageRange
          ? pageRangeStart
          : pageRangeStart ?? this.pageRangeStart,
      pageRangeEnd: replacePageRange
          ? pageRangeEnd
          : pageRangeEnd ?? this.pageRangeEnd,
      paperSize: paperSize ?? this.paperSize,
      gsmQuality: gsmQuality ?? this.gsmQuality,
      isColor: isColor ?? this.isColor,
      isBackToBack: isBackToBack ?? this.isBackToBack,
      binding: binding ?? this.binding,
      lamination: lamination ?? this.lamination,
    );
  }

  int get selectedPageCount {
    if (pageRangeStart == null && pageRangeEnd == null) return pageCount;
    if (pageRangeStart == null ||
        pageRangeEnd == null ||
        pageRangeStart! < 1 ||
        pageRangeEnd! < pageRangeStart! ||
        pageRangeEnd! > pageCount) {
      return 0;
    }
    return pageRangeEnd! - pageRangeStart! + 1;
  }

  String? get validationError {
    if (fileName.trim().isEmpty) return 'Select a document before continuing.';
    if (!const {'PDF', 'JPG', 'JPEG', 'PNG'}.contains(fileType.toUpperCase())) {
      return 'Only PDF and image documents are supported.';
    }
    if (pageCount < 1 || pageCount > 1000) {
      return 'Document page count must be between 1 and 1000.';
    }
    if (copies < 1 || copies > 50) return 'Copies must be between 1 and 50.';
    if (selectedPageCount == 0) {
      return 'Enter a page range within the document.';
    }
    return null;
  }

  // Live itemized calculation
  double get perPageRate {
    double rate = isColor ? 10.0 : 2.0;
    if (paperSize == 'A3') rate *= 1.8;
    if (gsmQuality.contains('80 GSM')) rate += 0.5;
    if (gsmQuality.contains('100 GSM')) rate += 1.5;
    if (isBackToBack) rate *= 0.85; // 15% discount for duplex paper efficiency
    return rate;
  }

  double get printSubtotal =>
      validationError == null ? perPageRate * selectedPageCount * copies : 0;

  double get bindingCost {
    switch (binding) {
      case 'Corner Stapled':
        return 2.0 * copies;
      case 'Spiral Comb Binding':
        return 25.0 * copies;
      case 'Hardbound Golden Embossed':
        return 90.0 * copies;
      default:
        return 0.0;
    }
  }

  double get laminationCost {
    switch (lamination) {
      case 'Transparent Cover':
        return 12.0 * copies;
      case 'Thermal Lamination':
        return 25.0 * copies;
      default:
        return 0.0;
    }
  }

  double get grandTotal => printSubtotal + bindingCost + laminationCost;
}

/// Interactive Multi-Step Xerox Configuration Wizard
class XeroxWizardScreen extends ConsumerStatefulWidget {
  const XeroxWizardScreen({super.key});

  @override
  ConsumerState<XeroxWizardScreen> createState() => _XeroxWizardScreenState();
}

class _XeroxWizardScreenState extends ConsumerState<XeroxWizardScreen> {
  XeroxJobConfig _config = const XeroxJobConfig();
  XeroxPdfDocument? _document;
  XeroxJobReceipt? _submittedReceipt;
  bool _isPickingDocument = false;
  bool _isSubmitting = false;
  String _submissionSessionId = const Uuid().v4();
  late final TextEditingController _rangeStartController;
  late final TextEditingController _rangeEndController;

  @override
  void initState() {
    super.initState();
    _rangeStartController = TextEditingController();
    _rangeEndController = TextEditingController();
  }

  @override
  void dispose() {
    _rangeStartController.dispose();
    _rangeEndController.dispose();
    super.dispose();
  }

  void _updatePageRange() {
    setState(
      () => _config = _config.copyWith(
        pageRangeStart: int.tryParse(_rangeStartController.text),
        pageRangeEnd: int.tryParse(_rangeEndController.text),
        replacePageRange: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'XEROX PRINTING WIZARD',
          style: AppTypography.titleMedium.copyWith(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.goldChampagne,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: KscosBadge(
                label: 'KIOT Central',
                textColor: AppColors.goldChampagne,
                borderColor: Color(0x55D4AF37),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  if (ref
                      .watch(supabaseAuthServiceProvider)
                      .currentSession
                      .isDemo)
                    const DemoModeBanner(
                      message: 'You may inspect the print form, but no document upload or Xerox job is sent in demo mode.',
                    ),
                  // 1. Uploaded File Header Card
                  _buildUploadedDocumentCard(),
                  const SizedBox(height: 16),

                  // 2. Paper Size & GSM Quality Selector
                  _buildPaperSpecificationsCard(),
                  const SizedBox(height: 16),

                  // 3. Color Mode & Back-to-Back Options
                  _buildColorAndSidesCard(),
                  const SizedBox(height: 16),

                  // 4. Binding & Lamination Finishes
                  _buildFinishingOptionsCard(),
                  const SizedBox(height: 16),

                  // 5. Live Itemized Calculation Receipt
                  _buildItemizedSummaryCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Bottom Sticky Checkout / Add to Cart Bar
            _buildBottomCheckoutBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedDocumentCard() {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.goldPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.goldPrimary.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppColors.goldChampagne,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _document?.fileName ?? 'No PDF selected',
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _document == null
                          ? 'Choose a PDF to calculate pages and price'
                          : 'PDF • ${_document!.pageCount} pages • ${_document!.sizeMegabytes.toStringAsFixed(2)} MB',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _isPickingDocument ? null : _selectPdfDocument,
                child: Text(
                  _isPickingDocument ? 'Checking…' : 'Choose PDF',
                  style: const TextStyle(color: AppColors.goldPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.surfaceBorder, height: 1),
          const SizedBox(height: 12),

          // Page Count and Copies Adjuster
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Page Count
              Row(
                children: [
                  const Text(
                    'Pages:',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _document == null ? '—' : '${_config.pageCount}',
                    style: AppTypography.priceSmall.copyWith(fontSize: 14),
                  ),
                ],
              ),

              // Copies Stepper
              Row(
                children: [
                  const Text(
                    'Copies: ',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  _buildStepperButton(
                    icon: Icons.remove,
                    onTap: () {
                      if (_config.copies > 1) {
                        HapticsService.lightImpact();
                        setState(
                          () => _config = _config.copyWith(
                            copies: _config.copies - 1,
                          ),
                        );
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${_config.copies}',
                      style: AppTypography.priceMedium.copyWith(fontSize: 15),
                    ),
                  ),
                  _buildStepperButton(
                    icon: Icons.add,
                    onTap: () {
                      if (_config.copies < 50) {
                        HapticsService.lightImpact();
                        setState(
                          () => _config = _config.copyWith(
                            copies: _config.copies + 1,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Page range (optional; blank prints all pages)',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _rangeStartController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'From page',
                    isDense: true,
                  ),
                  onChanged: (_) => _updatePageRange(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _rangeEndController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'To page',
                    isDense: true,
                  ),
                  onChanged: (_) => _updatePageRange(),
                ),
              ),
            ],
          ),
          if (_config.validationError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _config.validationError!,
                style: const TextStyle(
                  color: AppColors.nonVegRed,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaperSpecificationsCard() {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PAPER SIZE & WEIGHT (GSM)',
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),

          // Paper Sizes
          Row(
            children: ['A4', 'A3', 'Legal'].map((size) {
              final isSelected = _config.paperSize == size;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: LuxeChip(
                  label: size,
                  isSelected: isSelected,
                  onTap: () => setState(
                    () => _config = _config.copyWith(paperSize: size),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // GSM Quality
          Text(
            'PAPER QUALITY',
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                [
                  '75 GSM (Standard)',
                  '80 GSM (Executive)',
                  '100 GSM (Thesis Bond)',
                ].map((gsm) {
                  final isSelected = _config.gsmQuality == gsm;
                  return LuxeChip(
                    label: gsm,
                    isSelected: isSelected,
                    onTap: () => setState(
                      () => _config = _config.copyWith(gsmQuality: gsm),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildColorAndSidesCard() {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRINT MODE & SIDES',
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),

          // B&W vs Full Color Toggle
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticsService.selectionClick();
                    setState(() => _config = _config.copyWith(isColor: false));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: !_config.isColor
                          ? AppColors.goldPrimary.withValues(alpha: 0.16)
                          : AppColors.charcoalElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: !_config.isColor
                            ? AppColors.goldPrimary
                            : AppColors.surfaceBorder,
                        width: !_config.isColor ? 1.2 : 0.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.print_disabled_rounded,
                          size: 22,
                          color: !_config.isColor
                              ? AppColors.goldChampagne
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Black & White',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: !_config.isColor
                                ? AppColors.goldChampagne
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          '₹2.0 / page',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticsService.selectionClick();
                    setState(() => _config = _config.copyWith(isColor: true));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _config.isColor
                          ? AppColors.goldPrimary.withValues(alpha: 0.16)
                          : AppColors.charcoalElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _config.isColor
                            ? AppColors.goldPrimary
                            : AppColors.surfaceBorder,
                        width: _config.isColor ? 1.2 : 0.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.color_lens_rounded,
                          size: 22,
                          color: _config.isColor
                              ? AppColors.goldChampagne
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Full Color Laser',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _config.isColor
                                ? AppColors.goldChampagne
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          '₹10.0 / page',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Single Side vs Back-to-Back
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Back-to-Back (Duplex)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '15% paper eco-discount applied',
                    style: TextStyle(fontSize: 11, color: AppColors.vegGreen),
                  ),
                ],
              ),
              Switch(
                value: _config.isBackToBack,
                activeThumbColor: AppColors.goldPrimary,
                onChanged: (val) {
                  HapticsService.lightImpact();
                  setState(() => _config = _config.copyWith(isBackToBack: val));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinishingOptionsCard() {
    return LuxeCard(
      backgroundColor: AppColors.charcoalCard,
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BINDING & FINISHING',
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                [
                  'None',
                  'Corner Stapled',
                  'Spiral Comb Binding',
                  'Hardbound Golden Embossed',
                ].map((b) {
                  final isSelected = _config.binding == b;
                  return LuxeChip(
                    label: b,
                    isSelected: isSelected,
                    onTap: () =>
                        setState(() => _config = _config.copyWith(binding: b)),
                  );
                }).toList(),
          ),
          const SizedBox(height: 14),

          Text(
            'PROTECTIVE COVER',
            style: AppTypography.labelSmall.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['None', 'Transparent Cover', 'Thermal Lamination'].map((
              lam,
            ) {
              final isSelected = _config.lamination == lam;
              return LuxeChip(
                label: lam,
                isSelected: isSelected,
                onTap: () =>
                    setState(() => _config = _config.copyWith(lamination: lam)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildItemizedSummaryCard() {
    return LuxeCard(
      backgroundColor: AppColors.charcoalElevated,
      borderColor: AppColors.goldPrimary.withValues(alpha: 0.4),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LIVE ITEMIZED ESTIMATE',
                style: AppTypography.labelSmall.copyWith(
                  letterSpacing: 1.2,
                  color: AppColors.goldChampagne,
                ),
              ),
              const KscosBadge(
                label: 'KIOT Rate Card',
                textColor: AppColors.goldChampagne,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.surfaceBorder, height: 1),
          const SizedBox(height: 10),

          _buildReceiptRow(
            'Print (${_config.selectedPageCount} pgs × ${_config.copies} copy @ ₹${_config.perPageRate.toStringAsFixed(1)}/pg)',
            '₹${_config.printSubtotal.toStringAsFixed(0)}',
          ),
          if (_config.binding != 'None')
            _buildReceiptRow(
              _config.binding,
              '₹${_config.bindingCost.toStringAsFixed(0)}',
            ),
          if (_config.lamination != 'None')
            _buildReceiptRow(
              _config.lamination,
              '₹${_config.laminationCost.toStringAsFixed(0)}',
            ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.surfaceBorder, height: 1),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '₹${_config.grandTotal.toStringAsFixed(0)}',
                style: AppTypography.priceLarge,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Estimate only. The server records an amount from the submitted options; the PDF page count is not independently verified.',
            style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(amount, style: AppTypography.priceSmall.copyWith(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildBottomCheckoutBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.graphiteSurface,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_submittedReceipt case final receipt?)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.vegGreen,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Job ${receipt.id} • ${receipt.status.name}',
                          style: const TextStyle(
                            color: AppColors.vegGreen,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Server-recorded amount: ₹${receipt.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (_submittedReceipt case final receipt?)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () =>
                    context.push(AppRoutes.xeroxJobPath(receipt.id)),
                icon: const Icon(Icons.track_changes_rounded),
                label: const Text('Track submitted job'),
              ),
            ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total Est.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '₹${_config.grandTotal.toStringAsFixed(0)}',
                    style: AppTypography.priceLarge.copyWith(fontSize: 22),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: LuxeButton(
                  label: _isSubmitting ? 'SUBMITTING…' : 'SUBMIT PRINT JOB',
                  icon: Icons.cloud_upload_outlined,
                  onPressed: _isSubmitting || _submittedReceipt != null
                      ? null
                      : _submitPrintJob,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.charcoalElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Icon(icon, size: 16, color: AppColors.goldChampagne),
      ),
    );
  }

  Future<void> _selectPdfDocument() async {
    setState(() => _isPickingDocument = true);
    try {
      final document = await ref.read(xeroxPdfDocumentPickerProvider).pick();
      if (!mounted || document == null) return;
      HapticsService.lightImpact();
      setState(() {
        _document = document;
        _submittedReceipt = null;
        _submissionSessionId = const Uuid().v4();
        _config = _config.copyWith(
          fileName: document.fileName,
          fileType: 'PDF',
          pageCount: document.pageCount,
          replacePageRange: true,
        );
        _rangeStartController.clear();
        _rangeEndController.clear();
      });
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not read this PDF. Choose another file and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPickingDocument = false);
    }
  }

  Future<void> _submitPrintJob() async {
    final validationError = _config.validationError;
    final document = _document;
    if (validationError != null || document == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validationError ?? 'Select a PDF before continuing.'),
        ),
      );
      return;
    }
    final session = ref.read(supabaseAuthServiceProvider).currentSession;
    if (!session.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in before submitting a Xerox job.')),
      );
      return;
    }
    if (session.isDemo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Xerox submission is disabled in demo mode. Your document was not uploaded.',
          ),
        ),
      );
      return;
    }
    final repository = ref.read(xeroxJobRepositoryProvider);
    if (repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Xerox service is not configured. No file was uploaded or job submitted.',
          ),
        ),
      );
      return;
    }

    final configuration = XeroxPrintConfiguration(
      fileName: _config.fileName,
      pageCount: _config.pageCount,
      pageRangeStart: _config.pageRangeStart,
      pageRangeEnd: _config.pageRangeEnd,
      copies: _config.copies,
      paperSize: _config.paperSize,
      gsmQuality: _config.gsmQuality,
      isColor: _config.isColor,
      isDuplex: _config.isBackToBack,
      binding: _config.binding,
      lamination: _config.lamination,
    );
    final request = XeroxJobRequest(
      studentId: session.userId,
      idempotencyKey: '$_submissionSessionId-${configuration.fingerprint()}',
      document: document,
      configuration: configuration,
    );
    final requestError = request.validationError;
    if (requestError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(requestError)));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final receipt = await repository.submit(request);
      if (!mounted) return;
      setState(() => _submittedReceipt = receipt);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Xerox job ${receipt.id} submitted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Xerox submission failed. Your job is not confirmed: $error',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
