import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'dart:io';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_notifier.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_request.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:autobiz_app/tickets/presentation/ticket_images.dart';

class CreateTicketTab extends ConsumerStatefulWidget {
  final Function()? onTicketCreated;

  const CreateTicketTab({super.key, this.onTicketCreated});

  @override
  ConsumerState<CreateTicketTab> createState() => _CreateTicketTabState();
}

class _CreateTicketTabState extends ConsumerState<CreateTicketTab> {
  final _formKey = GlobalKey<FormState>();
  String _category = 'general';
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  bool _isSubmitting = false;
  final List<XFile> _selectedImages = [];
  final int _maxImages = ticketImageLimit;
  final int _maxImageSizeBytes = ticketImageMaxBytes;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 70,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (images.isNotEmpty) {
        final remainingSlots = _maxImages - _selectedImages.length;

        if (remainingSlots <= 0) {
          _showSnackBar(
            'You can only upload up to $_maxImages images',
            isError: true,
          );
          return;
        }

        final imagesToAdd = images.take(remainingSlots).toList();

        // Validate image sizes
        for (var image in imagesToAdd) {
          final file = File(image.path);
          final fileSize = await file.length();

          if (fileSize > _maxImageSizeBytes) {
            _showSnackBar(
              'Image "${image.name}" is too large (max 5MB)',
              isError: true,
            );
            continue;
          }

          setState(() {
            _selectedImages.add(image);
          });
        }

        if (images.length > remainingSlots) {
          _showSnackBar(
            'Only $remainingSlots image(s) added due to limit',
            isError: true,
          );
        }
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
      _showSnackBar('Failed to pick images: $e', isError: true);
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      if (_selectedImages.length >= _maxImages) {
        _showSnackBar(
          'You can only upload up to $_maxImages images',
          isError: true,
        );
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        final file = File(image.path);
        final fileSize = await file.length();

        if (fileSize > _maxImageSizeBytes) {
          _showSnackBar('Image is too large (max 5MB)', isError: true);
          return;
        }

        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      debugPrint('Error capturing image: $e');
      _showSnackBar('Failed to capture image: $e', isError: true);
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Add Images',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppColors.primary,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImages();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;

    showTopSnackBar(
      context,
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error : Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
      isSuccess: !isError,
    );
  }

  Future<void> _submitTicket() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      debugPrint('Starting ticket submission...');
      debugPrint('Selected images count: ${_selectedImages.length}');

      final imagesJson = await encodeTicketImages(_selectedImages);
      debugPrint('Images JSON prepared, length: ${imagesJson.length}');

      final request = CreateTicketRequest(
        process: "au_mobile_ticket",
        cmd: "create_ticket",
        category: _category,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        images: imagesJson,
      );

      debugPrint('Images data length: ${request.images.length}');

      await ref
          .read(createTicketNotifierProvider.notifier)
          .createTicket(
            data: request,
            onSuccess: (message) async {
              debugPrint('Ticket created successfully: $message');

              if (mounted) {
                _showSnackBar(message);

                // Clear form
                _titleController.clear();
                _descriptionController.clear();
                setState(() {
                  _selectedImages.clear();
                });

                // Force refresh the tickets list
                await ref
                    .read(listTicketsNotifierProvider.notifier)
                    .listTickets();

                // Call the callback to switch tabs
                widget.onTicketCreated?.call();
              }
            },
            onError: (error) {
              debugPrint('Ticket creation failed: $error');
              if (mounted) {
                _showSnackBar('Failed to create ticket: $error', isError: true);
              }
            },
          );
    } catch (e) {
      debugPrint('Exception during ticket submission: $e');
      if (mounted) {
        _showSnackBar('Failed to create ticket: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(createTicketNotifierProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create a support ticket',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Ticket Category',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final category in CreateTicketRequest.categories.entries)
                  DropdownMenuItem(
                    value: category.key,
                    child: Text(category.value),
                  ),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (value) => setState(() => _category = value ?? 'general'),
            ),
            const SizedBox(height: 16),
            // Title Field
            const Text(
              'Title *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              enabled: !_isSubmitting,
              decoration: InputDecoration(
                hintText: 'Brief description of the issue',
                prefixIcon: const Icon(Icons.title, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                if (value.trim().length < 5) {
                  return 'Title must be at least 5 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description Field
            const Text(
              'Description *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              enabled: !_isSubmitting,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'Provide detailed information about your issue...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                if (value.trim().length < 10) {
                  return 'Description must be at least 10 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Images Section
            const Text(
              'Attachments (Optional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Add Images Button
            OutlinedButton.icon(
              onPressed: _isSubmitting ? null : _showImageSourceDialog,
              icon: const Icon(Icons.add_photo_alternate),
              label: Text(
                'Add Images (${_selectedImages.length}/$_maxImages, 5MB each)',
              ),
              style: autobizCompactActionStyle,
            ),

            // Display Selected Images
            if (_selectedImages.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_selectedImages[index].path),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 100,
                                  height: 100,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.error),
                                );
                              },
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: _isSubmitting
                                  ? null
                                  : () => _removeImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Helper Text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Our support team will respond within 24 hours',
                      style: TextStyle(fontSize: 12, color: Colors.blue[800]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submitTicket,
              style: autobizCompactActionStyle,
              icon: _isSubmitting
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined, size: 16),
              label: Text(_isSubmitting ? 'Submitting…' : 'Submit Ticket'),
            ),
          ],
        ),
      ),
    );
  }
}
