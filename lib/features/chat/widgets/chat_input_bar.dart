import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/color_schemes.dart';
import '../../../core/theme/motion.dart';
import '../../../core/theme/spacing.dart';

class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onSendWithImage,
    this.isBusy = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSend;
  final void Function(String text, XFile image) onSendWithImage;
  final bool isBusy;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  bool _canSend = false;
  XFile? _pendingImage;
  Uint8List? _pendingImageBytes;

  bool get _effectiveCanSend =>
      widget.controller.text.trim().isNotEmpty || _pendingImage != null;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  void _onText() {
    final next = _effectiveCanSend;
    if (next != _canSend) setState(() => _canSend = next);
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _pendingImage = picked;
      _pendingImageBytes = bytes;
      _canSend = true;
    });
  }

  void _clearImage() {
    setState(() {
      _pendingImage = null;
      _pendingImageBytes = null;
      _canSend = widget.controller.text.trim().isNotEmpty;
    });
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_canSend || widget.isBusy) return;
    final text = widget.controller.text;
    if (_pendingImage != null) {
      widget.onSendWithImage(text, _pendingImage!);
      widget.controller.clear();
      setState(() {
        _pendingImage = null;
        _pendingImageBytes = null;
        _canSend = false;
      });
    } else {
      if (text.trim().isEmpty) return;
      widget.onSend(text);
      widget.controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semantic;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image preview strip
            if (_pendingImageBytes != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0,
                ),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: Image.memory(
                        _pendingImageBytes!,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    GestureDetector(
                      onTap: _clearImage,
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 16, color: scheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            // Input row
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Image picker button
                  AnimatedContainer(
                    duration: AppMotion.fast,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _pendingImage != null
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: widget.isBusy ? null : _showImageSourceSheet,
                        child: Icon(
                          Icons.add_photo_alternate_rounded,
                          size: 20,
                          color: _pendingImage != null
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Text field
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: semantic.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: TextField(
                        controller: widget.controller,
                        textInputAction: TextInputAction.newline,
                        minLines: 1,
                        maxLines: 5,
                        enabled: !widget.isBusy,
                        decoration: InputDecoration(
                          hintText: _pendingImage != null
                              ? 'Add a caption (optional)…'
                              : 'Describe what you\'re seeing…',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Send button
                  AnimatedContainer(
                    duration: AppMotion.fast,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _canSend && !widget.isBusy
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _canSend && !widget.isBusy ? _submit : null,
                        child: widget.isBusy
                            ? Padding(
                                padding: const EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : Icon(
                                Icons.send_rounded,
                                color: _canSend ? scheme.onPrimary : scheme.onSurfaceVariant,
                                size: 20,
                              ),
                      ),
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
}
