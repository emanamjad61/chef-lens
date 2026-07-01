import 'dart:convert';

import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/widgets/app_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PantryScannerScreen extends StatefulWidget {
  const PantryScannerScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<PantryScannerScreen> createState() => _PantryScannerScreenState();
}

class _PantryScannerScreenState extends State<PantryScannerScreen> {
  final _picker = ImagePicker();

  Uint8List? _imageBytes;
  List<String> _detected = const [];
  final Set<String> _selected = {};
  bool _isScanning = false;
  String? _errorMessage;

  Future<void> _pick(ImageSource source) async {
    setState(() => _errorMessage = null);
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _detected = const [];
        _selected.clear();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not open the image.');
    }
  }

  Future<void> _scan() async {
    final bytes = _imageBytes;
    if (bytes == null) return;
    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _detected = const [];
      _selected.clear();
    });
    try {
      final encoded = base64Encode(bytes);
      final result = await widget.api.scanFridge(imageBase64: encoded);
      if (!mounted) return;
      setState(() {
        _detected = result;
        _selected
          ..clear()
          ..addAll(result);
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Could not analyze the photo.');
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  void _confirm() {
    Navigator.of(context).pop<List<String>>(_selected.toList(growable: false));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.paper,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Scan',
          style: AppType.eyebrow(colors.inkMuted),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: AppButton(
            label: _detected.isEmpty ? 'Scan ingredients' : 'Use selected',
            icon: Icons.arrow_forward_rounded,
            isLoading: _isScanning,
            onPressed: _isScanning
                ? null
                : _detected.isEmpty
                    ? (_imageBytes == null ? null : _scan)
                    : (_selected.isEmpty ? null : _confirm),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Eyebrow('Step one', color: colors.accent),
          const SizedBox(height: 10),
          Text(
            'Snap a clear shot\nof your fridge.',
            style: AppType.display(colors.ink, size: 32, height: 1.05),
          ),
          const SizedBox(height: 14),
          Text(
            'ChefLens reads the shelves and pulls out edible ingredients.',
            style: AppType.body(colors.inkMuted, size: 14),
          ),
          const SizedBox(height: 22),
          _ImagePreview(bytes: _imageBytes),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GhostButton(
                  label: 'Camera',
                  icon: Icons.photo_camera_outlined,
                  onPressed:
                      _isScanning ? null : () => _pick(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GhostButton(
                  label: 'Gallery',
                  icon: Icons.photo_library_outlined,
                  onPressed:
                      _isScanning ? null : () => _pick(ImageSource.gallery),
                ),
              ),
            ],
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            MessageBanner(message: _errorMessage!),
          ],
          if (_detected.isNotEmpty) ...[
            const SizedBox(height: 28),
            Row(
              children: [
                const Eyebrow('Detected'),
                const Spacer(),
                Text(
                  '${_selected.length}/${_detected.length} selected',
                  style: AppType.eyebrow(colors.inkMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _detected
                  .map(
                    (ingredient) => _IngredientChip(
                      label: ingredient,
                      selected: _selected.contains(ingredient),
                      onTap: () => setState(() {
                        if (_selected.contains(ingredient)) {
                          _selected.remove(ingredient);
                        } else {
                          _selected.add(ingredient);
                        }
                      }),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasImage = bytes != null;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surfaceTinted,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: colors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasImage
            ? Image.memory(bytes!, fit: BoxFit.cover)
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.kitchen_outlined,
                      size: 36,
                      color: colors.inkFaint,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No photo yet',
                      style: AppType.eyebrow(colors.inkFaint),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _IngredientChip extends StatelessWidget {
  const _IngredientChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.ink : Colors.transparent,
            border: Border.all(
              color: selected ? colors.ink : colors.dividerStrong,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? Icons.check_rounded : Icons.add_rounded,
                size: 14,
                color: selected ? colors.paper : colors.ink,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppType.body(
                  selected ? colors.paper : colors.ink,
                  size: 13,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
