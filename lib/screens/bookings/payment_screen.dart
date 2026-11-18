import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import 'booking_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final UserBooking booking;
  final bool isSecondHalf;

  const PaymentScreen({
    super.key,
    required this.booking,
    this.isSecondHalf = false,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _utrController = TextEditingController();
  bool _isLoading = false;
  bool _hasAttachedScreenshot = false;

  final String _upiId = 'smartsamaj@upi';

  double get _amountToPay {
    if (widget.isSecondHalf) {
      return widget.booking.remainingAmount;
    } else {
      if (widget.booking.paymentOption == PaymentOption.half) {
        return widget.booking.totalAmount / 2.0;
      }
      return widget.booking.totalAmount;
    }
  }

  double get _remainingAfterPayment {
    if (widget.isSecondHalf) {
      return 0.0;
    } else {
      if (widget.booking.paymentOption == PaymentOption.half) {
        return widget.booking.totalAmount / 2.0;
      }
      return 0.0;
    }
  }

  @override
  void dispose() {
    _utrController.dispose();
    super.dispose();
  }

  void _copyUpiId() {
    Clipboard.setData(ClipboardData(text: _upiId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(lang('copied_upi')),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _submitPayment() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final utr = _utrController.text.trim();
    if (utr.length != 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang('utr_required')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final intId = int.tryParse(widget.booking.id) ??
        int.tryParse(widget.booking.id.replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;

    if (intId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid booking ID for payment submission'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await BookingApiService.instance.submitPayment(
        bookingId: intId,
        utrNumber: utr,
        amount: _amountToPay,
      );

      if (!mounted) return;

      // Update local store for instant UI consistency
      if (widget.isSecondHalf) {
        BookingStore.instance.updateSecondHalfPayment(
          bookingId: widget.booking.id,
          txnId: utr,
          amountPaid: _amountToPay,
        );
      } else {
        BookingStore.instance.updateFirstHalfPayment(
          bookingId: widget.booking.id,
          txnId: utr,
          amountPaid: _amountToPay,
          isFullPayment: widget.booking.paymentOption == PaymentOption.full,
        );
      }

      // Background reload from API
      BookingStore.instance.loadBookingsFromApi().catchError((_) => <UserBooking>[]);

      setState(() => _isLoading = false);

      if (widget.isSecondHalf) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lang('payment_success')),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => BookingSuccessScreen(
              bookingId: widget.booking.displayBookingNumber,
              eventType: widget.booking.eventType,
              eventDate: widget.booking.eventDate,
              endDate: widget.booking.endDate,
              timeSlot: widget.booking.timeSlot,
              guestCount: widget.booking.guestCount,
              hallPart: widget.booking.hallPart,
              isAC: widget.booking.isAC,
              paidAmount: _amountToPay,
              remainingAmount: _remainingAfterPayment,
              utrNumber: utr,
              isHalfPaid: widget.booking.paymentOption == PaymentOption.half,
            ),
          ),
        );
      }
    } on BookingApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed: $e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text(widget.isSecondHalf ? lang('second_half_payment') : lang('payment')),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Payment Amount Header Card ─────────
              _buildAmountHeaderCard(),

              const SizedBox(height: AppSpacing.lg),

              // ── QR Code Section Card ───────────────
              _buildQRCodeCard(),

              const SizedBox(height: AppSpacing.lg),

              // ── UTR & Transaction Details Card ─────
              _buildTransactionInputCard(),

              const SizedBox(height: AppSpacing.xl),

              // ── Submit Button ──────────────────────
              SizedBox(
                height: AppSize.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submitPayment,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_rounded, size: 22),
                  label: Text(
                    _isLoading ? lang('loading') : lang('submit_payment'),
                    style: AppTextStyles.buttonText,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  /// Header Amount Summary Card
  Widget _buildAmountHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.cardBR,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.isSecondHalf ? lang('pay_second_half') : (widget.booking.paymentOption == PaymentOption.half ? lang('pay_first_half') : lang('pay_full')),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textOnPrimary.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.booking.displayBookingNumber,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '₹${_amountToPay.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lang('amount_to_pay'),
            style: AppTextStyles.caption.copyWith(
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          const Divider(color: Colors.white24, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${lang('total_amount')}: ₹${widget.booking.totalAmount.toStringAsFixed(0)}',
                style: AppTextStyles.caption.copyWith(color: Colors.white70),
              ),
              Text(
                '${lang('remaining_balance')}: ₹${_remainingAfterPayment.toStringAsFixed(0)}',
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Stylized Custom UPI QR Code Card
  Widget _buildQRCodeCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Scan Title
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: AppSpacing.xs),
              Text(
                lang('scan_qr_to_pay'),
                style: AppTextStyles.cardTitle.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            lang('scan_qr_instruction'),
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.lg),

          // Custom QR Code Visual Widget
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Stylized UPI QR Matrix preview widget
                  CustomPaint(
                    size: const Size(190, 190),
                    painter: _UpiQrPainter(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Samaj Setu UPI Payment',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // UPI ID Display Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.smallBR,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.payment_rounded, color: AppColors.textSecondary, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '${lang('upi_id')}: ',
                  style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                ),
                Expanded(
                  child: Text(
                    _upiId,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _copyUpiId,
                  icon: const Icon(Icons.copy_rounded, color: AppColors.primary, size: 20),
                  tooltip: lang('copied_upi'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Direct UPI App Launcher Button
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Opening Google Pay / PhonePe / Paytm...'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(lang('open_upi_app')),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Demo Mode Helper Info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: AppRadius.smallBR,
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Demo Mode: Scan to pay or use any UPI app, then enter the 12-digit UTR below.',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Transaction UTR / Ref Number Input Card
  Widget _buildTransactionInputCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: AppSpacing.xs),
              Text(
                lang('enter_utr'),
                style: AppTextStyles.cardTitle,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'After scanning QR code and completing payment, paste the 12-digit UTR/Ref number from GPay/PhonePe.',
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),

          TextFormField(
            controller: _utrController,
            keyboardType: TextInputType.number,
            maxLength: 12,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: lang('utr_hint'),
              prefixIcon: const Icon(Icons.numbers_rounded, color: AppColors.primary),
              counterText: '',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: AppRadius.smallBR,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.smallBR,
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().length != 12) {
                return lang('utr_required');
              }
              return null;
            },
          ),

          const SizedBox(height: AppSpacing.md),

          // Screenshot Upload Option (Toggle simulation)
          InkWell(
            onTap: () {
              setState(() {
                _hasAttachedScreenshot = !_hasAttachedScreenshot;
              });
            },
            borderRadius: AppRadius.smallBR,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _hasAttachedScreenshot ? AppColors.success.withOpacity(0.1) : AppColors.surface,
                borderRadius: AppRadius.smallBR,
                border: Border.all(
                  color: _hasAttachedScreenshot ? AppColors.success : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasAttachedScreenshot ? Icons.check_circle_rounded : Icons.add_photo_alternate_rounded,
                    color: _hasAttachedScreenshot ? AppColors.success : AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      _hasAttachedScreenshot
                          ? 'Payment Screenshot Attached ✓'
                          : 'Attach Payment Screenshot (Optional)',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        color: _hasAttachedScreenshot ? AppColors.success : AppColors.textPrimary,
                        fontWeight: _hasAttachedScreenshot ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom QR Painter for high-fidelity QR visual without external dependency
class _UpiQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintDark = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;

    final paintPrimary = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill;

    // Draw Corner Position Detection Patterns (Top-Left, Top-Right, Bottom-Left)
    _drawCornerPattern(canvas, const Offset(0, 0), size.width / 5, paintPrimary);
    _drawCornerPattern(canvas, Offset(size.width * 4 / 5, 0), size.width / 5, paintPrimary);
    _drawCornerPattern(canvas, Offset(0, size.height * 4 / 5), size.width / 5, paintPrimary);

    // Draw Simulated QR Data Grid Matrix
    final step = size.width / 15;
    for (int r = 0; r < 15; r++) {
      for (int c = 0; c < 15; c++) {
        // Skip corner patterns areas
        if ((r < 4 && c < 4) || (r < 4 && c > 10) || (r > 10 && c < 4)) continue;

        // Pseudo-random deterministic QR dots pattern
        if ((r * 7 + c * 13 + (r % 3)) % 2 == 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * step + 1, r * step + 1, step - 2, step - 2),
              const Radius.circular(2),
            ),
            paintDark,
          );
        }
      }
    }

    // Draw Center Logo Placeholder (Green Shield with Check)
    final centerRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width / 4,
      height: size.height / 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerRect, const Radius.circular(8)),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerRect, const Radius.circular(8)),
      Paint()
        ..color = const Color(0xFF2E7D32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Green Check in Center
    final path = Path()
      ..moveTo(centerRect.left + 8, centerRect.top + 14)
      ..lineTo(centerRect.left + 16, centerRect.top + 22)
      ..lineTo(centerRect.right - 8, centerRect.top + 10);

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF2E7D32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawCornerPattern(Canvas canvas, Offset offset, double size, Paint paint) {
    final outerRect = Rect.fromLTWH(offset.dx, offset.dy, size, size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(6)),
      paint,
    );
    final innerWhiteRect = Rect.fromLTWH(offset.dx + size / 6, offset.dy + size / 6, size * 2 / 3, size * 2 / 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerWhiteRect, const Radius.circular(4)),
      Paint()..color = Colors.white,
    );
    final centerDotRect = Rect.fromLTWH(offset.dx + size / 3, offset.dy + size / 3, size / 3, size / 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(centerDotRect, const Radius.circular(2)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
