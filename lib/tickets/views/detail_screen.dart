import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'dart:convert';
import 'package:autobiz_app/tickets/presentation/ticket_images.dart';
import 'package:image_picker/image_picker.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_response.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_notifier.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/tickets/presentation/get_ticket/get_ticket_notifier.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_notifier.dart';
import 'package:autobiz_app/tickets/presentation/add_ticket_comment/add_ticket_comment_request.dart';
import 'package:autobiz_app/utils/enums.dart';

class TicketDetailScreen extends ConsumerStatefulWidget {
  final Ticket ticket;

  const TicketDetailScreen({super.key, required this.ticket});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  final TextEditingController _validationNotesController =
      TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final _imagePicker = ImagePicker();
  final _replyImages = <XFile>[];
  bool _sendingReply = false;

  Future<void> _attachImages() async {
    if (_sendingReply || _replyImages.length >= ticketImageLimit) return;
    try {
      final picked = await _imagePicker.pickMultiImage(
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (!mounted || _sendingReply) return;
      setState(
        () => _replyImages.addAll(
          picked.take(ticketImageLimit - _replyImages.length),
        ),
      );
    } catch (_) {
      if (mounted) {
        showTopSnackBar(
          context,
          const SnackBar(content: Text('Could not open your photo library.')),
          isSuccess: false,
        );
      }
    }
  }

  Map<String, String> _ticketImage(String value) {
    if (value.startsWith('data:image/') && value.contains(';base64,')) {
      return {
        'type': 'data',
        'data': value.substring(value.indexOf(',') + 1),
        'filename': 'Image',
      };
    }
    return {'type': 'url', 'url': value, 'filename': 'Image'};
  }

  List<Map<String, String>> _parseImages(dynamic images) {
    try {
      final decoded = images is String ? jsonDecode(images) : images;
      return decoded is List
          ? decoded.whereType<String>().map(_ticketImage).toList()
          : [];
    } on FormatException {
      return [];
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (widget.ticket.id != null) {
        ref
            .read(getTicketDetailsNotifierProvider.notifier)
            .getTicketDetails(ticketId: widget.ticket.id!);
      }
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    _validationNotesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'open':
        return Colors.blue;
      case 'in_progress':
        return Colors.orange;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      case 'pending':
        return Colors.amber;
      case 'completed':
        return Colors.purple;
      case 'validated':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  Color _getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatStatus(String? status) {
    if (status == null) return 'UNKNOWN';
    return status.replaceAll('_', ' ').toUpperCase();
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }

  void _showImageDialog(Map<String, String> image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.black,
              title: Text(
                image['filename'] ?? 'Image',
                style: TextStyle(fontSize: 14, color: Colors.white),
              ),
              leading: IconButton(
                icon: Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                child: Center(
                  child: image['type'] == 'url'
                      ? Image.network(
                          image['url']!,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                                color: Colors.white,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error,
                                    color: Colors.red,
                                    size: 50,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Failed to load image',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : Image.memory(
                          base64Decode(image['data']!),
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendReply() async {
    if (_sendingReply) return;
    if (_replyController.text.trim().isEmpty) {
      showTopSnackBar(
        context,
        SnackBar(content: Text('Please enter a message')),
        isSuccess: false,
      );
      return;
    }

    if (widget.ticket.id == null) {
      showTopSnackBar(
        context,
        SnackBar(content: Text('Invalid ticket ID')),
        isSuccess: false,
      );
      return;
    }

    setState(() => _sendingReply = true);
    try {
      final images = await encodeTicketImages(_replyImages);
      if (!mounted) return;
      final request = AddTicketCommentRequest(
        process: "au_mobile_ticket",
        cmd: "add_ticket_comment",
        ticketId: widget.ticket.id!,
        comment: _replyController.text.trim(),
        images: images,
      );

      await ref
          .read(addTicketCommentNotifierProvider.notifier)
          .addTicketComment(
            data: request,
            onSuccess: (message) {
              if (mounted) {
                showTopSnackBar(
                  context,
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(message),
                      ],
                    ),
                  ),
                  isSuccess: true,
                );

                _replyController.clear();
                setState(_replyImages.clear);
                FocusScope.of(context).unfocus();

                ref
                    .read(getTicketDetailsNotifierProvider.notifier)
                    .getTicketDetails(ticketId: widget.ticket.id!);
              }
            },
            onError: (error) {
              if (mounted) {
                showTopSnackBar(
                  context,
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.error, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Expanded(child: Text('Failed: $error')),
                      ],
                    ),
                  ),
                  isSuccess: false,
                );
              }
            },
          );
    } catch (error) {
      if (mounted) {
        showTopSnackBar(
          context,
          SnackBar(
            content: Text(
              error is FormatException
                  ? error.message
                  : 'Could not send this reply.',
            ),
          ),
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _sendingReply = false);
    }
  }

  void _showValidateTicketDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Validate Ticket'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Please provide validation notes and choose an action:',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _validationNotesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Enter validation notes (required)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                if (_validationNotesController.text.trim().isEmpty) {
                  showTopSnackBar(
                    context,
                    SnackBar(content: Text('Please enter validation notes')),
                    isSuccess: false,
                  );
                  return;
                }
                Navigator.of(context).pop();
                _validateTicket('rejected');
              },
              child: Text(
                'Reject',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                if (_validationNotesController.text.trim().isEmpty) {
                  showTopSnackBar(
                    context,
                    SnackBar(content: Text('Please enter validation notes')),
                    isSuccess: false,
                  );
                  return;
                }
                Navigator.of(context).pop();
                _validateTicket('approved');
              },
              child: Text(
                'Approve',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    ).then((_) {
      // Clear the text field when dialog closes
      _validationNotesController.clear();
    });
  }

