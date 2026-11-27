import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:sky_high/core/theme/app_colors.dart';
import 'package:sky_high/pages/study_materials/pdf_viewer_page.dart';

enum DocumentFormat { pdf, word, ppt, video, other }

DocumentFormat detectDocumentFormat(String? url) {
  if (url == null || url.trim().isEmpty) return DocumentFormat.other;
  final clean = url.toLowerCase().split('?').first;
  if (clean.endsWith('.pdf')) return DocumentFormat.pdf;
  if (clean.endsWith('.doc') || clean.endsWith('.docx')) return DocumentFormat.word;
  if (clean.endsWith('.ppt') || clean.endsWith('.pptx')) return DocumentFormat.ppt;
  if (clean.endsWith('.mp4') || clean.endsWith('.m3u8') || clean.endsWith('.mov') || clean.endsWith('.mkv')) {
    return DocumentFormat.video;
  }
  return DocumentFormat.other;
}

class DocumentViewerPage extends StatefulWidget {
  final String documentUrl;
  final String title;

  const DocumentViewerPage({
    super.key,
    required this.documentUrl,
    required this.title,
  });

  static void open(BuildContext context, String url, String title) {
    final format = detectDocumentFormat(url);
    if (format == DocumentFormat.pdf) {
      PdfViewerPage.open(context, url, title);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DocumentViewerPage(documentUrl: url, title: title),
        ),
      );
    }
  }

  @override
  State<DocumentViewerPage> createState() => _DocumentViewerPageState();
}

class _DocumentViewerPageState extends State<DocumentViewerPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _isDownloading = false;

  DocumentFormat get _format => detectDocumentFormat(widget.documentUrl);

  String get _formatLabel {
    switch (_format) {
      case DocumentFormat.word:
        return 'Word Document';
      case DocumentFormat.ppt:
        return 'PowerPoint Presentation';
      case DocumentFormat.pdf:
        return 'PDF Document';
      default:
        return 'Document';
    }
  }

  IconData get _formatIcon {
    switch (_format) {
      case DocumentFormat.word:
        return Icons.description_rounded;
      case DocumentFormat.ppt:
        return Icons.slideshow_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  Color get _formatColor {
    switch (_format) {
      case DocumentFormat.word:
        return const Color(0xFF2563EB);
      case DocumentFormat.ppt:
        return const Color(0xFFEA580C);
      default:
        return AppColors.primaryButton;
    }
  }

  String get _viewerUrl {
    var rawUrl = widget.documentUrl;
    if (rawUrl.startsWith('http://')) {
      rawUrl = rawUrl.replaceFirst('http://', 'https://');
    }
    return 'https://docs.google.com/viewer?embedded=true&url=${Uri.encodeComponent(rawUrl)}';
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(_viewerUrl));
  }

  Future<void> _openInExternalApp() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final dio = Dio();
      var rawUrl = widget.documentUrl;
      if (rawUrl.startsWith('http://')) {
        rawUrl = rawUrl.replaceFirst('http://', 'https://');
      }

      final ext = widget.documentUrl.split('?').first.split('.').last;
      final cleanTitle = widget.title
          .replaceAll(RegExp(r'[^\w\s\-]'), '')
          .replaceAll(' ', '_');

      Directory tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/${cleanTitle}_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await dio.download(rawUrl, filePath);

      if (mounted) {
        setState(() => _isDownloading = false);
      }

      final openResult = await OpenFilex.open(filePath);
      if (openResult.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              openResult.message.isNotEmpty
                  ? openResult.message
                  : 'Please install an app (like Word/PowerPoint/Google Docs) to view this file.',
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open document: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _formatColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_formatIcon, size: 16, color: _formatColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    _formatLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _formatColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _isDownloading ? null : _openInExternalApp,
            icon: _isDownloading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.open_in_new_rounded, size: 16),
            label: Text(
              _isDownloading ? 'Opening...' : 'Open in App',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: _formatColor,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Container(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: _formatColor),
                    const SizedBox(height: 16),
                    Text(
                      'Loading $_formatLabel...',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: isDark ? Colors.white70 : const Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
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