  void _validateTicket(String validationStatus) async {
    if (widget.ticket.id == null) {
      showTopSnackBar(
        context,
        SnackBar(content: Text('Invalid ticket ID')),
        isSuccess: false,
      );
      return;
    }

    final request = ValidateTicketRequest(
      process: "au_mobile_ticket",
      cmd: "validate_ticket",
      ticketId: widget.ticket.id!,
      validationStatus: validationStatus,
      validationNotes: _validationNotesController.text.trim(),
    );

    await ref
        .read(validateTicketNotifierProvider.notifier)
        .validateTicket(
          data: request,
          onSuccess: (message) {
            if (mounted) {
              showTopSnackBar(
                context,
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(message),
                    ],
                  ),
                ),
                isSuccess: true,
              );

              _validationNotesController.clear();

              // Refresh ticket details
              ref
                  .read(getTicketDetailsNotifierProvider.notifier)
                  .getTicketDetails(ticketId: widget.ticket.id!);
            }
          },
          onError: (error) {
            if (mounted) {
              showTopSnackBar(
                context,
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.error, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Expanded(child: Text('Failed: $error')),
                    ],
                  ),
                ),
                isSuccess: false,
              );
            }
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(addTicketCommentNotifierProvider);
    final validation = ref.watch(validateTicketNotifierProvider);
    final detailsState = ref.watch(getTicketDetailsNotifierProvider);
    final isLoading = detailsState.getTicketDetailsState == LoadState.loading;
    final hasError = detailsState.errorMessage != null;
    final ticketDetailsData = detailsState.getTicketDetailsResponse?.data;
    final ticketDetails = ticketDetailsData?.ticket;
    final comments = ticketDetailsData?.comments ?? [];

    final title = ticketDetails?.title ?? widget.ticket.title ?? 'No Title';
    final status = ticketDetails?.status ?? widget.ticket.status ?? 'open';
    final priority = ticketDetails?.priority ?? widget.ticket.priority;
    final ticketNumber =
        ticketDetails?.ticketNumber ??
        widget.ticket.ticketNumber ??
        '#${widget.ticket.id ?? 'N/A'}';
    final createdAt =
        ticketDetails?.createdAt ?? widget.ticket.createdAt ?? 'N/A';

    // Parse images from the ticket details
    final images = _parseImages(ticketDetails?.images);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ticket Details'),
        actions: [
          // Show validate option only when status is "completed"
          if (status.toLowerCase() == 'completed' &&
              !validation.validateTicketState.isLoading)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'validate') {
                  _showValidateTicketDialog();
                }
              },
              itemBuilder: (BuildContext context) => [
                PopupMenuItem(
                  value: 'validate',
                  child: Row(
                    children: [
                      Icon(Icons.verified, size: 20, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text('Validate Ticket'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : hasError
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 60, color: Colors.red),
                    SizedBox(height: 16),
                    Text(
                      'Error loading ticket details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      detailsState.errorMessage!,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (widget.ticket.id != null) {
                          ref
                              .read(getTicketDetailsNotifierProvider.notifier)
                              .getTicketDetails(ticketId: widget.ticket.id!);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Ticket Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (priority != null) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _getPriorityColor(
                                  priority,
                                ).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                priority.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _getPriorityColor(priority),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.tag,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            ticketNumber,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontFamily: 'monospace',
                            ),
                          ),
                          SizedBox(width: 16),
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            _formatDate(createdAt),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (ticketDetails?.requesterName != null) ...[
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Created by: ${ticketDetails!.requesterName}',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (ticketDetails?.assigneeName != null) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Assigned to: ${ticketDetails!.assigneeName}',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor(
                              status,
                            ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          _formatStatus(status),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Description Section
                if (ticketDetails?.description != null)
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.all(16),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          ticketDetails!.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Images Section
                if (images.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 16),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.attach_file,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Attachments (${images.length})',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              final image = images[index];
                              return GestureDetector(
                                onTap: () => _showImageDialog(image),
                                child: Container(
                                  margin: EdgeInsets.only(right: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: image['type'] == 'url'
                                        ? Image.network(
                                            image['url']!,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            loadingBuilder: (context, child, progress) {
                                              if (progress == null) {
                                                return child;
                                              }
                                              return Container(
                                                width: 100,
                                                height: 100,
                                                color: Colors.grey[200],
                                                child: Center(
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    value:
                                                        progress.expectedTotalBytes !=
                                                            null
                                                        ? progress.cumulativeBytesLoaded /
                                                              progress
                                                                  .expectedTotalBytes!
                                                        : null,
                                                  ),
                                                ),
                                              );
                                            },
                                            errorBuilder:
                                                (context, error, stack) {
                                                  return Container(
                                                    width: 100,
                                                    height: 100,
                                                    color: Colors.grey[300],
                                                    child: Icon(
                                                      Icons.error,
                                                      color: Colors.red,
                                                    ),
                                                  );
                                                },
                                          )
                                        : Image.memory(
                                            base64Decode(image['data']!),
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: 16),

                // Messages Section
                Expanded(
                  child: comments.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 60,
                                color: AppColors.textSecondary.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No comments yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.all(16),
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        comment.createdBy ?? 'Unknown',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Spacer(),
                                      Text(
                                        _formatDate(comment.createdAt),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    comment.comment ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                      height: 1.4,
                                    ),
                                  ),
                                  if (comment.images.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: SizedBox(
                                        height: 90,
                                        child: ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: comment.images.length,
                                          itemBuilder: (context, i) {
                                            final image = _ticketImage(
                                              comment.images[i],
                                            );
                                            return GestureDetector(
                                              onTap: () =>
                                                  _showImageDialog(image),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: image['type'] == 'url'
                                                      ? Image.network(
                                                          image['url']!,
                                                          width: 90,
                                                          height: 90,
                                                          fit: BoxFit.cover,
                                                          errorBuilder: (_, _, _) =>
                                                              const SizedBox.square(
                                                                dimension: 90,
                                                                child: Icon(
                                                                  Icons
                                                                      .broken_image,
                                                                ),
                                                              ),
                                                        )
                                                      : Image.memory(
                                                          base64Decode(
                                                            image['data']!,
                                                          ),
                                                          width: 90,
                                                          height: 90,
                                                          fit: BoxFit.cover,
                                                        ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),

                // Reply Input
                if (status.toLowerCase() != 'closed' &&
                    status.toLowerCase() != 'validated')
                  SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_replyImages.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  for (final image in _replyImages)
                                    InputChip(
                                      label: Text(image.name),
                                      onDeleted: _sendingReply
                                          ? null
                                          : () => setState(
                                              () => _replyImages.remove(image),
                                            ),
                                    ),
                                ],
                              ),
                            ),
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Attach images',
                                onPressed:
                                    _sendingReply ||
                                        _replyImages.length >= ticketImageLimit
                                    ? null
                                    : _attachImages,
                                icon: const Icon(Icons.attach_file),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _replyController,
                                  minLines: 1,
                                  maxLines: 4,
                                  enabled: !_sendingReply,
                                  decoration: InputDecoration(
                                    hintText: 'Type your reply...',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide(
                                        color: AppColors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.send,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  tooltip: 'Send reply',
                                  onPressed: _sendingReply ? null : _sendReply,
                                ),
                              ),
                            ],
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
